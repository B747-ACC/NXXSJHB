(function () {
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
})();