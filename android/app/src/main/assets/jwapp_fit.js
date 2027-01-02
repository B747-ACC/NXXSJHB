(function () {
  try {
    var css = "\nhtml.campus-jwapp,\nhtml.campus-jwapp body {\n  overflow-x: hidden !important;\n  max-width: 100% !important;\n}\nhtml.campus-jwapp body main,\nhtml.campus-jwapp body article,\nhtml.campus-jwapp body article > section,\nhtml.campus-jwapp body .bh-headerBar,\nhtml.campus-jwapp body .bh-headerBar-content,\nhtml.campus-jwapp body header.bh-header,\nhtml.campus-jwapp body .bh-header-bg,\nhtml.campus-jwapp body .bh-footer {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  margin-left: 0 !important;\n  margin-right: 0 !important;\n  left: 0 !important;\n  right: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-jwapp body main {\n  margin: 0 !important;\n  padding: 44px 12px 84px !important;\n  width: 100% !important;\n}\nhtml.campus-jwapp body article {\n  padding: 0 !important;\n  margin: 0 !important;\n}\nhtml.campus-jwapp body article > section {\n  padding: 0 !important;\n  margin: 0 !important;\n}\nhtml.campus-jwapp body .bh-header-bg {\n  height: 170px !important;\n}\nhtml.campus-jwapp body .bh-footer {\n  padding: 6px 12px !important;\n  height: auto !important;\n  margin-top: 4px !important;\n  background: transparent !important;\n  color: #9CA3AF !important;\n  box-shadow: none !important;\n}\nhtml.campus-jwapp body .bh-footer .bh-footer-content {\n  color: #9CA3AF !important;\n  font-size: 11px !important;\n  background: transparent !important;\n}\nhtml.campus-jwapp body .bh-footer-content {\n  width: 100% !important;\n  text-align: center !important;\n}\nhtml.campus-jwapp body .bh-headerBar-logo {\n  display: none !important;\n}\nhtml.campus-jwapp body .bh-headerBar {\n  height: 44px !important;\n}\nhtml.campus-jwapp body .bh-headerBar-content {\n  padding: 0 12px !important;\n}\nhtml.campus-jwapp body .bh-headerBar-title {\n  float: left !important;\n  width: auto !important;\n  max-width: calc(100% - 170px) !important;\n  height: 36px !important;\n  line-height: 36px !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  font-size: 16px !important;\n  font-weight: 600 !important;\n  white-space: nowrap !important;\n  overflow: hidden !important;\n  text-overflow: ellipsis !important;\n}\nhtml.campus-jwapp body .bh-headerBar-menu {\n  float: right !important;\n  height: 36px !important;\n  margin: 0 !important;\n}\nhtml.campus-jwapp body .bh-headerBar-roleSwitch {\n  max-width: 140px !important;\n  height: 28px !important;\n  line-height: 28px !important;\n  padding: 0 8px !important;\n  font-size: 12px !important;\n  white-space: nowrap !important;\n  overflow: hidden !important;\n  text-overflow: ellipsis !important;\n}\nhtml.campus-jwapp body .bh-headerBar-imgBlock {\n  display: none !important;\n}\n\n/* 通用全屏弹层：空闲教室详情和评教结果都使用 same bh-paper-pile-dialog\n   z-index 必须低于页面自己的 jqx 弹窗（更改学年学期等 jqxWindow 会动态分配 9000 左右）。\n   之前设为 100000 会把“更改”打开的 jqxWindow 整个压在下面，表现为点了没反应。 */\nhtml.campus-jwapp .bh-paper-pile-dialog {\n  position: fixed !important;\n  top: 0 !important;\n  left: 0 !important;\n  right: 0 !important;\n  bottom: 0 !important;\n  width: auto !important;\n  height: auto !important;\n  max-width: none !important;\n  max-height: none !important;\n  margin: 0 !important;\n  border-radius: 0 !important;\n  z-index: 8000 !important;\n}\n\n/* 更改学年学期等 jqxWindow：原页面按桌面宽度居中，手机竖屏会超出屏幕。\n   在 campus-wspj 范围内把它压到屏幕内并保持水平居中，内部表头和内容跟随宽度。 */\nhtml.campus-wspj .jqx-window {\n  left: 0 !important;\n  right: 0 !important;\n  width: auto !important;\n  max-width: 92% !important;\n  margin-left: auto !important;\n  margin-right: auto !important;\n}\nhtml.campus-wspj .jqx-window > .jqx-window-header,\nhtml.campus-wspj .jqx-window > .jqx-window-content {\n  width: auto !important;\n  box-sizing: border-box !important;\n}\n/* jqxWindow 里“学年学期”下拉列表本身是 300px 宽的桌面尺寸，限制一下避免超出屏幕 */\nhtml.campus-wspj .jqx-window [id^=\"listBoxjqxWidget\"] {\n  max-width: 92vw !important;\n}\nhtml.campus-jwapp .bh-paper-pile-dialog-container {\n  display: flex !important;\n  flex-direction: column !important;\n  width: 100% !important;\n  height: 100% !important;\n  max-width: none !important;\n  max-height: none !important;\n  margin: 0 !important;\n  border-radius: 0 !important;\n}\nhtml.campus-jwapp .bh-paper-pile-dialog-headerTitle {\n  position: relative !important;\n  z-index: 2 !important;\n  background: #fff !important;\n  flex: 0 0 auto !important;\n  width: 100% !important;\n  height: 48px !important;\n  line-height: 48px !important;\n  margin: 0 !important;\n  padding: 0 48px 0 16px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-jwapp .bh-paper-pile-dialog-headerTitle:empty {\n  display: none !important;\n}\nhtml.campus-jwapp .bh-paper-pile-body {\n  position: relative !important;\n  z-index: 1 !important;\n  flex: 1 1 auto !important;\n  width: 100% !important;\n  height: auto !important;\n  max-height: none !important;\n  margin: 0 !important;\n  padding: 8px 10px 90px !important;\n  box-sizing: border-box !important;\n  overflow-y: auto !important;\n  overflow-x: hidden !important;\n  border-radius: 0 !important;\n}\nhtml.campus-jwapp .bh-paper-pile-closeIcon {\n  position: absolute !important;\n  top: 10px !important;\n  right: 10px !important;\n  z-index: 2147483000 !important;\n  display: flex !important;\n  align-items: center !important;\n  justify-content: center !important;\n  width: 34px !important;\n  height: 34px !important;\n  border-radius: 50% !important;\n  background: rgba(255, 255, 255, .94) !important;\n  color: #333 !important;\n  box-shadow: 0 2px 10px rgba(0, 0, 0, .18) !important;\n  font-size: 18px !important;\n}\n\n/* 空闲教室：列表页 */\nhtml.campus-kxjas body #kxjas-index-card,\nhtml.campus-kxjas body #kxjas-index-card > div,\nhtml.campus-kxjas body .bh-emapCard-card-list,\nhtml.campus-kxjas body .bh-emapCard-card-list > div,\nhtml.campus-kxjas body #kxjas-index-card .bh-clearfix {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  float: none !important;\n  margin-left: 0 !important;\n  margin-right: 0 !important;\n  padding-left: 0 !important;\n  padding-right: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas body .sc-panel-user-1.bh-col-md-4 {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 10px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas body .sc-panel-user-1-container {\n  width: 100% !important;\n  height: auto !important;\n  min-height: 96px !important;\n  padding: 10px 12px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas body .sc-panel-user-1-operate {\n  width: 100% !important;\n  height: auto !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas body input,\nhtml.campus-kxjas body select,\nhtml.campus-kxjas body textarea {\n  max-width: 100% !important;\n  box-sizing: border-box !important;\n}\n\n/* 空闲教室：详情 */\nhtml.campus-kxjas .bh-paper-pile-dialog section {\n  display: flex !important;\n  flex-direction: column !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  padding: 0 !important;\n  margin: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog .bh-l-inline {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 !important;\n  padding: 0 0 10px 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog .bh-clearfix {\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  float: none !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #rightBarDiv {\n  order: -1 !important;\n  width: 100% !important;\n  float: none !important;\n  padding: 0 0 8px 0 !important;\n  margin: 0 !important;\n  height: auto !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #xxxqDiv {\n  width: 100% !important;\n  height: auto !important;\n  margin: 0 0 2px 0 !important;\n  padding: 0 !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #xxxqDivA {\n  font-size: 12px !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog ul.kxjas-school-buildings {\n  display: flex !important;\n  flex-direction: row !important;\n  flex-wrap: nowrap !important;\n  width: 100% !important;\n  height: auto !important;\n  max-height: none !important;\n  padding: 4px 0 !important;\n  margin: 0 !important;\n  overflow-x: auto !important;\n  overflow-y: hidden !important;\n  -webkit-overflow-scrolling: touch !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog ul.kxjas-school-buildings li {\n  flex: 0 0 auto !important;\n  float: none !important;\n  width: auto !important;\n  height: auto !important;\n  min-height: 0 !important;\n  line-height: 1.4 !important;\n  padding: 4px 0 !important;\n  margin: 0 18px 0 0 !important;\n  white-space: nowrap !important;\n  font-size: 14px !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #selectDate {\n  width: 100% !important;\n  margin: 4px 0 10px 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #selectDate .jqx-max-size {\n  width: 100% !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog input#inputselectDate {\n  width: calc(100% - 28px) !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog input#mcOrdm {\n  width: 100% !important;\n  max-width: 100% !important;\n  box-sizing: border-box !important;\n  margin-bottom: 8px !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog .zylxtooltip {\n  float: none !important;\n  display: flex !important;\n  flex-wrap: wrap !important;\n  width: 100% !important;\n  height: auto !important;\n  margin: 0 0 8px 0 !important;\n  padding: 0 !important;\n  gap: 4px 12px !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog .zylxtooltip > span {\n  float: none !important;\n  display: inline-flex !important;\n  align-items: center !important;\n  width: auto !important;\n  height: auto !important;\n  min-height: 0 !important;\n  padding: 2px 0 !important;\n  margin: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.4 !important;\n  white-space: nowrap !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-search {\n  width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  margin: 0 !important;\n  padding: 0 !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: 338px !important;\n  min-height: 338px !important;\n  margin: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table .jqx-grid-content,\nhtml.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table .jqx-grid-columns,\nhtml.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table .jqx-grid-header {\n  max-width: none !important;\n}\n\n/* 评教：首页卡片 */\nhtml.campus-wspj body .pj-total,\nhtml.campus-wspj body .pj-total-card {\n  float: none !important;\n  display: flex !important;\n  flex-wrap: wrap !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  gap: 10px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .pj-total-card {\n  margin: 0 !important;\n}\nhtml.campus-wspj body .pj-total-card::before,\nhtml.campus-wspj body .pj-total-card::after {\n  display: none !important;\n  content: none !important;\n}\nhtml.campus-wspj body .top-card-item {\n  float: none !important;\n  width: calc(50% - 5px) !important;\n  max-width: calc(50% - 5px) !important;\n  height: 150px !important;\n  min-height: 150px !important;\n  margin: 0 !important;\n  padding: 14px !important;\n  box-sizing: border-box !important;\n  border-radius: 10px !important;\n  overflow: hidden !important;\n}\nhtml.campus-wspj body .top-card-item .title {\n  margin: 0 0 5px 0 !important;\n  font-size: 15px !important;\n  line-height: 1.35 !important;\n}\nhtml.campus-wspj body .top-card-item .sub-title {\n  margin: 0 0 4px 0 !important;\n  font-size: 28px !important;\n  line-height: 1.1 !important;\n}\nhtml.campus-wspj body .top-card-item .content {\n  margin: 0 !important;\n  font-size: 11px !important;\n  line-height: 1.35 !important;\n  white-space: normal !important;\n  overflow: visible !important;\n  text-overflow: clip !important;\n}\nhtml.campus-wspj body .top-card-item .bh-clearfix {\n  height: auto !important;\n}\nhtml.campus-wspj body .pj-notice,\nhtml.campus-wspj body .xspj-notice,\nhtml.campus-wspj body .bh-alert {\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  box-sizing: border-box !important;\n  white-space: normal !important;\n}\n\n/* 评教：问卷/结果 */\nhtml.campus-wspj .bh-paper-pile-dialog section.lsjl,\nhtml.campus-wspj .bh-paper-pile-dialog .tab,\nhtml.campus-wspj .bh-paper-pile-dialog .tab-content-0,\nhtml.campus-wspj .bh-paper-pile-dialog .tab-content-1,\nhtml.campus-wspj .bh-paper-pile-dialog .tab-content-2,\nhtml.campus-wspj .bh-paper-pile-dialog .back-div,\nhtml.campus-wspj .bh-paper-pile-dialog #bhCollapsiblePanel,\nhtml.campus-wspj .bh-paper-pile-dialog .jsfkxx,\nhtml.campus-wspj .bh-paper-pile-dialog #tmtj-xswj,\nhtml.campus-wspj .bh-paper-pile-dialog .txwj,\nhtml.campus-wspj .bh-paper-pile-dialog #txwj-index-card {\n  width: 100% !important;\n  max-width: 100% !important;\n  min-width: 0 !important;\n  float: none !important;\n  height: auto !important;\n  box-sizing: border-box !important;\n  margin-left: 0 !important;\n  margin-right: 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .back-div {\n  overflow: hidden !important;\n  padding-top: 0 !important;\n  margin-bottom: 8px !important;\n  background-image: none !important;\n  background-color: #F7F8FB !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wj-div,\nhtml.campus-wspj .bh-paper-pile-dialog .xnxq-div {\n  color: #1F2937 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wj-div {\n  padding-right: 44px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .sc-panel-thingNoImg-1 {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 8px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .back-img {\n  display: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wj-div {\n  width: 100% !important;\n  height: auto !important;\n  padding: 10px 0 !important;\n  margin: 0 !important;\n  font-size: 16px !important;\n  line-height: 1.35 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xnxq-div {\n  width: 100% !important;\n  height: auto !important;\n  padding: 0 0 8px 0 !important;\n  margin: 0 !important;\n  white-space: normal !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xnxq-span,\nhtml.campus-wspj .bh-paper-pile-dialog .jztime-spantx {\n  display: block !important;\n  width: 100% !important;\n  white-space: normal !important;\n  line-height: 1.4 !important;\n  font-size: 12px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .leftTopRotate {\n  display: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .bh-collapsible-panel {\n  width: 100% !important;\n  height: auto !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .bh-collapsible-panel-content {\n  width: 100% !important;\n  height: auto !important;\n  padding-left: 0 !important;\n  padding-right: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .sc-panel-thingNoImg-1-container {\n  width: 100% !important;\n  max-width: 100% !important;\n  float: none !important;\n  margin: 0 0 12px 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .sc-panel-thingNoImg-1-header {\n  width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  float: none !important;\n  padding: 10px 10px 0 10px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-title {\n  display: block !important;\n  width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  margin: 0 !important;\n  font-size: 15px !important;\n  line-height: 1.45 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc::before,\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc::after {\n  display: none !important;\n  content: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc {\n  display: flex !important;\n  flex-direction: column !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  float: none !important;\n  clear: both !important;\n  margin: 0 !important;\n  padding: 9px 10px !important;\n  box-sizing: border-box !important;\n  border-top: 1px solid #EEF0F5 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .kc-js-array {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 0 6px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .kc-js-array .sc-panel-js {\n  width: 100% !important;\n  float: none !important;\n  margin: 0 0 1px 0 !important;\n  font-size: 14px !important;\n  font-weight: 600 !important;\n  line-height: 1.4 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .kc-js-array .sc-panel-kc {\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  float: none !important;\n  margin: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.4 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-radio-group-h {\n  display: flex !important;\n  flex-wrap: wrap !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  position: static !important;\n  float: none !important;\n  clear: both !important;\n  gap: 4px 10px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-radio-label {\n  display: inline-flex !important;\n  align-items: center !important;\n  gap: 4px !important;\n  width: auto !important;\n  max-width: 100% !important;\n  float: none !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.45 !important;\n  white-space: nowrap !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-radio-label input {\n  position: static !important;\n  display: inline-block !important;\n  width: 16px !important;\n  height: 16px !important;\n  margin: 0 !important;\n  opacity: 1 !important;\n  visibility: visible !important;\n  appearance: auto !important;\n  -webkit-appearance: radio !important;\n  flex: 0 0 auto !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-choice-helper {\n  display: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc + .wjzb-card-jskc {\n  border-top: 1px solid #EEF0F5 !important;\n}\n\n/* 评教：历史记录列表 */\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs {\n  width: 100% !important;\n  max-width: 100% !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-headerWrapper {\n  width: 100% !important;\n  max-width: 100% !important;\n  background: #fff !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-title-container {\n  display: flex !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  padding: 0 !important;\n  margin: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-title {\n  flex: 1 1 0 !important;\n  width: auto !important;\n  min-width: 0 !important;\n  max-width: 33.333% !important;\n  float: none !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  display: flex !important;\n  align-items: center !important;\n  justify-content: center !important;\n  color: #6B7280 !important;\n  font-weight: 400 !important;\n  background: transparent !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-titleWrapper {\n  display: flex !important;\n  align-items: center !important;\n  justify-content: center !important;\n  width: 100% !important;\n  height: 100% !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-titleContentWrapper {\n  float: none !important;\n  width: auto !important;\n  max-width: 100% !important;\n  margin: 0 !important;\n  padding: 0 6px !important;\n  font-size: 13px !important;\n  line-height: 46px !important;\n  text-align: center !important;\n  white-space: nowrap !important;\n  overflow: hidden !important;\n  text-overflow: ellipsis !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-title-selected-top {\n  color: #2F4BB3 !important;\n  font-weight: 600 !important;\n  background: transparent !important;\n  box-shadow: inset 0 -3px 0 #4054B2 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-arrow-background {\n  display: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .tab-content-1 {\n  margin-top: 8px !important;\n  padding: 10px !important;\n  background: #F6F8FB !important;\n  border-radius: 12px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .qmpjwj-list {\n  margin-top: 0 !important;\n  padding-top: 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 !important;\n  padding: 14px 14px 10px !important;\n  border: 1px solid #E8ECF3 !important;\n  border-radius: 12px !important;\n  background: #fff !important;\n  box-shadow: 0 2px 8px rgba(15, 23, 42, .04) !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card + .pj-card {\n  margin-top: 12px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title {\n  display: flex !important;\n  align-items: flex-start !important;\n  gap: 8px !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  height: auto !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title-name {\n  flex: 1 1 auto !important;\n  min-width: 0 !important;\n  margin: 0 !important;\n  font-size: 15px !important;\n  font-weight: 600 !important;\n  line-height: 1.45 !important;\n  color: #1F2937 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title .tab.bh-tag {\n  flex: 0 0 auto !important;\n  display: inline-flex !important;\n  align-items: center !important;\n  justify-content: center !important;\n  width: auto !important;\n  height: auto !important;\n  margin: 2px 0 0 0 !important;\n  padding: 3px 9px !important;\n  border-radius: 999px !important;\n  background: #EEF2FF !important;\n  color: #4F46E5 !important;\n  font-size: 11px !important;\n  line-height: 1.3 !important;\n  font-weight: 500 !important;\n  float: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title .tab.bh-tag.ycj {\n  background: #E8F7EE !important;\n  color: #16A34A !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .bpjs-item {\n  display: flex !important;\n  flex-wrap: wrap !important;\n  align-items: center !important;\n  gap: 4px 8px !important;\n  margin: 10px 0 0 0 !important;\n  line-height: 1.45 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .bpjs-item .bpjs {\n  font-size: 14px !important;\n  font-weight: 500 !important;\n  color: #374151 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .bpjs-item .bpjs-length {\n  font-size: 12px !important;\n  color: #6B7280 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .card-item {\n  display: flex !important;\n  align-items: center !important;\n  gap: 6px !important;\n  margin: 8px 0 0 0 !important;\n  line-height: 1.4 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .card-item .label {\n  font-size: 12px !important;\n  color: #9CA3AF !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .card-item .value {\n  font-size: 12px !important;\n  color: #4B5563 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .card-bottom {\n  display: flex !important;\n  justify-content: flex-end !important;\n  align-items: center !important;\n  width: 100% !important;\n  margin: 12px 0 0 0 !important;\n  padding: 10px 0 0 0 !important;\n  border-top: 1px solid #EEF1F6 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .card-bottom .card-btn {\n  display: inline-flex !important;\n  align-items: center !important;\n  gap: 6px !important;\n  width: auto !important;\n  height: auto !important;\n  margin: 0 !important;\n  padding: 8px 12px !important;\n  border-radius: 10px !important;\n  background: #EEF4FF !important;\n  color: #0B57D0 !important;\n  font-size: 13px !important;\n  font-weight: 500 !important;\n  line-height: 1.2 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .lsjl .card-bottom .card-btn .iconfont {\n  font-size: 15px !important;\n}\n\n/* 评教问卷：如果以后以整页方式打开，也不依赖弹层祖先 */\nhtml.campus-wspj body .wjzb-card {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 12px 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .wjzb-card .sc-panel-thingNoImg-1-header {\n  float: none !important;\n  width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  padding: 10px 10px 0 10px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .wjzb-card .wjzb-card-title {\n  display: block !important;\n  width: 100% !important;\n  height: auto !important;\n  margin: 0 !important;\n  font-size: 15px !important;\n  line-height: 1.45 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc {\n  display: flex !important;\n  flex-direction: column !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  float: none !important;\n  clear: both !important;\n  margin: 0 !important;\n  padding: 9px 10px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc::before,\nhtml.campus-wspj body .wjzb-card-jskc::after {\n  display: none !important;\n  content: none !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .kc-js-array {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 0 6px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .kc-js-array .sc-panel-js {\n  float: none !important;\n  width: 100% !important;\n  margin: 0 0 1px 0 !important;\n  font-size: 14px !important;\n  font-weight: 600 !important;\n  line-height: 1.4 !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .kc-js-array .sc-panel-kc {\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  float: none !important;\n  margin: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.4 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .bh-radio-group-h {\n  display: flex !important;\n  flex-wrap: wrap !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  position: static !important;\n  float: none !important;\n  clear: both !important;\n  gap: 4px 10px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .bh-radio-label {\n  display: inline-flex !important;\n  align-items: center !important;\n  gap: 4px !important;\n  width: auto !important;\n  max-width: 100% !important;\n  float: none !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.45 !important;\n  white-space: nowrap !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .bh-radio-label input {\n  position: static !important;\n  display: inline-block !important;\n  width: 16px !important;\n  height: 16px !important;\n  margin: 0 !important;\n  opacity: 1 !important;\n  visibility: visible !important;\n  appearance: auto !important;\n  -webkit-appearance: radio !important;\n  flex: 0 0 auto !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc .bh-choice-helper {\n  display: none !important;\n}\nhtml.campus-wspj body .wjzb-card-jskc + .wjzb-card-jskc {\n  border-top: 1px solid #EEF0F5 !important;\n}\n\n/* 评教：报告查询 */\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail {\n  width: 100% !important;\n  max-width: 100% !important;\n  padding: 8px 0 20px 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail > .bh-clearfix {\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .total-left,\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .total-right {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 12px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .left-top,\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .left-bottom,\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .right-item {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 0 12px 0 !important;\n  padding: 14px !important;\n  border: 1px solid #EDF0F5 !important;\n  border-radius: 12px !important;\n  background: #F7F8FB !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .left-top > .bh-clearfix {\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .top-left.item,\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .top-right.item,\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .item.kcpjycj {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: auto !important;\n  margin: 0 0 16px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .echart {\n  width: 100% !important;\n  max-width: 100% !important;\n  height: 280px !important;\n  min-height: 240px !important;\n  margin: 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail #kcpjycjechart {\n  height: 210px !important;\n  min-height: 200px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .title {\n  display: block !important;\n  width: 100% !important;\n  height: auto !important;\n  min-height: 0 !important;\n  margin: 0 0 8px 0 !important;\n  padding: 0 !important;\n  font-size: 15px !important;\n  line-height: 1.45 !important;\n  font-weight: 600 !important;\n  color: #1F2937 !important;\n  white-space: normal !important;\n  word-break: break-word !important;\n  writing-mode: horizontal-tb !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .py-content {\n  width: 100% !important;\n  height: auto !important;\n  padding: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.5 !important;\n  color: #6B7280 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item {\n  display: flex !important;\n  align-items: center !important;\n  width: 100% !important;\n  margin: 0 !important;\n  padding: 8px 0 !important;\n  border-top: 1px solid #EEF1F6 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item:first-child {\n  border-top: 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item > .left {\n  float: none !important;\n  flex: 0 0 34px !important;\n  width: 34px !important;\n  height: 34px !important;\n  margin: 0 10px 0 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item > .left img {\n  display: block !important;\n  width: 34px !important;\n  height: 34px !important;\n  border-radius: 50% !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item > .right {\n  float: none !important;\n  flex: 1 1 auto !important;\n  width: auto !important;\n  max-width: 100% !important;\n  padding: 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item .bpr {\n  font-size: 14px !important;\n  line-height: 1.4 !important;\n  font-weight: 600 !important;\n  color: #1F2937 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item .kcm {\n  font-size: 12px !important;\n  line-height: 1.4 !important;\n  color: #6B7280 !important;\n}\n\n/* 评教：反馈意见/放弃评教查询表单 */\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-container {\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 8px 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-filters {\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  padding: 8px 0 !important;\n  margin: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-filter-group {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 0 10px 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-label {\n  float: none !important;\n  display: block !important;\n  width: auto !important;\n  padding: 0 0 4px 0 !important;\n  margin: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.4 !important;\n  color: #4B5563 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-input-warp {\n  float: none !important;\n  display: block !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  margin: 0 !important;\n  padding: 0 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-input-warp .jqx-widget,\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-input-warp input,\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-filter-group .bh-form-control {\n  float: none !important;\n  width: 100% !important;\n  max-width: 100% !important;\n  height: 36px !important;\n  min-height: 36px !important;\n  line-height: 36px !important;\n  font-size: 13px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-bottom {\n  display: flex !important;\n  flex-wrap: wrap !important;\n  align-items: center !important;\n  justify-content: space-between !important;\n  width: 100% !important;\n  height: auto !important;\n  margin: 12px 0 0 0 !important;\n  padding: 10px 0 0 0 !important;\n  border-top: 1px solid #EEF1F6 !important;\n  box-sizing: border-box !important;\n  text-align: left !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-bottom > .bh-btn {\n  flex: 0 0 auto !important;\n  height: 36px !important;\n  line-height: 24px !important;\n  margin: 0 !important;\n  padding: 6px 18px !important;\n  border-radius: 8px !important;\n  background: #0B57D0 !important;\n  color: #fff !important;\n  font-size: 13px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-btn-wrap {\n  position: static !important;\n  float: none !important;\n  flex: 1 1 auto !important;\n  display: inline-block !important;\n  width: auto !important;\n  height: auto !important;\n  margin: 0 0 0 8px !important;\n  padding: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.4 !important;\n  text-align: right !important;\n  white-space: nowrap !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-btn-wrap a {\n  width: auto !important;\n  margin: 0 4px !important;\n  padding: 0 !important;\n  font-size: 12px !important;\n  color: #0B57D0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .jqx-grid {\n  height: 220px !important;\n  min-height: 180px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .emap-FQ-label {\n  text-align: left !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-empty-query-grid {\n  display: none !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-empty-result {\n  display: block !important;\n  width: 100% !important;\n  margin: 10px 0 0 0 !important;\n  padding: 30px 16px !important;\n  text-align: center !important;\n  color: #9CA3AF !important;\n  font-size: 13px !important;\n  line-height: 1.5 !important;\n  background: #F7F8FB !important;\n  border: 1px solid #EDF0F5 !important;\n  border-radius: 12px !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-radar-list {\n  width: 100% !important;\n  margin: 6px 0 0 0 !important;\n  padding: 0 !important;\n  border-top: 1px solid #E8ECF3 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-radar-row {\n  display: flex !important;\n  align-items: flex-start !important;\n  gap: 6px !important;\n  padding: 7px 0 !important;\n  border-bottom: 1px solid #EEF1F6 !important;\n  box-sizing: border-box !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-radar-row:last-child {\n  border-bottom: 0 !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-radar-index {\n  flex: 0 0 18px !important;\n  width: 18px !important;\n  height: 18px !important;\n  line-height: 18px !important;\n  margin-top: 2px !important;\n  text-align: center !important;\n  border-radius: 50% !important;\n  background: #EAF2FF !important;\n  color: #0B57D0 !important;\n  font-size: 10px !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-radar-name {\n  flex: 1 1 auto !important;\n  min-width: 0 !important;\n  font-size: 12px !important;\n  line-height: 1.45 !important;\n  color: #374151 !important;\n  word-break: break-word !important;\n}\nhtml.campus-wspj .bh-paper-pile-dialog .campus-radar-value {\n  flex: 0 0 auto !important;\n  margin-left: 4px !important;\n  font-size: 11px !important;\n  line-height: 1.45 !important;\n  color: #6B7280 !important;\n  white-space: nowrap !important;\n}\n";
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