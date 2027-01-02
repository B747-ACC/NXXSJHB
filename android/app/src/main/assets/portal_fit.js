(function () {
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
})();