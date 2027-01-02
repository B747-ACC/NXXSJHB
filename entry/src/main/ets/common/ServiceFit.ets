/**
 * AppCASB 服务页统一移动化适配。
 * 这些服务大多使用同一套 Ant Design Vue 侧栏布局；
 * 侧栏占掉大部分宽度后正文只剩几十像素，必须把侧栏改成抽屉、正文撑满。
 */
export const SERVICE_FIT_CSS: string = `
body.campus-service-ready { overflow-x: hidden !important; }
body.campus-service-ready .app-visit-container {
  width: 100% !important;
  max-width: 100% !important;
  height: 100vh !important;
  min-height: 100vh !important;
  overflow: hidden !important;
}
body.campus-service-ready .app-visit-sider {
  position: fixed !important;
  top: 0 !important;
  bottom: 0 !important;
  left: 0 !important;
  width: 82vw !important;
  max-width: 300px !important;
  height: 100vh !important;
  z-index: 2147483000 !important;
  transform: translateX(-105%) !important;
  transition: transform .2s ease !important;
  box-shadow: 2px 0 16px rgba(0, 0, 0, .25) !important;
  overflow-y: auto !important;
  flex: 0 0 auto !important;
}
body.campus-service-sider-open .app-visit-sider {
  transform: translateX(0) !important;
}
body.campus-service-ready .app-visit-main {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  flex: 1 1 100% !important;
  margin-left: 0 !important;
  overflow-x: hidden !important;
}
body.campus-service-ready .app-visit-main .ant-layout-content,
body.campus-service-ready .app-visit-main .ant-card,
body.campus-service-ready .app-visit-main .ant-card-body,
body.campus-service-ready .app-visit-main .ant-table-wrapper {
  min-width: 0 !important;
  max-width: 100% !important;
}
body.campus-service-ready .app-visit-main .ant-table-wrapper {
  overflow-x: auto !important;
  -webkit-overflow-scrolling: touch !important;
}
body.campus-service-ready .app-visit-main .ant-form-inline {
  flex-wrap: wrap !important;
}
body.campus-service-ready .app-visit-main .ant-form-item {
  max-width: 100% !important;
}
body.campus-service-ready .app-visit-main .ant-input,
body.campus-service-ready .app-visit-main .ant-input-affix-wrapper,
body.campus-service-ready .app-visit-main .ant-select {
  max-width: 100% !important;
}
body.campus-service-ready .app-visit-main .flow-list-header {
  flex-wrap: wrap !important;
  height: auto !important;
  min-height: 40px !important;
  row-gap: 6px !important;
}
body.campus-service-ready .app-visit-main .flow-list-header > .right-bar {
  flex: 1 1 100% !important;
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  height: auto !important;
  display: flex !important;
  flex-wrap: wrap !important;
  justify-content: flex-start !important;
  gap: 6px 8px !important;
}
body.campus-service-ready .app-visit-main .flow-list-header .dit-input-search {
  flex: 1 1 160px !important;
  width: auto !important;
  max-width: 100% !important;
  min-width: 0 !important;
}
body.campus-service-ready .app-visit-main .flow-list-header .flow-btn {
  margin-left: 0 !important;
}
#campus-service-menu-btn {
  position: fixed !important;
  left: 0 !important;
  top: 50% !important;
  bottom: auto !important;
  transform: translateY(-50%) !important;
  z-index: 2147482998 !important;
  width: 28px !important;
  height: 56px !important;
  min-width: 0 !important;
  padding: 0 !important;
  border: 0 !important;
  border-radius: 0 14px 14px 0 !important;
  background: rgba(255, 255, 255, .95) !important;
  color: #5b21b6 !important;
  font-size: 12px !important;
  line-height: 1 !important;
  letter-spacing: 2px !important;
  writing-mode: vertical-rl !important;
  text-orientation: upright !important;
  display: flex !important;
  align-items: center !important;
  justify-content: center !important;
  box-shadow: 2px 0 8px rgba(0, 0, 0, .12) !important;
}
body.campus-service-sider-open #campus-service-menu-btn {
  display: none !important;
}
.campus-service-mask {
  position: fixed !important;
  left: 0 !important;
  top: 0 !important;
  right: 0 !important;
  bottom: 0 !important;
  background: rgba(0, 0, 0, .35) !important;
  z-index: 2147482999 !important;
  display: none !important;
}
body.campus-service-sider-open .campus-service-mask {
  display: block !important;
}
`;

export const SERVICE_FIT_SCRIPT: string = `(function () {
  try {
    var css = ${JSON.stringify(SERVICE_FIT_CSS)};
    var head = document.head || document.documentElement;
    var style = document.getElementById('campus-service-style');
    if (!style) {
      style = document.createElement('style');
      style.id = 'campus-service-style';
      head.appendChild(style);
    }
    if (style.textContent !== css) {
      style.textContent = css;
    }
    var body = document.body;
    if (!body) {
      return;
    }
    var setup = function () {
      var container = document.querySelector('.app-visit-container');
      if (!container) {
        body.classList.remove('campus-service-ready');
        body.classList.remove('campus-service-sider-open');
        var oldButton = document.getElementById('campus-service-menu-btn');
        if (oldButton) { oldButton.remove(); }
        var oldMask = document.querySelector('.campus-service-mask');
        if (oldMask) { oldMask.remove(); }
        return;
      }
      body.classList.add('campus-service-ready');
      var sider = document.querySelector('.app-visit-sider');
      if (!sider) {
        body.classList.remove('campus-service-sider-open');
        var buttonWithoutSider = document.getElementById('campus-service-menu-btn');
        if (buttonWithoutSider) { buttonWithoutSider.remove(); }
        var maskWithoutSider = document.querySelector('.campus-service-mask');
        if (maskWithoutSider) { maskWithoutSider.remove(); }
        return;
      }
      if (!sider.getAttribute('data-campus-menu-bound')) {
        sider.setAttribute('data-campus-menu-bound', '1');
        sider.addEventListener('click', function (event) {
          var t = event.target;
          if (t && t.closest && t.closest('input,textarea')) {
            return;
          }
          setTimeout(function () {
            body.classList.remove('campus-service-sider-open');
          }, 180);
        });
      }
      var button = document.getElementById('campus-service-menu-btn');
      if (!button) {
        button = document.createElement('button');
        button.id = 'campus-service-menu-btn';
        button.type = 'button';
        button.innerText = '菜单';
        button.setAttribute('aria-label', '打开页面菜单');
        button.addEventListener('click', function (event) {
          event.preventDefault();
          body.classList.toggle('campus-service-sider-open');
        });
        body.appendChild(button);
      }
      if (!document.querySelector('.campus-service-mask')) {
        var mask = document.createElement('div');
        mask.className = 'campus-service-mask';
        mask.addEventListener('click', function () {
          body.classList.remove('campus-service-sider-open');
        });
        body.appendChild(mask);
      }
    };
    setup();
    if (!window.__campusServiceObserver) {
      window.__campusServiceObserver = new MutationObserver(function () {
        if (window.__campusServiceTimer) {
          return;
        }
        window.__campusServiceTimer = setTimeout(function () {
          window.__campusServiceTimer = null;
          setup();
        }, 250);
      });
      window.__campusServiceObserver.observe(document.documentElement, { childList: true, subtree: true });
    }
  } catch (e) {}
})();`;
