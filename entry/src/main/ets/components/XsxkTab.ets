import { webview } from '@kit.ArkWeb';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { XSXK_NAME, XSXK_URL } from '../common/AppConfig';
import { XSXK_BRIDGE_NAME, xsxkWebController } from '../common/XsxkWebController';
import { clearXsxkToken, loadXsxkToken, saveXsxkToken } from '../common/XsxkTokenVault';
import { XSXK_INIT_SCRIPT, XSXK_PAGE_SCRIPT } from '../common/XsxkFit';

interface XsxkBridge {
  getToken: () => string;
  saveToken: (token: string) => void;
  clearToken: () => void;
}

/**
 * 选课页签：直接加载学校学生选课系统。
 * 系统自带手机版（按窗口宽度切换），登录态放在 sessionStorage 的 token 里，
 * 这里通过注入脚本 + 原生 token 保险箱，让刷新/切页签/重启后不用反复登录。
 */
@Component
export struct XsxkTab {
  private controller: webview.WebviewController = xsxkWebController;
  private abilityContext: common.UIAbilityContext | null = null;
  private savedToken: string = '';
  private bridge: XsxkBridge | null = null;
  private fallbackTried: boolean = false;
  @State isLoading: boolean = true;
  @Prop @Watch('onResetRequested') resetTick: number = 0;

  aboutToAppear(): void {
    try {
      this.abilityContext = getContext(this) as common.UIAbilityContext;
      this.savedToken = loadXsxkToken(this.abilityContext);
    } catch (error) {
      this.abilityContext = null;
    }
    hilog.info(0x0000, 'CampusXsxk', 'aboutToAppear savedTokenLen=%{public}d', this.savedToken.length);
    this.bridge = {
      getToken: (): string => this.savedToken,
      saveToken: (token: string): void => {
        this.persistToken(token);
      },
      clearToken: (): void => {
        this.persistToken('');
      }
    };
  }

  aboutToDisappear(): void {
    try {
      this.controller.deleteJavaScriptRegister(XSXK_BRIDGE_NAME);
    } catch (error) {}
  }

  private persistToken(token: string): void {
    const context = this.abilityContext;
    if (token.length > 0) {
      if (token === this.savedToken) {
        return;
      }
      this.savedToken = token;
      if (context !== null) {
        saveXsxkToken(context, token);
      }
    } else {
      this.savedToken = '';
      if (context !== null) {
        clearXsxkToken(context);
      }
    }
  }

  // 点击底部“选课”页签时：在选课首页就滚到顶部，否则回到选课首页
  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    try {
      const currentUrl = this.controller.getUrl();
      if (currentUrl.indexOf('/xsxk/profile/index.html') >= 0) {
        this.toTop();
        return;
      }
      this.isLoading = true;
      this.controller.loadUrl(XSXK_URL);
    } catch (error) {
      try {
        this.controller.loadUrl(XSXK_URL);
      } catch (e) {}
    }
  }

  private toTop(): void {
    this.controller.runJavaScript('(function(){try{window.scrollTo(0,0);}catch(e){}})();').catch(() => {});
  }

  private fitPage(): void {
    this.controller.runJavaScript(XSXK_PAGE_SCRIPT).catch(() => {});
  }

  /**
   * 页面加载后的登录态兜底：
   * 正常情况下 javaScriptOnDocumentStart 已经用原生桥把 token 写进 sessionStorage，页面会直接进入已登录状态；
   * 首次加载时如果原生桥还没就绪，页面可能仍停在登录框（token 已在 sessionStorage 里但没被页面初始化读到）。
   * 这里在页面加载后检查一次：有本地 token 但页面还显示登录框/未登录，就刷新一次让页面重新初始化。
   * 每个组件生命周期只做一次，避免 token 失效时反复刷新。
   */
  private checkLoginAfterLoad(): void {
    const token = this.savedToken;
    if (token.length === 0 || this.fallbackTried) {
      return;
    }
    this.fallbackTried = true;
    const script = '(function(){try{' +
      'var s=window.sessionStorage;var t=s.getItem("token")||"";' +
      'if(!t){s.setItem("token",' + JSON.stringify(token) + ');}' +
      'var loginVisible=!!document.querySelector("#loginDiv");' +
      'var vueLoggedIn=(typeof loginVue!=="undefined")?!!loginVue.isLogined:null;' +
      'if(loginVisible||vueLoggedIn===false){return "login";}return "ok";' +
      '}catch(e){return "err";}})()';
    this.controller.runJavaScript(script).then((value: string) => {
      if (value.indexOf('login') >= 0) {
        try {
          this.controller.refresh();
        } catch (error) {}
      }
    }).catch(() => {});
  }

  build() {
    Column() {
      Row() {
        Text(XSXK_NAME)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Button('刷新')
          .height(32)
          .fontSize(13)
          .fontColor('#0B57D0')
          .backgroundColor('#EDF3FF')
          .onClick(() => {
            this.controller.refresh();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 10 })
      .backgroundColor('#FFFFFF')

      Stack() {
        Web({ src: '', controller: this.controller })
          .width('100%')
          .height('100%')
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .multiWindowAccess(true)
          .metaViewport(true)
          .zoomAccess(true)
          .verticalScrollBarAccess(false)
          .horizontalScrollBarAccess(false)
          .javaScriptOnDocumentStart([{ script: XSXK_INIT_SCRIPT, scriptRules: ['*'] }])
          .onControllerAttached(() => {
            try {
              if (this.bridge !== null) {
                this.controller.registerJavaScriptProxy(this.bridge, XSXK_BRIDGE_NAME,
                  ['getToken', 'saveToken', 'clearToken']);
              }
            } catch (error) {}
            try {
              this.controller.loadUrl(XSXK_URL);
            } catch (error) {}
          })
          .onPageBegin(() => {
            this.isLoading = true;
          })
          .onPageEnd(() => {
            this.isLoading = false;
            this.fitPage();
            setTimeout(() => {
              this.checkLoginAfterLoad();
            }, 1200);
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

        if (this.isLoading) {
          LoadingProgress()
            .width(34)
            .height(34)
            .color('#0B57D0')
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
