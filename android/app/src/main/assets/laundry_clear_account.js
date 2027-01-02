(function () {
  try {
    var host = window.location.hostname || '';
    if (host.indexOf('qiekj.com') < 0) {
      return 'skip';
    }
    try {
      window.localStorage.removeItem('token');
      window.localStorage.removeItem('uid');
      window.sessionStorage.clear();
    } catch (e) {}
    var names = ['AppToken', 'user_phone'];
    var expires = 'Thu, 01 Jan 1970 00:00:00 GMT';
    var paths = ['/', '/pages/order/orderList/orderList'];
    var domains = ['', '; domain=.qiekj.com', '; domain=h5.qiekj.com'];
    for (var i = 0; i < names.length; i++) {
      for (var j = 0; j < paths.length; j++) {
        for (var k = 0; k < domains.length; k++) {
          document.cookie = names[i] + '=; expires=' + expires + '; path=' + paths[j] + domains[k];
        }
      }
    }
    return 'cleared';
  } catch (e) {
    return 'err';
  }
})();
