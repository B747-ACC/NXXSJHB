/**
 * 融合门户的卡片接口会按 UA 返回不同数据：
 * 手机 UA 下“新闻通知公告”会返回空 newsContent、热门服务/日程也不完整；
 * 只有桌面 Chrome UA 才能拿到完整内容。
 * 页面布局仍然由下面的注入 CSS 重排为手机单列，所以这里故意使用桌面 UA。
 */
export const PORTAL_UA: string =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';

/**
 * 统一身份认证页单独使用手机 UA：认证服务器会按 UA 返回手机版登录页。
 * 融合门户接口仍然需要桌面 UA，所以离开认证页后会切回 PORTAL_UA。
 */
export const AUTH_MOBILE_UA: string =
  'Mozilla/5.0 (Linux; Android 10; HarmonyOS; ALN-AL00; HMSCore 6.13.0.321) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.5735.196 Mobile Safari/537.36';

/**
 * 用于学校门户页面的自适应脚本。
 *
 * 学校门户目前有桌面宽度布局；手机 WebView 里会出现页面比屏幕宽、
 * 需要左右拖动的问题。脚本做三件事：
 * 1. 补上/重置 viewport，按手机宽度排版；
 * 2. 限制图片不超出容器；
 * 3. 如果页面仍然比屏幕宽，按比例缩小 body，避免整页横向滚动。
 */
export const PORTAL_FIT_SCRIPT: string = `(function () {
  try {
    var doc = document;
    var html = doc.documentElement;
    var body = doc.body;
    if (!html || !body) { return; }
    var head = doc.head || doc.getElementsByTagName('head')[0];
    var meta = doc.querySelector('meta[name="viewport"]');
    if (!meta && head) {
      meta = doc.createElement('meta');
      meta.setAttribute('name', 'viewport');
      head.appendChild(meta);
    }
    if (meta) {
      meta.setAttribute('content', 'width=device-width, initial-scale=1.0');
    }
    var style = doc.getElementById('campus-fit-style');
    if (!style && head) {
      style = doc.createElement('style');
      style.id = 'campus-fit-style';
      head.appendChild(style);
    }
    var hideScrollbarCss = 'html::-webkit-scrollbar,body::-webkit-scrollbar,*::-webkit-scrollbar{display:none!important;width:0!important;height:0!important;}html,body,*{scrollbar-width:none!important;-ms-overflow-style:none!important;}';
    if (style) {
      style.textContent = 'img{max-width:100%!important;height:auto!important;}' + hideScrollbarCss;
    }
    var fit = function () {
      var viewWidth = window.innerWidth || html.clientWidth;
      var vv = window.visualViewport;
      // 学工(xsfw)、校园卡(publicapp) 等电脑版服务页没有 viewport meta，
      // 布局视口仍是 1132~1152px，但手机真正能看到的只有 visualViewport 宽度（约 366px）。
      // 这里按可见宽度判断，必要时整体缩放，否则内容会在屏幕右侧、看起来像白屏。
      if (vv && vv.width && vv.width > 0 && vv.width < viewWidth) {
        viewWidth = vv.width;
      }
      var contentWidth = Math.max(html.scrollWidth, body.scrollWidth);
      if (viewWidth > 0 && contentWidth > viewWidth + 6) {
        var scale = viewWidth / contentWidth;
        if (scale > 0.2 && scale < 1) {
          body.style.zoom = scale;
          if (style) {
            style.textContent = 'img{max-width:100%!important;height:auto!important;}html,body{overflow-x:hidden!important;}' + hideScrollbarCss;
          }
        }
      }
    };
    fit();
    window.setTimeout(fit, 500);
    window.setTimeout(fit, 1500);
    window.addEventListener('resize', function () {
      window.setTimeout(fit, 200);
    });
  } catch (e) {}
})();`;

/**
 * 融合门户的工作台内容在一个同源 iframe 里，并且仍然是 1280px 的电脑模板。
 * 这段 CSS 会把 iframe 里的左侧栏、双列卡片改成单列纵向，并去掉最小宽度。
 */
