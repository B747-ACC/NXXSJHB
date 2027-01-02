(function () {
  try {
    var host = window.location.hostname || '';
    if (host !== 'xsxk.njxzc.edu.cn' && host !== 'xk.njxzc.edu.cn') {
      return;
    }
    var saved = '';
    try {
      saved = (window.campusXsxk && window.campusXsxk.getToken)
        ? (window.campusXsxk.getToken() || '') : '';
    } catch (e) {}
    if (saved && !window.sessionStorage.getItem('token') &&
        !window.__campusXsxkRestoring) {
      window.__campusXsxkRestoring = true;
      window.sessionStorage.setItem('token', String(saved));
      window.location.reload();
    }
  } catch (e) {}
})();
