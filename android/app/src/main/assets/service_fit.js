(function () {
  try {
    var css = "\nbody.campus-service-ready { overflow-x: hidden !important; }\nbody.campus-service-ready .app-visit-container {\n  width: 100% !important;\n  max-width: 100% !important;\n  height: 100vh !important;\n  min-height: 100vh !important;\n  overflow: hidden !important;\n}\nbody.campus-service-ready .app-visit-sider {\n  position: fixed !important;\n  top: 0 !important;\n  bottom: 0 !important;\n  left: 0 !important;\n  width: 82vw !important;\n  max-width: 300px !important;\n  height: 100vh !important;\n  z-index: 2147483000 !important;\n  transform: translateX(-105%) !important;\n  transition: transform .2s ease !important;\n  box-shadow: 2px 0 16px rgba(0, 0, 0, .25) !important;\n  overflow-y: auto !important;\n  flex: 0 0 auto !important;\n}\nbody.campus-service-sider-open .app-visit-sider {\n  transform: translateX(0) !important;\n}\nbody.campus-service-ready .app-visit-main {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  flex: 1 1 100% !important;\n  margin-left: 0 !important;\n  overflow-x: hidden !important;\n}\nbody.campus-service-ready .app-visit-main .ant-layout-content,\nbody.campus-service-ready .app-visit-main .ant-card,\nbody.campus-service-ready .app-visit-main .ant-card-body,\nbody.campus-service-ready .app-visit-main .ant-table-wrapper {\n  min-width: 0 !important;\n  max-width: 100% !important;\n}\nbody.campus-service-ready .app-visit-main .ant-table-wrapper {\n  overflow-x: auto !important;\n  -webkit-overflow-scrolling: touch !important;\n}\nbody.campus-service-ready .app-visit-main .ant-form-inline {\n  flex-wrap: wrap !important;\n}\nbody.campus-service-ready .app-visit-main .ant-form-item {\n  max-width: 100% !important;\n}\nbody.campus-service-ready .app-visit-main .ant-input,\nbody.campus-service-ready .app-visit-main .ant-input-affix-wrapper,\nbody.campus-service-ready .app-visit-main .ant-select {\n  max-width: 100% !important;\n}\nbody.campus-service-ready .app-visit-main .flow-list-header {\n  flex-wrap: wrap !important;\n  height: auto !important;\n  min-height: 40px !important;\n  row-gap: 6px !important;\n}\nbody.campus-service-ready .app-visit-main .flow-list-header > .right-bar {\n  flex: 1 1 100% !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  height: auto !important;\n  display: flex !important;\n  flex-wrap: wrap !important;\n  justify-content: flex-start !important;\n  gap: 6px 8px !important;\n}\nbody.campus-service-ready .app-visit-main .flow-list-header .dit-input-search {\n  flex: 1 1 160px !important;\n  width: auto !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n}\nbody.campus-service-ready .app-visit-main .flow-list-header .flow-btn {\n  margin-left: 0 !important;\n}\n#campus-service-menu-btn {\n  position: fixed !important;\n  left: 0 !important;\n  top: 50% !important;\n  bottom: auto !important;\n  transform: translateY(-50%) !important;\n  z-index: 2147482998 !important;\n  width: 28px !important;\n  height: 56px !important;\n  min-width: 0 !important;\n  padding: 0 !important;\n  border: 0 !important;\n  border-radius: 0 14px 14px 0 !important;\n  background: rgba(255, 255, 255, .95) !important;\n  color: #5b21b6 !important;\n  font-size: 12px !important;\n  line-height: 1 !important;\n  letter-spacing: 2px !important;\n  writing-mode: vertical-rl !important;\n  text-orientation: upright !important;\n  display: flex !important;\n  align-items: center !important;\n  justify-content: center !important;\n  box-shadow: 2px 0 8px rgba(0, 0, 0, .12) !important;\n}\nbody.campus-service-sider-open #campus-service-menu-btn {\n  display: none !important;\n}\n.campus-service-mask {\n  position: fixed !important;\n  left: 0 !important;\n  top: 0 !important;\n  right: 0 !important;\n  bottom: 0 !important;\n  background: rgba(0, 0, 0, .35) !important;\n  z-index: 2147482999 !important;\n  display: none !important;\n}\nbody.campus-service-sider-open .campus-service-mask {\n  display: block !important;\n}\n";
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
})();