export const PORTAL_FRAME_CSS: string = `
html, body, #app, .__panel, .__view, .vs-con-main, .vs-con-body, #template_home, .home {
  scrollbar-width: none !important;
  -ms-overflow-style: none !important;
}
html::-webkit-scrollbar,
body::-webkit-scrollbar,
*::-webkit-scrollbar {
  width: 0 !important;
  height: 0 !important;
  display: none !important;
  background: transparent !important;
}
html, body, #app, .__panel, .__view, .vs-con-main, .vs-con-body, #template_home, .home {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  box-sizing: border-box !important;
}
html, body {
  overflow-x: hidden !important;
  margin: 0 !important;
}
.vs-con-body {
  display: block !important;
  flex: 0 0 auto !important;
}
#template_home,
#template_home * {
  box-sizing: border-box !important;
  max-width: 100% !important;
}
#template_home {
  overflow-x: hidden !important;
}
/* “全部服务”等页面使用 #template_common 和 .common，需要同样压成手机宽度 */
#template_common,
#template_common *,
.tempalteConWrap,
.tempalteConWrap * {
  box-sizing: border-box !important;
  max-width: 100% !important;
}
#template_common {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  height: auto !important;
  display: block !important;
  overflow-x: hidden !important;
}
#template_common .common {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  display: block !important;
}
#template_common .content__wrapper {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  display: flex !important;
  flex-direction: column !important;
  padding: 0 !important;
  margin: 0 !important;
  border-radius: 0 !important;
  background: #fff !important;
}
/* 白色背景铺满整行，但给标题和服务列表保留左右 12px 的内容边距 */
#template_common .gateway-card {
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 !important;
  padding: 0 12px !important;
  box-sizing: border-box !important;
}
#template_common .allServiceCard,
#template_common .city_body,
#template_common .city_list,
#template_common .favoriteapp,
#template_common .li-item {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
}
#template_common .city_body {
  display: block !important;
}
#template_common .city_list,
#template_common .favoriteapp {
  display: block !important;
}
#template_common .favoriteapp ul.asul {
  display: flex !important;
  flex-direction: column !important;
  flex-wrap: nowrap !important;
}
#template_common .favoriteapp ul.asul > li {
  width: 100% !important;
  max-width: 100% !important;
  flex: 0 0 auto !important;
}
#template_common .favoriteapp ul.asul > li > .li-item {
  width: 100% !important;
  max-width: 100% !important;
}
#template_common .li-item {
  display: flex !important;
  margin-bottom: 8px !important;
}
#template_home .home,
#template_home .home__header,
#template_home .search__bar,
#template_home .search__tab,
#template_home .pos-relative,
#template_home .content__wrapper,
#template_home .content__left,
#template_home .content__right,
#template_home .we-main,
#template_home .gateway-rows,
#template_home .we-row,
#template_home .we-row > [class*="we-col"] {
  min-width: 0 !important;
}
#template_home, .home {
  display: block !important;
  height: auto !important;
}
.home__bg-wrap {
  width: 100% !important;
  height: 228px !important;
  overflow: hidden !important;
}
.home__bg {
  width: 100% !important;
  height: 228px !important;
  object-fit: cover !important;
}
.home__header {
  width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  flex-wrap: wrap !important;
  align-items: center !important;
  padding: 8px 12px !important;
  box-sizing: border-box !important;
}
.header__title {
  width: auto !important;
  height: auto !important;
  max-width: 58vw !important;
  flex: 0 1 auto !important;
  order: 1 !important;
}
.header__title img {
  max-width: 100% !important;
  max-height: 40px !important;
  width: auto !important;
  height: auto !important;
}
.we-header.home__menu {
  order: 3 !important;
  flex: 1 1 100% !important;
  width: 100% !important;
  height: auto !important;
  min-width: 0 !important;
  padding: 0 !important;
}
.login__wrap {
  order: 2 !important;
  width: auto !important;
  height: auto !important;
  flex: 0 0 auto !important;
  margin-left: auto !important;
}
.login__wrap .nav {
  display: none !important;
}
.we-header .el-menu {
  width: auto !important;
  height: auto !important;
  margin: 0 !important;
}
.we-header .el-menu-item {
  height: 36px !important;
  line-height: 36px !important;
  padding: 0 12px !important;
  font-size: 14px !important;
}
.we-header .el-menu-item:first-child {
  padding-left: 0 !important;
}
.search__bar,
#template_home .home > .search__bar {
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 !important;
  padding: 8px 12px 0 12px !important;
  box-sizing: border-box !important;
}
.search__tab {
  width: 100% !important;
  margin: 0 0 8px 0 !important;
  white-space: nowrap !important;
  overflow-x: auto !important;
}
.search__tab__item {
  padding: 0 10px !important;
}
.pos-relative {
  width: 100% !important;
}
.search__bar input {
  width: 100% !important;
  max-width: 100% !important;
  box-sizing: border-box !important;
}
.content__wrapper {
  display: flex !important;
  flex-direction: column !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  min-width: 0 !important;
  margin: 12px 0 0 0 !important;
  padding: 0 12px !important;
  box-sizing: border-box !important;
}
.content__left {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  height: auto !important;
  flex: 0 0 auto !important;
  margin: 0 0 12px 0 !important;
  padding: 0 !important;
}
/* 学校模板滚动时会把左侧栏改成 position:fixed，并在右栏加 margin-left，手机上会盖住正文 */
#template_home .content__left {
  position: static !important;
  top: auto !important;
  right: auto !important;
  bottom: auto !important;
  left: auto !important;
  height: auto !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 12px 0 !important;
}
#template_home .content__right {
  margin: 0 !important;
  margin-left: 0 !important;
  width: 100% !important;
}
.content__right,
.content__right.we-container,
main.we-main {
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  min-width: 0 !important;
  flex: 0 0 auto !important;
  display: block !important;
}
.gateway-rows {
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  min-width: 0 !important;
}
.we-row {
  display: flex !important;
  flex-direction: column !important;
  flex-wrap: nowrap !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  min-width: 0 !important;
  margin: 0 !important;
}
.we-row > [class*="we-col"] {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  float: none !important;
  flex: 0 0 auto !important;
  padding-left: 0 !important;
  padding-right: 0 !important;
  margin-left: 0 !important;
  margin-right: 0 !important;
  margin-bottom: 12px !important;
  box-sizing: border-box !important;
}
/* 热门服务 / 推荐服务原模板把每个条目固定成 154px，文字区只有 68px；
   在手机上改用整行条目，让标题用上卡片右侧的大块空白。 */
#template_home .hotApp-list,
#template_home .recommendapp-list {
  width: 100% !important;
  max-width: 100% !important;
}
#template_home ul:has(> li > .hotApp-list),
#template_home ul:has(> li > .recommendapp-list) {
  display: flex !important;
  flex-direction: column !important;
  flex-wrap: nowrap !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
}
#template_home ul:has(> li > .hotApp-list) > li,
#template_home ul:has(> li > .recommendapp-list) > li {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  flex: 0 0 auto !important;
}
#template_home .hotApp-center,
#template_home .recommendapp-center {
  width: auto !important;
  max-width: 100% !important;
  flex: 1 1 auto !important;
}
#template_home .hotApp-center .we-tooltip,
#template_home .recommendapp-center .we-tooltip {
  width: auto !important;
  max-width: 100% !important;
}
.we-footer,
.nxz-site-footer {
  width: 100% !important;
  min-width: 0 !important;
  height: auto !important;
}
`;

