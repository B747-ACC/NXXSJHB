import { webview } from '@kit.ArkWeb';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { APPAS_HOME_URL, PORTAL_NAME, PORTAL_URL } from '../common/AppConfig';
import { isPerHostUserAgentActive, portalWebController } from '../common/PortalWebController';
import { buildPortalFrameFitScript, PORTAL_FIT_SCRIPT, PORTAL_UA } from '../common/PortalFit';
import { refreshCalendarData } from '../common/CalendarStore';
import { SERVICE_FIT_SCRIPT } from '../common/ServiceFit';
import { JWAPP_FIT_SCRIPT } from '../common/JwappFit';
import { common } from '@kit.AbilityKit';
import {
  restoreSessionCookieSnapshot,
  saveSessionCookieSnapshot
} from '../common/SessionCookieVault';

@Component
export struct PortalTab {
  private controller: webview.WebviewController = portalWebController;
  private portalUrl: string = PORTAL_URL;
  private pendingServiceUrl: string = '';
  private appasReady: boolean = false;
  private waitingTargetPage: boolean = false;
  private sawAuthPage: boolean = false;
  @State isLoading: boolean = true;
  @State isWarming: boolean = false;
  @State onAuthPage: boolean = false;
  @State loadFailed: boolean = false;
  @State loadErrorTitle: string = '';
  @Prop @Watch('onResetRequested') resetTick: number = 0;

  private urlHost(url: string): string {
    const scheme = url.indexOf('://');
    if (scheme < 0) {
      return '';
    }
    let rest = url.substring(scheme + 3);
    let end = rest.length;
    const slash = rest.indexOf('/');
    if (slash >= 0 && slash < end) {
      end = slash;
    }
    const question = rest.indexOf('?');
    if (question >= 0 && question < end) {
      end = question;
    }
    const hash = rest.indexOf('#');
    if (hash >= 0 && hash < end) {
      end = hash;
    }
    rest = rest.substring(0, end);
    const at = rest.indexOf('@');
    if (at >= 0) {
      rest = rest.substring(at + 1);
    }
    const colon = rest.indexOf(':');
    if (colon >= 0) {
      rest = rest.substring(0, colon);
    }
    return rest.toLowerCase();
  }

  private isAuthPageUrl(url: string): boolean {
    return this.urlHost(url) === 'authserver.njxzc.edu.cn';
  }

  private isEhallUrl(url: string): boolean {
    return this.urlHost(url) === 'ehall.njxzc.edu.cn';
  }

  private isAppasTargetUrl(url: string): boolean {
    return url.startsWith('https://appas.appcasb.njxzc.edu.cn/') && url !== APPAS_HOME_URL;
  }

  /**
   * 学校不少服务（xsfw 学工、publicapp 校园卡等）的入口地址仍是 http://ehall...。
   * https 门户写入的会话 Cookie 带有 Secure，http 请求不会携带，服务端会不断跳统一身份认证，
   * 登录后回到 http 又因为拿不到会话再次跳转，最终 ERR_TOO_MANY_REDIRECTS，表现为白屏。
   * ehall 已支持 https，这里统一把 http://ehall.njxzc.edu.cn 升级为 https，减少无效登录和跳转循环。
   */
  private upgradeInsecureEhallUrl(url: string): string {
    const prefix = 'http://ehall.njxzc.edu.cn/';
    if (url.startsWith(prefix)) {
      return 'https://ehall.njxzc.edu.cn/' + url.substring(prefix.length);
    }
    return '';
  }

  /**
   * 走读申请、体育场地借用等 7 个低代码(apaas) 服务的手机入口应为 appas 网关：
   * 学校“全部服务”里点击后会走到 PC 地址 https://apaas.njxzc.edu.cn/app/<id>，
   * 该地址在手机上访问一直超时（点了没反应/页面不动）。它们对应的手机地址都是
   * https://appas.appcasb.njxzc.edu.cn/app/<id>，这里把 apaas 的 /app/ 导航映射到 appas 网关，
   * 后续由已有的 appas 预热逻辑完成 SSO。
   */
  private mapApaasToAppas(url: string): string {
    const prefix = 'https://apaas.njxzc.edu.cn/app/';
    if (url.startsWith(prefix)) {
      return 'https://appas.appcasb.njxzc.edu.cn/app/' + url.substring(prefix.length);
    }
    return '';
  }

