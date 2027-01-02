(function () {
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
})();