/**
 * 在融合门户顶层页面里运行：
 * 1. 只隐藏“移动端兼容性”那一条提示，其他 qmsg 提示（权限、错误等）保持可见；
 * 2. 把适配 CSS 注入同源 iframe；
 * 3. 所有服务点击统一走学校手机端入口 openServiceMobileReal（学校“全部服务”
 *    页在手机模式下本来就走这里）。有 mobileAccessUrl 的服务会真正使用手机
 *    地址；只配了 pcAccessUrl 的 PC 服务由学校手机入口逻辑回退到 pcAccessUrl
 *    并携带签到 gid。桌面 ServiceShow 在当前 ArkWeb 下返回“服务暂时无法访问”，
 *    不再使用。若登录态已过期，手机入口生成的 gid 会在登录后失效，jwapp 会报
 *    “非法的页面跳转”；必须先恢复登录态再点。
 */
export function buildPortalFrameFitScript(): string {
  const cssJson: string = JSON.stringify(PORTAL_FRAME_CSS);
  return `(function () {
  try {
    var topStyle = document.getElementById('campus-top-style');
    if (!topStyle) {
      topStyle = document.createElement('style');
      topStyle.id = 'campus-top-style';
      (document.head || document.documentElement).appendChild(topStyle);
    }
    topStyle.textContent = '';
    var hideCompat = function () {
      try {
        var items = document.querySelectorAll('.qmsg-item');
        for (var i = 0; i < items.length; i++) {
          var txt = items[i].textContent || '';
          if (txt.indexOf('当前展示方案在移动端存在兼容性问题') >= 0) {
            items[i].style.display = 'none';
          }
        }
      } catch (e) {}
    };
    hideCompat();
    if (!window.__campusCompatTimer) {
      window.__campusCompatTimer = setInterval(hideCompat, 600);
    }
    var patchShell = function (win) {
      try {
        if (!win || !win.shell || !win.shell.openService) { return; }
        if (win.__campusOpenServicePatched) { return; }
        var original = win.shell.openService;
        win.shell.openService = function () {
          try {
            if (win.shell.openServiceMobileReal) {
              return win.shell.openServiceMobileReal.apply(win.shell, arguments);
            }
          } catch (e) {}
          return original.apply(win.shell, arguments);
        };
        win.__campusOpenServicePatched = true;
      } catch (e) {}
    };
    patchShell(window);
    var css = ${cssJson};
    var inject = function () {
      try {
        var f = document.querySelector('iframe');
        if (!f) { return; }
        try { patchShell(f.contentWindow); } catch (e) {}
        var d;
        try { d = f.contentDocument; } catch (e) { return; }
        if (!d || !d.head) { return; }
        var s = d.getElementById('campus-mobile-style');
        if (!s) {
          s = d.createElement('style');
          s.id = 'campus-mobile-style';
          d.head.appendChild(s);
          var panel = d.querySelector('.__panel');
          if (panel) { panel.scrollLeft = 0; }
          var view = d.querySelector('.__view');
          if (view) { view.scrollLeft = 0; }
        }
        if (s.textContent !== css) { s.textContent = css; }
        // 推荐服务的标题是页面 JS 按初始宽度截断的，宽度放宽后需要触发一次 resize 重新排版
        var truncatedSig = '';
        var recTitles = d.querySelectorAll('.recommendapp-center h3');
        for (var i = 0; i < recTitles.length; i++) {
          var t = (recTitles[i].innerText || '').replace(/\\s+/g, ' ').trim();
          if (t.indexOf('…') >= 0) { truncatedSig += t + '|'; }
        }
        if (truncatedSig.length > 0) {
          if (window.__campusRecTruncSig !== truncatedSig) {
            window.__campusRecTruncSig = truncatedSig;
            try { f.contentWindow.dispatchEvent(new Event('resize')); } catch (e) {}
          }
        } else {
          window.__campusRecTruncSig = '';
        }
      } catch (e) {}
    };
    inject();
    if (window.__campusFrameFitTimer) { clearInterval(window.__campusFrameFitTimer); }
    window.__campusFrameFitTimer = setInterval(inject, 900);
    window.setTimeout(inject, 500);
    window.setTimeout(inject, 1500);
  } catch (e) {}
})();`;
}
