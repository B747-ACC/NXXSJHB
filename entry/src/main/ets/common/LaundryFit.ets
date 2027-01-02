/**
 * 胖乖生活「我的订单」页过滤脚本（javaScriptOnDocumentStart）。
 *
 * 只保留进行中的洗衣订单：
 * - 页面登录失效时，H5 自己会回到登录页；
 * - 订单列表里只显示状态为“使用中 / 设备异常，已暂停”的订单；
 * - 已完成、已退款、扣款订单等历史列表隐藏；
 * - 没有进行中订单时，给出一条空状态提示；
 * - 订单详情的“剩余时间”每秒递减（H5 原本只在加载时计算一次，不会刷新）。
 */
export const LAUNDRY_ORDERS_FILTER_SCRIPT: string = `(function () {
  try {
    var host = window.location.hostname || '';
    if (host.indexOf('qiekj.com') < 0) {
      return;
    }
    var activeLabels = ['使用中', '设备异常，已暂停'];
    var emptyId = 'campus-laundry-orders-empty';
    var styleId = 'campus-laundry-orders-style';
    var lastRoutePush = 0;

    function ensureStyle() {
      if (document.getElementById(styleId)) {
        return;
      }
      var style = document.createElement('style');
      style.id = styleId;
      style.textContent = '.pge-home-wrapper{display:none !important;}' +
        '.order-list-tabs{display:none !important;}' +
        '.no-more{display:none !important;}' +
        '.footer{display:none !important;}';
      (document.head || document.documentElement).appendChild(style);
    }

    function hideFalseToast() {
      var nodes = document.querySelectorAll('.mint-toast');
      for (var i = 0; i < nodes.length; i++) {
        if ((nodes[i].textContent || '').indexOf('获取定位信息失败(UA)') >= 0) {
          nodes[i].style.display = 'none';
        }
      }
    }

    function ensureOrderRoute() {
      try {
        var appEl = document.querySelector('#app');
        var vm = appEl && appEl.firstElementChild && appEl.firstElementChild.__vue__;
        var router = vm && vm.$router;
        if (!router || !router.currentRoute) {
          return;
        }
        var path = router.currentRoute.path || '';
        if (path !== '/') {
          return;
        }
        var now = Date.now();
        if (now - lastRoutePush < 1200) {
          return;
        }
        lastRoutePush = now;
        router.replace('/pages/order/orderList/orderList');
      } catch (e) {}
    }

    function filterCards() {
      var cards = document.querySelectorAll('.cmp-order-list');
      var visible = 0;
      for (var i = 0; i < cards.length; i++) {
        var statusEl = cards[i].querySelector('.order-status');
        var statusText = statusEl ? (statusEl.textContent || '').trim() : '';
        var active = false;
        for (var j = 0; j < activeLabels.length; j++) {
          if (statusText.indexOf(activeLabels[j]) >= 0) {
            active = true;
            break;
          }
        }
        cards[i].style.display = active ? '' : 'none';
        if (active) {
          visible++;
        }
      }
      var empty = document.getElementById(emptyId);
      if (cards.length > 0 && visible === 0) {
        if (!empty) {
          empty = document.createElement('div');
          empty.id = emptyId;
          empty.style.cssText = 'padding:48px 16px;text-align:center;color:#6B7280;font-size:14px;';
          empty.textContent = '当前没有正在进行的订单';
          var anchor = document.querySelector('.orderList-wrapper');
          if (anchor && anchor.parentNode) {
            anchor.parentNode.insertBefore(empty, anchor);
          } else if (document.body) {
            document.body.appendChild(empty);
          }
        }
        empty.style.display = '';
      } else if (empty) {
        empty.style.display = 'none';
      }
    }

    var detailVm = null;
    var detailTimer = 0;
    var detailLastTick = 0;
    var detailLookupAt = 0;

    function findDetailVm() {
      var nodes = document.querySelectorAll('#app *');
      for (var i = 0; i < nodes.length; i++) {
        var vm = nodes[i].__vue__;
        if (vm && vm.orderDetail && typeof vm.completeTime === 'number' && vm.completeTimeStr !== undefined) {
          return vm;
        }
      }
      return null;
    }

    function stopDetailCountdown() {
      if (detailTimer) {
        clearInterval(detailTimer);
        detailTimer = 0;
      }
      detailVm = null;
    }

    function tickDetailCountdown() {
      try {
        if (!document.querySelector('.pge-orderDetail-wrapper')) {
          stopDetailCountdown();
          return;
        }
        var vm = detailVm;
        if (!vm) {
          return;
        }
        var now = Date.now();
        var elapsed = Math.floor((now - detailLastTick) / 1000);
        if (elapsed <= 0) {
          return;
        }
        detailLastTick += elapsed * 1000;
        var remain = Number(vm.completeTime);
        if (!(remain > 0)) {
          return;
        }
        remain = Math.max(0, remain - elapsed);
        vm.completeTime = remain;
        if (remain > 0) {
          var mm = Math.floor(remain / 60);
          var ss = remain % 60;
          vm.completeTimeStr = '剩余时间' + mm + ':' + (ss < 10 ? '0' + ss : ss);
        } else {
          vm.completeTimeStr = 0;
          if (!vm.__campusCompletionRefreshed) {
            vm.__campusCompletionRefreshed = true;
            try {
              if (typeof vm.getOrderDetail === 'function' && vm.orderDetail && vm.orderDetail.id) {
                vm.getOrderDetail({ orderId: vm.orderDetail.id });
              }
            } catch (e) {}
          }
        }
      } catch (e) {}
    }

    function ensureDetailCountdown() {
      try {
        if (!document.querySelector('.pge-orderDetail-wrapper')) {
          stopDetailCountdown();
          return;
        }
        if (!detailVm) {
          var now = Date.now();
          if (now - detailLookupAt < 800) {
            return;
          }
          detailLookupAt = now;
          detailVm = findDetailVm();
          if (!detailVm) {
            return;
          }
        }
        if (!detailTimer) {
          detailLastTick = Date.now();
          detailTimer = setInterval(tickDetailCountdown, 1000);
        }
        scheduleDetailReminder();
      } catch (e) {}
    }

    var orderReminderRequests = {};
    var orderReminderLastAttempt = {};

    function sendOrderReminder(info) {
      try {
        var bridge = window.campusLaundry;
        if (!bridge || typeof bridge.scheduleOrderReminder !== 'function') {
          return false;
        }
        bridge.scheduleOrderReminder(JSON.stringify(info));
        return true;
      } catch (e) {
        return false;
      }
    }

    function scheduleDetailReminder() {
      try {
        var vm = detailVm;
        if (!vm || !vm.orderDetail || vm.__campusReminderScheduled) {
          return;
        }
        var remain = Number(vm.completeTime);
        if (!(remain > 0)) {
          return;
        }
        var od = vm.orderDetail;
        var service = od.machineFunctionName || (od.lineItems && od.lineItems[0] && od.lineItems[0].skuName) || '';
        var scheduled = sendOrderReminder({
          id: String(od.id || ''),
          remainingSeconds: remain,
          shop: od.shopName || '',
          machine: od.machineName || '',
          service: service
        });
        if (scheduled) {
          vm.__campusReminderScheduled = true;
        }
      } catch (e) {}
    }

    function scheduleListOrderReminders() {
      try {
        var cards = document.querySelectorAll('.cmp-order-list');
        if (!cards || cards.length === 0) {
          return;
        }
        var app = window.getApp ? window.getApp() : null;
        if (!app || typeof app.$post !== 'function') {
          return;
        }
        var core = app.globalData && app.globalData.utils && app.globalData.utils.core;
        for (var i = 0; i < cards.length; i++) {
          var card = cards[i];
          var statusEl = card.querySelector('.order-status');
          var statusText = statusEl ? (statusEl.textContent || '').trim() : '';
          if (statusText.indexOf('使用中') < 0) {
            continue;
          }
          var head = card.querySelector('.head');
          var id = head ? head.getAttribute('data-id') : '';
          if (!id) {
            continue;
          }
          if (orderReminderRequests[id] === 'sent' || orderReminderRequests[id] === 'pending') {
            continue;
          }
          var now = Date.now();
          if (orderReminderLastAttempt[id] && now - orderReminderLastAttempt[id] < 20000) {
            continue;
          }
          orderReminderLastAttempt[id] = now;
          orderReminderRequests[id] = 'pending';
          (function (orderId) {
            app.$post('order/detail', { orderId: orderId }).then(function (detail) {
              try {
                if (!detail || Number(detail.orderStatus) !== 2) {
                  orderReminderRequests[orderId] = '';
                  return;
                }
                var remain = 0;
                if (core && typeof core.countDown === 'function' && detail.completeTime) {
                  remain = -1 * Number(core.countDown(detail.completeTime));
                }
                if (!(remain > 0)) {
                  orderReminderRequests[orderId] = '';
                  return;
                }
                var service = detail.machineFunctionName ||
                  (detail.lineItems && detail.lineItems[0] && detail.lineItems[0].skuName) || '';
                var scheduled = sendOrderReminder({
                  id: String(detail.id || orderId),
                  remainingSeconds: remain,
                  shop: detail.shopName || '',
                  machine: detail.machineName || '',
                  service: service
                });
                orderReminderRequests[orderId] = scheduled ? 'sent' : '';
              } catch (e) {
                orderReminderRequests[orderId] = '';
              }
            }).catch(function () {
              orderReminderRequests[orderId] = '';
            });
          })(String(id));
        }
      } catch (e) {}
    }

    function boot() {
      ensureStyle();
      hideFalseToast();
      filterCards();
      ensureOrderRoute();
      ensureDetailCountdown();
      scheduleListOrderReminders();
      if (window.MutationObserver && document.body) {
        new MutationObserver(function () {
          hideFalseToast();
          filterCards();
          ensureOrderRoute();
          ensureDetailCountdown();
          scheduleListOrderReminders();
        }).observe(document.body, {
          childList: true,
          subtree: true,
          characterData: true
        });
      }
    }

    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', boot, { once: true });
    } else {
      boot();
    }
  } catch (e) {}
})();`;

/**
 * 退出当前胖乖 H5 账号（更换账号前调用）。
 * 只清当前 h5.qiekj.com 站点保存在本机的登录凭据；之后由原生重新加载 /login。
 */
export const LAUNDRY_CLEAR_ACCOUNT_SCRIPT: string = `(function () {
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
})();`;
