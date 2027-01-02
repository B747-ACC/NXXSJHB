(function () {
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
    // 与鸿蒙端一致：服务点击统一走学校手机端入口 openServiceMobileReal。
    // 它内部调 /serviceShow?isMobile=0 拿到带 gid 的服务地址（PC 布局），所以不会出现 jwapp 403；
    // 桌面 ServiceShow 路由拿不到 gid，会退化成无 gid 的 jwapp 地址并跳登录/403。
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
    var css = "\nhtml, body, #app, .__panel, .__view, .vs-con-main, .vs-con-body, #template_home, .home {\n  scrollbar-width: none !important;\n  -ms-overflow-style: none !important;\n}\nhtml::-webkit-scrollbar,\nbody::-webkit-scrollbar,\n*::-webkit-scrollbar {\n  width: 0 !important;\n  height: 0 !important;\n  display: none !important;\n  background: transparent !important;\n}\nhtml, body, #app, .__panel, .__view, .vs-con-main, .vs-con-body, #template_home, .home {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml, body {\n  overflow-x: hidden !important;\n  margin: 0 !important;\n}\n.vs-con-body {\n  display: block !important;\n  flex: 0 0 auto !important;\n}\n#template_home,\n#template_home * {\n  box-sizing: border-box !important;\n  max-width: 100% !important;\n}\n#template_home {\n  overflow-x: hidden !important;\n}\n/* “全部服务”等页面使用 #template_common 和 .common，需要同样压成手机宽度 */\n#template_common,\n#template_common *,\n.tempalteConWrap,\n.tempalteConWrap * {\n  box-sizing: border-box !important;\n  max-width: 100% !important;\n}\n#template_common {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  height: auto !important;\n  display: block !important;\n  overflow-x: hidden !important;\n}\n#template_common .common {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  display: block !important;\n}\n#template_common .content__wrapper {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  display: flex !important;\n  flex-direction: column !important;\n  padding: 0 !important;\n  margin: 0 !important;\n  border-radius: 0 !important;\n  background: #fff !important;\n}\n/* 白色背景铺满整行，但给标题和服务列表保留左右 12px 的内容边距 */\n#template_common .gateway-card {\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 !important;\n  padding: 0 12px !important;\n  box-sizing: border-box !important;\n}\n#template_common .allServiceCard,\n#template_common .city_body,\n#template_common .city_list,\n#template_common .favoriteapp,\n#template_common .li-item {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n}\n#template_common .city_body {\n  display: block !important;\n}\n#template_common .city_list,\n#template_common .favoriteapp {\n  display: block !important;\n}\n#template_common .favoriteapp ul.asul {\n  display: flex !important;\n  flex-direction: column !important;\n  flex-wrap: nowrap !important;\n}\n#template_common .favoriteapp ul.asul > li {\n  width: 100% !important;\n  max-width: 100% !important;\n  flex: 0 0 auto !important;\n}\n#template_common .favoriteapp ul.asul > li > .li-item {\n  width: 100% !important;\n  max-width: 100% !important;\n}\n#template_common .li-item {\n  display: flex !important;\n  margin-bottom: 8px !important;\n}\n#template_home .home,\n#template_home .home__header,\n#template_home .search__bar,\n#template_home .search__tab,\n#template_home .pos-relative,\n#template_home .content__wrapper,\n#template_home .content__left,\n#template_home .content__right,\n#template_home .we-main,\n#template_home .gateway-rows,\n#template_home .we-row,\n#template_home .we-row > [class*=\"we-col\"] {\n  min-width: 0 !important;\n}\n#template_home, .home {\n  display: block !important;\n  height: auto !important;\n}\n.home__bg-wrap {\n  width: 100% !important;\n  height: 228px !important;\n  overflow: hidden !important;\n}\n.home__bg {\n  width: 100% !important;\n  height: 228px !important;\n  object-fit: cover !important;\n}\n.home__header {\n  width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  flex-wrap: wrap !important;\n  align-items: center !important;\n  padding: 8px 12px !important;\n  box-sizing: border-box !important;\n}\n.header__title {\n  width: auto !important;\n  height: auto !important;\n  max-width: 58vw !important;\n  flex: 0 1 auto !important;\n  order: 1 !important;\n}\n.header__title img {\n  max-width: 100% !important;\n  max-height: 40px !important;\n  width: auto !important;\n  height: auto !important;\n}\n.we-header.home__menu {\n  order: 3 !important;\n  flex: 1 1 100% !important;\n  width: 100% !important;\n  height: auto !important;\n  min-width: 0 !important;\n  padding: 0 !important;\n}\n.login__wrap {\n  order: 2 !important;\n  width: auto !important;\n  height: auto !important;\n  flex: 0 0 auto !important;\n  margin-left: auto !important;\n}\n.login__wrap .nav {\n  display: none !important;\n}\n.we-header .el-menu {\n  width: auto !important;\n  height: auto !important;\n  margin: 0 !important;\n}\n.we-header .el-menu-item {\n  height: 36px !important;\n  line-height: 36px !important;\n  padding: 0 12px !important;\n  font-size: 14px !important;\n}\n.we-header .el-menu-item:first-child {\n  padding-left: 0 !important;\n}\n.search__bar,\n#template_home .home > .search__bar {\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 !important;\n  padding: 8px 12px 0 12px !important;\n  box-sizing: border-box !important;\n}\n.search__tab {\n  width: 100% !important;\n  margin: 0 0 8px 0 !important;\n  white-space: nowrap !important;\n  overflow-x: auto !important;\n}\n.search__tab__item {\n  padding: 0 10px !important;\n}\n.pos-relative {\n  width: 100% !important;\n}\n.search__bar input {\n  width: 100% !important;\n  max-width: 100% !important;\n  box-sizing: border-box !important;\n}\n.content__wrapper {\n  display: flex !important;\n  flex-direction: column !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  min-width: 0 !important;\n  margin: 12px 0 0 0 !important;\n  padding: 0 12px !important;\n  box-sizing: border-box !important;\n}\n.content__left {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  height: auto !important;\n  flex: 0 0 auto !important;\n  margin: 0 0 12px 0 !important;\n  padding: 0 !important;\n}\n/* 学校模板滚动时会把左侧栏改成 position:fixed，并在右栏加 margin-left，手机上会盖住正文 */\n#template_home .content__left {\n  position: static !important;\n  top: auto !important;\n  right: auto !important;\n  bottom: auto !important;\n  left: auto !important;\n  height: auto !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 12px 0 !important;\n}\n#template_home .content__right {\n  margin: 0 !important;\n  margin-left: 0 !important;\n  width: 100% !important;\n}\n.content__right,\n.content__right.we-container,\nmain.we-main {\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  min-width: 0 !important;\n  flex: 0 0 auto !important;\n  display: block !important;\n}\n.gateway-rows {\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  min-width: 0 !important;\n}\n.we-row {\n  display: flex !important;\n  flex-direction: column !important;\n  flex-wrap: nowrap !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  min-width: 0 !important;\n  margin: 0 !important;\n}\n.we-row > [class*=\"we-col\"] {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  float: none !important;\n  flex: 0 0 auto !important;\n  padding-left: 0 !important;\n  padding-right: 0 !important;\n  margin-left: 0 !important;\n  margin-right: 0 !important;\n  margin-bottom: 12px !important;\n  box-sizing: border-box !important;\n}\n/* 热门服务 / 推荐服务原模板把每个条目固定成 154px，文字区只有 68px；\n   在手机上改用整行条目，让标题用上卡片右侧的大块空白。 */\n#template_home .hotApp-list,\n#template_home .recommendapp-list {\n  width: 100% !important;\n  max-width: 100% !important;\n}\n#template_home ul:has(> li > .hotApp-list),\n#template_home ul:has(> li > .recommendapp-list) {\n  display: flex !important;\n  flex-direction: column !important;\n  flex-wrap: nowrap !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n}\n#template_home ul:has(> li > .hotApp-list) > li,\n#template_home ul:has(> li > .recommendapp-list) > li {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  flex: 0 0 auto !important;\n}\n#template_home .hotApp-center,\n#template_home .recommendapp-center {\n  width: auto !important;\n  max-width: 100% !important;\n  flex: 1 1 auto !important;\n}\n#template_home .hotApp-center .we-tooltip,\n#template_home .recommendapp-center .we-tooltip {\n  width: auto !important;\n  max-width: 100% !important;\n}\n.we-footer,\n.nxz-site-footer {\n  width: 100% !important;\n  min-width: 0 !important;\n  height: auto !important;\n}\n";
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
          var t = (recTitles[i].innerText || '').replace(/\s+/g, ' ').trim();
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
})();