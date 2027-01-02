(function () {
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
})();