  private fitToScreen(): void {
    try {
      // 学校统一身份认证页有自己的一套移动端布局，不能套用融合门户的电脑版重排脚本；
      // 否则登录卡片、二维码和背景图会互相挤压。
      if (this.isAuthPageUrl(this.controller.getUrl())) {
        return;
      }
    } catch (error) {}
    this.controller.runJavaScript(PORTAL_FIT_SCRIPT).catch(() => {});
    this.controller.runJavaScript(buildPortalFrameFitScript()).catch(() => {});
    this.controller.runJavaScript(SERVICE_FIT_SCRIPT).catch(() => {});
    this.controller.runJavaScript(JWAPP_FIT_SCRIPT).catch(() => {});
  }

  private scrollPortalToTop(): void {
    this.controller.runJavaScript(`(function () {
      try { window.scrollTo(0, 0); } catch (e) {}
      try {
        var f = document.querySelector('iframe');
        if (!f) { return; }
        try { f.contentWindow.scrollTo(0, 0); } catch (e) {}
        var d = f.contentDocument;
        var nodes = d.querySelectorAll('.__panel, .__view, .con-scroll, .content__wrapper, .home');
        for (var i = 0; i < nodes.length; i++) { nodes[i].scrollTop = 0; }
      } catch (e) {}
    })();`).catch(() => {});
  }

