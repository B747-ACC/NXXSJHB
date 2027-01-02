/**
 * 选课系统页面注入脚本。
 *
 * 选课系统（xsxk.njxzc.edu.cn）自带响应式布局：窗口宽度小于 1000px 时切换手机版，
 * 所以 WebView 用手机 UA 打开即可，不需要像融合门户那样重排电脑版页面。
 * 这里只做两类事情：
 * 1. 登录态保护；
 * 2. 去掉手机 WebView 里不需要的滚动条和横向溢出。
 */

/**
 * 页面最早执行的脚本（javaScriptOnDocumentStart）。
 *
 * 登录 token 被选课系统存放在 sessionStorage 里。sessionStorage 在 WebView 重新创建、
 * 应用重启后会清空，页面就会重新回到登录框。这里在页面脚本执行前：
 * 1. 通过原生桥 campusXsxk.getToken() 取回上次保存的 token，写回 sessionStorage；
 * 2. 包装 sessionStorage 的 setItem/removeItem/clear，并在页面上轮询兜底，
 *    一旦登录/退出改变了 token，立即通知原生侧保存或清除。
 * 页面脚本执行时 sessionStorage 里已经带上 token，选课系统会直接进入已登录状态。
 */
export const XSXK_INIT_SCRIPT: string = `(function () {
  try {
    var host = window.location.hostname || '';
    if (host !== 'xsxk.njxzc.edu.cn' && host !== 'xk.njxzc.edu.cn') {
      return;
    }
    var session = window.sessionStorage;
    var bridge = window.campusXsxk;
    var saved = '';
    try {
      saved = (bridge && bridge.getToken) ? (bridge.getToken() || '') : '';
    } catch (e) {}
    if (!session.getItem('token') && saved) {
      session.setItem('token', String(saved));
    }
    if (window.__campusXsxkHooked) {
      return;
    }
    window.__campusXsxkHooked = true;
    var notify = function (value) {
      try {
        var api = window.campusXsxk;
        if (!api) {
          return;
        }
        if (value) {
          if (api.saveToken) {
            api.saveToken(String(value));
          }
        } else if (api.clearToken) {
          api.clearToken();
        }
      } catch (e) {}
    };
    try {
      var proto = window.Storage ? window.Storage.prototype : null;
      if (proto && proto.setItem) {
        var originalSet = proto.setItem;
        proto.setItem = function (key, value) {
          originalSet.call(this, key, value);
          if (this === window.sessionStorage && key === 'token') {
            notify(value);
          }
        };
        var originalRemove = proto.removeItem;
        proto.removeItem = function (key) {
          originalRemove.call(this, key);
          if (this === window.sessionStorage && key === 'token') {
            notify('');
          }
        };
        var originalClear = proto.clear;
        proto.clear = function () {
          originalClear.call(this);
          if (this === window.sessionStorage) {
            notify('');
          }
        };
      }
    } catch (e) {}
    var last = session.getItem('token') || '';
    window.setInterval(function () {
      try {
        var current = session.getItem('token') || '';
        if (current !== last) {
          last = current;
          notify(current);
        }
      } catch (e) {}
    }, 1000);
  } catch (e) {}
})();`;

/**
 * 页面加载完成后的样式注入：去掉滚动条、防止横向溢出。
 * 选课系统是 http 页面，内部还有 element-ui 的弹层，不能改 body 的宽度/缩放，
 * 否则下拉框和弹层定位会偏，所以这里只做安全的滚动条处理。
 */
export const XSXK_PAGE_SCRIPT: string = `(function () {
  try {
    var css = 'html::-webkit-scrollbar,body::-webkit-scrollbar,*::-webkit-scrollbar{display:none!important;width:0!important;height:0!important;}' +
      'html,body,*{scrollbar-width:none!important;-ms-overflow-style:none!important;}' +
      'html,body{overflow-x:hidden!important;}' +
      '#xsxkapp.grablessons.isMobile .card-item .label{white-space:nowrap!important;width:auto!important;margin-right:8px!important;}' +
      '#xsxkapp.grablessons.isMobile .card-item .value{width:auto!important;}';
    var style = document.getElementById('campus-xsxk-style');
    if (!style) {
      style = document.createElement('style');
      style.id = 'campus-xsxk-style';
      (document.head || document.documentElement).appendChild(style);
    }
    if (style.textContent !== css) {
      style.textContent = css;
    }
  } catch (e) {}
})();`;
