(function () {
  try {
    var css = ${JSON.stringify(JWAPP_FIT_CSS)};
    var head = document.head || document.documentElement;
    var style = document.getElementById('campus-jwapp-style');
    if (!style) {
      style = document.createElement('style');
      style.id = 'campus-jwapp-style';
      head.appendChild(style);
    }
    if (style.textContent !== css) {
      style.textContent = css;
    }
    var path = location.pathname || '';
    var isKx = path.indexOf('/jwapp/sys/kxjas') >= 0;
    var isWspj = path.indexOf('/jwapp/sys/wspjyyapp') >= 0;
    var isJwapp = isKx || isWspj;
    var html = document.documentElement;
    var body = document.body;
    var setClass = function (el, name, on) {
      if (!el) { return; }
      if (on) {
        if (!el.classList.contains(name)) { el.classList.add(name); }
      } else if (el.classList.contains(name)) {
        el.classList.remove(name);
      }
    };
    setClass(html, 'campus-jwapp', isJwapp);
    setClass(html, 'campus-kxjas', isKx);
    setClass(html, 'campus-wspj', isWspj);
    setClass(body, 'campus-jwapp', isJwapp);
    setClass(body, 'campus-kxjas', isKx);
    setClass(body, 'campus-wspj', isWspj);
    if (isWspj && !window.__campusWspjCheckRowClick) {
      // 学年学期这类多选下拉是 jqxListBox + 复选框，原页面只有点中 13px 的小方框才会切换，
      // 点文字整行没有反应，手机上很难操作。这里把整行点击转成对应的 jqx 勾选/取消。
      window.__campusWspjCheckRowClick = true;
      document.addEventListener('click', function (ev) {
        try {
          var target = ev.target;
          if (!target || !target.closest) { return; }
          var item = target.closest('.jqx-listitem-element');
          if (!item || target.closest('.chkbox') || !item.querySelector('.chkbox')) { return; }
          var inner = item.closest('.jqx-listbox');
          if (!inner || !window.jQuery) { return; }
          var data = jQuery.data(inner, 'jqxListBox');
          var inst = data && data.instance;
          if (!inst || !inst.getItem) { return; }
          var match = /^listitem([0-9]+)/.exec(item.id || '');
          if (!match) { return; }
          var it = inst.getItem(parseInt(match[1], 10));
          if (!it) { return; }
          ev.preventDefault();
          ev.stopPropagation();
          if (it.checked) {
            inst.uncheckItem(it);
          } else {
            inst.checkItem(it);
          }
        } catch (e) {}
      }, true);
    }
    if (isJwapp) {
      window.setTimeout(function () {
        try { window.dispatchEvent(new Event('resize')); } catch (e) {}
      }, 350);
      window.setTimeout(function () {
        try { window.dispatchEvent(new Event('resize')); } catch (e) {}
      }, 1200);
    }
    if (isWspj && !window.__campusWspjEnhanceObserver) {
      var formatNumber = function (value) {
        if (value === null || value === undefined) { return ''; }
        var n = Number(value);
        if (isNaN(n)) { return String(value); }
        return String(Math.round(n * 10) / 10);
      };
      var enhanceReportCharts = function () {
        try {
          if (!window.echarts) { return; }
          var chart = document.getElementById('xsyjzbechart');
          if (!chart) { return; }
          var inst = window.echarts.getInstanceByDom(chart);
          if (!inst) { return; }
          var option = inst.getOption();
          if (!option || !option.radar || !option.radar[0]) { return; }
          var radar = option.radar[0];
          var indicators = radar.indicator || [];
          if (!indicators.length) { return; }
          var names = [];
          var allNumeric = true;
          for (var i = 0; i < indicators.length; i++) {
            var indicatorName = String(indicators[i].name || '');
            names.push(indicatorName);
            if (isNaN(parseInt(indicatorName, 10)) ||
                String(parseInt(indicatorName, 10)) !== indicatorName) {
              allNumeric = false;
            }
          }
          if (allNumeric && chart.__campusRadarNames &&
              chart.__campusRadarNames.length === names.length) {
            names = chart.__campusRadarNames;
          }
          var radarSeries = null;
          var seriesList = option.series || [];
          for (var si = 0; si < seriesList.length; si++) {
            if (seriesList[si] && seriesList[si].type === 'radar') {
              radarSeries = seriesList[si];
              break;
            }
          }
          if (!radarSeries || !radarSeries.data) { return; }
          var myData = null;
          var schoolData = null;
          for (var di = 0; di < radarSeries.data.length; di++) {
            var dataItem = radarSeries.data[di];
            var seriesName = String(dataItem && dataItem.name ? dataItem.name : '');
            if (seriesName.indexOf('我的') >= 0) { myData = dataItem.value; }
            if (seriesName.indexOf('全校') >= 0) { schoolData = dataItem.value; }
          }
          if (!myData && radarSeries.data[0]) { myData = radarSeries.data[0].value; }
          if (!schoolData && radarSeries.data[1]) { schoolData = radarSeries.data[1].value; }
          var signature = JSON.stringify([names, myData, schoolData]);
          var list = chart.parentNode ? chart.parentNode.querySelector('.campus-radar-list') : null;
          if (chart.__campusRadarSignature === signature && list && list.children.length > 0) {
            return;
          }
          if (!list) {
            list = document.createElement('div');
            list.className = 'campus-radar-list';
            if (chart.parentNode) {
              chart.parentNode.insertBefore(list, chart.nextSibling);
            }
          }
          while (list.firstChild) { list.removeChild(list.firstChild); }
          for (var ni = 0; ni < names.length; ni++) {
            var row = document.createElement('div');
            row.className = 'campus-radar-row';
            var indexBox = document.createElement('span');
            indexBox.className = 'campus-radar-index';
            indexBox.textContent = String(ni + 1);
            var nameBox = document.createElement('span');
            nameBox.className = 'campus-radar-name';
            nameBox.textContent = names[ni];
            var valueBox = document.createElement('span');
            valueBox.className = 'campus-radar-value';
            var myValue = myData ? formatNumber(myData[ni]) : '';
            var schoolValue = schoolData ? formatNumber(schoolData[ni]) : '';
            var valueText = '';
            if (myValue !== '') { valueText += '我的 ' + myValue; }
            if (schoolValue !== '') {
              if (valueText !== '') { valueText += ' / '; }
              valueText += '全校 ' + schoolValue;
            }
            valueBox.textContent = valueText;
            row.appendChild(indexBox);
            row.appendChild(nameBox);
            row.appendChild(valueBox);
            list.appendChild(row);
          }
          chart.__campusRadarNames = names.slice();
          chart.__campusRadarSignature = signature;
          if (!allNumeric || !chart.__campusRadarStyled) {
            var newIndicators = [];
            for (var ii = 0; ii < indicators.length; ii++) {
              var indicator = indicators[ii];
              newIndicators.push({
                name: String(ii + 1),
                max: indicator.max,
                min: indicator.min,
                color: indicator.color
              });
            }
            var updatedRadar = {};
            for (var key in radar) {
              if (Object.prototype.hasOwnProperty.call(radar, key)) {
                updatedRadar[key] = radar[key];
              }
            }
            updatedRadar.indicator = newIndicators;
            updatedRadar.radius = '62%';
            updatedRadar.center = ['50%', '52%'];
            updatedRadar.nameGap = 8;
            updatedRadar.name = {
              show: true,
              textStyle: { fontSize: 11, color: '#6B7280' }
            };
            try {
              inst.setOption({ radar: [updatedRadar] });
            } catch (e) {}
            chart.__campusRadarStyled = true;
          }
          var courseChart = document.getElementById('kcpjycjechart');
          if (courseChart) {
            var courseInst = window.echarts.getInstanceByDom(courseChart);
            if (courseInst) {
              var courseOption = courseInst.getOption();
              if (courseOption && courseOption.xAxis && courseOption.xAxis[0]) {
                var courseNames = courseOption.xAxis[0].data || [];
                var courseSeries = courseOption.series || [];
                var courseSignature = JSON.stringify([courseNames, courseSeries]);
                var courseList = courseChart.parentNode ?
                  courseChart.parentNode.querySelector('.campus-radar-list') : null;
                if (courseChart.__campusCourseSignature !== courseSignature ||
                    !courseList || courseList.children.length === 0) {
                  if (!courseList) {
                    courseList = document.createElement('div');
                    courseList.className = 'campus-radar-list';
                    if (courseChart.parentNode) {
                      courseChart.parentNode.insertBefore(courseList, courseChart.nextSibling);
                    }
                  }
                  while (courseList.firstChild) { courseList.removeChild(courseList.firstChild); }
                  for (var ci = 0; ci < courseNames.length; ci++) {
                    var courseRow = document.createElement('div');
                    courseRow.className = 'campus-radar-row';
                    var courseIndex = document.createElement('span');
                    courseIndex.className = 'campus-radar-index';
                    courseIndex.textContent = String(ci + 1);
                    var courseName = document.createElement('span');
                    courseName.className = 'campus-radar-name';
                    courseName.textContent = courseNames[ci];
                    var courseValue = document.createElement('span');
                    courseValue.className = 'campus-radar-value';
                    var courseValueText = '';
                    for (var cs = 0; cs < courseSeries.length; cs++) {
                      var courseSerie = courseSeries[cs];
                      if (!courseSerie || !courseSerie.data) { continue; }
                      var cName = String(courseSerie.name || '').split('成绩').join('');
                      var cVal = formatNumber(courseSerie.data[ci]);
                      if (cName !== '') {
                        if (courseValueText !== '') { courseValueText += ' / '; }
                        courseValueText += cName + ' ' + cVal;
                      }
                    }
                    courseValue.textContent = courseValueText;
                    courseRow.appendChild(courseIndex);
                    courseRow.appendChild(courseName);
                    courseRow.appendChild(courseValue);
                    courseList.appendChild(courseRow);
                  }
                  courseChart.__campusCourseSignature = courseSignature;
                }
                if (!courseChart.__campusCourseStyled) {
                  var newXAxis = {};
                  var oldAxis = courseOption.xAxis[0];
                  for (var xkey in oldAxis) {
                    if (Object.prototype.hasOwnProperty.call(oldAxis, xkey)) {
                      newXAxis[xkey] = oldAxis[xkey];
                    }
                  }
                  newXAxis.axisLabel = { show: false };
                  newXAxis.axisTick = { show: false };
                  try {
                    courseInst.setOption({ xAxis: [newXAxis] });
                  } catch (e) {}
                  courseChart.__campusCourseStyled = true;
                }
              }
            }
          }
        } catch (e) {}
      };
      var decorateEmptyQueries = function () {
        try {
          var dialogs = document.querySelectorAll('.bh-paper-pile-dialog');
          for (var di = 0; di < dialogs.length; di++) {
            var dialog = dialogs[di];
            var header = dialog.querySelector('.bh-paper-pile-dialog-headerTitle');
            var title = header ? (header.textContent || '') : '';
            if (title.indexOf('反馈意见') < 0 && title.indexOf('放弃评教') < 0) {
              continue;
            }
            var grids = dialog.querySelectorAll('.jqx-grid');
            for (var gi = 0; gi < grids.length; gi++) {
              var grid = grids[gi];
              var isEmpty = (grid.textContent || '').indexOf('没有数据') >= 0;
              var emptyMessage = dialog.querySelector('.campus-empty-result');
              if (!isEmpty) {
                grid.classList.remove('campus-empty-query-grid');
                if (emptyMessage) { emptyMessage.style.display = 'none'; }
                continue;
              }
              grid.classList.add('campus-empty-query-grid');
              if (!emptyMessage) {
                emptyMessage = document.createElement('div');
                emptyMessage.className = 'campus-empty-result';
                if (grid.parentNode) {
                  grid.parentNode.insertBefore(emptyMessage, grid.nextSibling);
                }
              }
              var message = title.indexOf('反馈') >= 0 ? '暂无反馈意见' : '暂无放弃评教记录';
              if (emptyMessage.textContent !== message) {
                emptyMessage.textContent = message;
              }
              emptyMessage.style.display = 'block';
            }
          }
        } catch (e) {}
      };
      var enhanceTimer = null;
      var runEnhance = function () {
        try {
          if (document.querySelector('.xsbgdetail .echart')) {
            try { window.dispatchEvent(new Event('resize')); } catch (e) {}
            enhanceReportCharts();
            window.setTimeout(function () {
              try { window.dispatchEvent(new Event('resize')); } catch (e) {}
            }, 700);
          }
          decorateEmptyQueries();
        } catch (e) {}
      };
      var scheduleEnhance = function () {
        if (enhanceTimer) { window.clearTimeout(enhanceTimer); }
        enhanceTimer = window.setTimeout(runEnhance, 300);
      };
      window.__campusWspjEnhanceObserver = new MutationObserver(function () {
        scheduleEnhance();
      });
      window.__campusWspjEnhanceObserver.observe(document.documentElement, {
        childList: true,
        subtree: true
      });
      scheduleEnhance();
    }
  } catch (e) {}
})();