  // 点击底部“门户”页签时调用：无论在哪个网页层级，都回到工作台首页并滚到顶部
  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    this.pendingServiceUrl = '';
    this.waitingTargetPage = false;
    this.isWarming = false;
    try {
      const currentUrl = this.controller.getUrl();
      if (currentUrl.includes('/xsnew/index.html')) {
        const hashIndex = currentUrl.indexOf('#');
        const hash = hashIndex >= 0 ? currentUrl.substring(hashIndex) : '';
        const isHome = hash === '' || hash === '#/' || hash === '#/work' || hash.startsWith('#/work?');
        if (isHome) {
          this.scrollPortalToTop();
        } else {
          this.controller.runJavaScript("location.hash = '#/'").catch(() => {});
          setTimeout(() => {
            this.scrollPortalToTop();
          }, 400);
        }
      } else {
        this.controller.loadUrl(PORTAL_URL);
      }
    } catch (error) {
      try {
        this.controller.loadUrl(PORTAL_URL);
      } catch (e) {}
    }
  }

  /**
   * 手机版统一身份认证页默认把“7天免登录”藏在 hide 容器里。
   * 不勾选时 CAS 的登录态只在当前 WebView 会话里有效，切去别的应用或点服务时容易重新登录。
   * 这里把官方选项显示出来并默认勾选，用户仍可自行取消。
   */
  private ensureLoginRememberMe(): void {
    this.controller.runJavaScript(`(function () {
      try {
        var boxes = document.querySelectorAll('#rememberMe');
        for (var i = 0; i < boxes.length; i++) {
          boxes[i].checked = true;
          var wrap = boxes[i].closest ? boxes[i].closest('.rememberme-main') : null;
          if (wrap) {
            wrap.classList.remove('hide');
            wrap.style.display = 'flex';
            wrap.style.alignItems = 'center';
            wrap.style.margin = '6px 0 10px';
            wrap.style.fontSize = '13px';
            wrap.style.color = '#555555';
          }
        }
      } catch (e) {}
    })();`).catch(() => {});
  }

  /**
   * ArkWeb 默认约每 30 秒才把 Cookie 刷到磁盘；应用被切后台或杀掉时，
   * 这段时间内的登录 Cookie 可能丢失，回来后点服务又要求登录。
   * 页面加载完成后主动落盘一次，保证 CAS/eHall 登录态跨进程保留。
   */
  private persistCookies(): void {
    try {
      saveSessionCookieSnapshot(getContext(this) as common.UIAbilityContext);
    } catch (error) {}
    try {
      webview.WebCookieManager.saveCookieAsync().catch(() => {});
    } catch (error) {}
  }

  private reportPageLoadFailure(url: string): void {
    this.isLoading = false;
    this.loadFailed = true;
    this.loadErrorTitle = this.isAuthPageUrl(url) ? '统一身份认证页加载失败' : '页面加载失败';
    hilog.error(0x0000, 'CampusHub', 'page load failed: %{public}s', url);
  }

  private retryPage(): void {
    this.loadFailed = false;
    this.loadErrorTitle = '';
    this.isLoading = true;
    let currentUrl = '';
    try {
      currentUrl = this.controller.getUrl();
    } catch (error) {}
    let targetUrl = currentUrl;
    if (targetUrl.length === 0 || targetUrl.startsWith('about:')) {
      targetUrl = this.portalUrl.length > 0 ? this.portalUrl : 'resource://rawfile/portal_placeholder.html';
    }
    try {
      this.controller.loadUrl(targetUrl);
    } catch (error) {
      try {
        this.controller.loadUrl(this.portalUrl.length > 0 ? this.portalUrl : 'resource://rawfile/portal_placeholder.html');
      } catch (e) {}
    }
  }

  /**
   * 门户服务入口会先跳到应用访问控制网关的 /app/...，首次直接进入会超时。
   * 先打开网关首页完成一次静默登录，再替换成目标服务地址。
   */
  private waitForAppasLogin(attempt: number): void {
    if (this.pendingServiceUrl.length === 0) {
      this.isWarming = false;
      return;
    }
    this.controller.runJavaScript(
      "(function(){try{return localStorage.getItem('pro__Access-Token')||localStorage.getItem('pro__userInfo')||'';}catch(e){return '';}})()"
    ).then((value: string) => {
      if (this.pendingServiceUrl.length === 0) {
        return;
      }
      if (value && value.length > 0) {
        const targetUrl = this.pendingServiceUrl;
        this.pendingServiceUrl = '';
        this.appasReady = true;
        this.waitingTargetPage = true;
        this.controller.runJavaScript('location.replace(' + JSON.stringify(targetUrl) + ')').catch(() => {
          this.controller.loadUrl(targetUrl);
        });
        return;
      }
      if (attempt < 20) {
        setTimeout(() => {
          this.waitForAppasLogin(attempt + 1);
        }, 500);
      } else {
        const targetUrl = this.pendingServiceUrl;
        this.pendingServiceUrl = '';
        this.appasReady = true;
        this.isWarming = false;
        if (targetUrl.length > 0) {
          try {
            this.controller.loadUrl(targetUrl);
          } catch (error) {}
        }
      }
    }).catch(() => {
      if (attempt < 20) {
        setTimeout(() => {
          this.waitForAppasLogin(attempt + 1);
        }, 500);
      } else {
        const targetUrl = this.pendingServiceUrl;
        this.pendingServiceUrl = '';
        this.appasReady = true;
        this.isWarming = false;
        if (targetUrl.length > 0) {
          try {
            this.controller.loadUrl(targetUrl);
          } catch (error) {}
        }
      }
    });
  }

  build() {
    Column() {
      Row() {
        Text(PORTAL_NAME)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        if (!this.onAuthPage) {
          Button('适屏')
            .height(32)
            .fontSize(13)
            .fontColor('#0B57D0')
            .backgroundColor('#EDF3FF')
            .onClick(() => {
              this.fitToScreen();
            })
        }
        Button('刷新')
          .height(32)
          .fontSize(13)
          .fontColor('#0B57D0')
          .backgroundColor('#EDF3FF')
          .margin({ left: 8 })
          .onClick(() => {
            this.controller.refresh();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      .backgroundColor('#FFFFFF')

      Stack() {
        Web({
          src: '',
          controller: this.controller
        })
          .width('100%')
          .height('100%')
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .multiWindowAccess(true)
          .metaViewport(true)
          .zoomAccess(true)
          .verticalScrollBarAccess(false)
          .horizontalScrollBarAccess(false)
          .onLoadIntercept((event) => {
            if (!event.data.isMainFrame()) {
              return false;
            }
            const requestUrl = event.data.getRequestUrl();
            const mappedUrl = this.mapApaasToAppas(requestUrl);
            const targetUrl = mappedUrl.length > 0 ? mappedUrl : requestUrl;
            if (!this.appasReady && this.pendingServiceUrl.length === 0
              && this.isAppasTargetUrl(targetUrl)) {
              this.pendingServiceUrl = targetUrl;
              this.isWarming = true;
              this.isLoading = true;
              this.controller.loadUrl(APPAS_HOME_URL);
              return true;
            }
            if (mappedUrl.length > 0) {
              try {
                this.controller.loadUrl(mappedUrl);
              } catch (error) {}
              return true;
            }
            const httpsUrl = this.upgradeInsecureEhallUrl(requestUrl);
            if (httpsUrl.length > 0) {
              try {
                this.controller.loadUrl(httpsUrl);
              } catch (error) {}
              return true;
            }
            return false;
          })
          .onWindowNew((event) => {
            try {
              event.handler.setWebController(null);
            } catch (error) {}
            if (event.targetUrl.length > 0 && event.targetUrl !== 'about:blank') {
              try {
                this.controller.loadUrl(event.targetUrl);
              } catch (error) {}
            }
          })
          .onControllerAttached(() => {
            if (!isPerHostUserAgentActive()) {
              try {
                this.controller.setCustomUserAgent(PORTAL_UA);
              } catch (error) {
                hilog.error(0x0000, 'CampusHub', 'setCustomUserAgent failed: %{public}s', JSON.stringify(error) ?? '');
              }
            }
            // WebView 的 Cookie 存储初始化完成后再恢复一次；只在 EntryAbility/Index 恢复可能被 WebView 启动时覆盖。
            try {
              restoreSessionCookieSnapshot(getContext(this) as common.UIAbilityContext);
            } catch (error) {}
            this.controller.loadUrl(
              this.portalUrl.length > 0 ? this.portalUrl : 'resource://rawfile/portal_placeholder.html'
            );
          })
          .onPageBegin((event) => {
            this.isLoading = true;
            this.loadFailed = false;
            this.loadErrorTitle = '';
            this.onAuthPage = this.isAuthPageUrl(event.url);
            if (this.onAuthPage) {
              this.sawAuthPage = true;
            }
          })
          .onPageEnd(() => {
            this.isLoading = false;
            try {
              this.onAuthPage = this.isAuthPageUrl(this.controller.getUrl());
            } catch (error) {}
            if (this.pendingServiceUrl.length > 0) {
              this.waitForAppasLogin(0);
              return;
            }
            if (this.waitingTargetPage) {
              this.waitingTargetPage = false;
              this.isWarming = false;
            }
            this.fitToScreen();
            if (this.onAuthPage) {
              this.ensureLoginRememberMe();
            }
            this.persistCookies();
            try {
              const currentUrl = this.controller.getUrl();
              if (!this.onAuthPage && this.sawAuthPage) {
                this.sawAuthPage = false;
                refreshCalendarData(true);
              } else if (this.isEhallUrl(currentUrl)) {
                refreshCalendarData();
              }
            } catch (error) {}
          })
          .onErrorReceive((event) => {
            if (!event.request.isMainFrame()) {
              return;
            }
            // -3 是 ERR_ABORTED：页面正常换页时会取消旧请求，不应显示为加载失败。
            if (event.error.getErrorCode() === -3) {
              return;
            }
            this.reportPageLoadFailure(event.request.getRequestUrl());
          })
          .onHttpErrorReceive((event) => {
            if (!event.request.isMainFrame()) {
              return;
            }
            if (event.response.getResponseCode() < 400) {
              return;
            }
            this.reportPageLoadFailure(event.request.getRequestUrl());
          })

        if (this.isWarming) {
          Column() {
            LoadingProgress()
              .width(34)
              .height(34)
              .color('#0B57D0')
            Text('正在打开服务…')
              .fontSize(13)
              .fontColor('#6B7280')
              .margin({ top: 10 })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#FFFFFF')
        } else if (this.isLoading) {
          LoadingProgress()
            .width(34)
            .height(34)
            .color('#0B57D0')
        } else if (this.loadFailed) {
          Column() {
            Text(this.loadErrorTitle)
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')
            Text('请检查网络；校外请连接校园网或 VPN 后重试。')
              .fontSize(13)
              .fontColor('#6B7280')
              .textAlign(TextAlign.Center)
              .margin({ top: 8 })
              .padding({ left: 24, right: 24 })
            Button('重新加载')
              .height(38)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#0B57D0')
              .margin({ top: 18 })
              .onClick(() => {
                this.retryPage();
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#FFFFFF')
        }
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
