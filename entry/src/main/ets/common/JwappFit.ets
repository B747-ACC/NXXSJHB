/**
 * jwapp（金智教务）服务页的移动化适配。
 * 目前处理两个页面：空闲教室（kxjas）和评教评学（wspjyyapp）。
 * 这些页面仍是 1132px 的电脑版布局，直接放到手机 WebView 里会整体偏左、右侧被裁掉。
 */
export const JWAPP_FIT_CSS: string = `
html.campus-jwapp,
html.campus-jwapp body {
  overflow-x: hidden !important;
  max-width: 100% !important;
}
html.campus-jwapp body main,
html.campus-jwapp body article,
html.campus-jwapp body article > section,
html.campus-jwapp body .bh-headerBar,
html.campus-jwapp body .bh-headerBar-content,
html.campus-jwapp body header.bh-header,
html.campus-jwapp body .bh-header-bg,
html.campus-jwapp body .bh-footer {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  margin-left: 0 !important;
  margin-right: 0 !important;
  left: 0 !important;
  right: 0 !important;
  box-sizing: border-box !important;
}
html.campus-jwapp body main {
  margin: 0 !important;
  padding: 44px 12px 84px !important;
  width: 100% !important;
}
html.campus-jwapp body article {
  padding: 0 !important;
  margin: 0 !important;
}
html.campus-jwapp body article > section {
  padding: 0 !important;
  margin: 0 !important;
}
html.campus-jwapp body .bh-header-bg {
  height: 170px !important;
}
html.campus-jwapp body .bh-footer {
  padding: 6px 12px !important;
  height: auto !important;
  margin-top: 4px !important;
  background: transparent !important;
  color: #9CA3AF !important;
  box-shadow: none !important;
}
html.campus-jwapp body .bh-footer .bh-footer-content {
  color: #9CA3AF !important;
  font-size: 11px !important;
  background: transparent !important;
}
html.campus-jwapp body .bh-footer-content {
  width: 100% !important;
  text-align: center !important;
}
html.campus-jwapp body .bh-headerBar-logo {
  display: none !important;
}
html.campus-jwapp body .bh-headerBar {
  height: 44px !important;
}
html.campus-jwapp body .bh-headerBar-content {
  padding: 0 12px !important;
}
html.campus-jwapp body .bh-headerBar-title {
  float: left !important;
  width: auto !important;
  max-width: calc(100% - 170px) !important;
  height: 36px !important;
  line-height: 36px !important;
  margin: 0 !important;
  padding: 0 !important;
  font-size: 16px !important;
  font-weight: 600 !important;
  white-space: nowrap !important;
  overflow: hidden !important;
  text-overflow: ellipsis !important;
}
html.campus-jwapp body .bh-headerBar-menu {
  float: right !important;
  height: 36px !important;
  margin: 0 !important;
}
html.campus-jwapp body .bh-headerBar-roleSwitch {
  max-width: 140px !important;
  height: 28px !important;
  line-height: 28px !important;
  padding: 0 8px !important;
  font-size: 12px !important;
  white-space: nowrap !important;
  overflow: hidden !important;
  text-overflow: ellipsis !important;
}
html.campus-jwapp body .bh-headerBar-imgBlock {
  display: none !important;
}

/* 通用全屏弹层：空闲教室详情和评教结果都使用 same bh-paper-pile-dialog
   z-index 必须低于页面自己的 jqx 弹窗（更改学年学期等 jqxWindow 会动态分配 9000 左右）。
   之前设为 100000 会把“更改”打开的 jqxWindow 整个压在下面，表现为点了没反应。 */
html.campus-jwapp .bh-paper-pile-dialog {
  position: fixed !important;
  top: 0 !important;
  left: 0 !important;
  right: 0 !important;
  bottom: 0 !important;
  width: auto !important;
  height: auto !important;
  max-width: none !important;
  max-height: none !important;
  margin: 0 !important;
  border-radius: 0 !important;
  z-index: 8000 !important;
}

/* 更改学年学期等 jqxWindow：原页面按桌面宽度居中，手机竖屏会超出屏幕。
   在 campus-wspj 范围内把它压到屏幕内并保持水平居中，内部表头和内容跟随宽度。 */
html.campus-wspj .jqx-window {
  left: 0 !important;
  right: 0 !important;
  width: auto !important;
  max-width: 92% !important;
  margin-left: auto !important;
  margin-right: auto !important;
}
html.campus-wspj .jqx-window > .jqx-window-header,
html.campus-wspj .jqx-window > .jqx-window-content {
  width: auto !important;
  box-sizing: border-box !important;
}
/* jqxWindow 里“学年学期”下拉列表本身是 300px 宽的桌面尺寸，限制一下避免超出屏幕 */
html.campus-wspj .jqx-window [id^="listBoxjqxWidget"] {
  max-width: 92vw !important;
}
html.campus-jwapp .bh-paper-pile-dialog-container {
  display: flex !important;
  flex-direction: column !important;
  width: 100% !important;
  height: 100% !important;
  max-width: none !important;
  max-height: none !important;
  margin: 0 !important;
  border-radius: 0 !important;
}
html.campus-jwapp .bh-paper-pile-dialog-headerTitle {
  position: relative !important;
  z-index: 2 !important;
  background: #fff !important;
  flex: 0 0 auto !important;
  width: 100% !important;
  height: 48px !important;
  line-height: 48px !important;
  margin: 0 !important;
  padding: 0 48px 0 16px !important;
  box-sizing: border-box !important;
}
html.campus-jwapp .bh-paper-pile-dialog-headerTitle:empty {
  display: none !important;
}
html.campus-jwapp .bh-paper-pile-body {
  position: relative !important;
  z-index: 1 !important;
  flex: 1 1 auto !important;
  width: 100% !important;
  height: auto !important;
  max-height: none !important;
  margin: 0 !important;
  padding: 8px 10px 90px !important;
  box-sizing: border-box !important;
  overflow-y: auto !important;
  overflow-x: hidden !important;
  border-radius: 0 !important;
}
html.campus-jwapp .bh-paper-pile-closeIcon {
  position: absolute !important;
  top: 10px !important;
  right: 10px !important;
  z-index: 2147483000 !important;
  display: flex !important;
  align-items: center !important;
  justify-content: center !important;
  width: 34px !important;
  height: 34px !important;
  border-radius: 50% !important;
  background: rgba(255, 255, 255, .94) !important;
  color: #333 !important;
  box-shadow: 0 2px 10px rgba(0, 0, 0, .18) !important;
  font-size: 18px !important;
}

/* 空闲教室：列表页 */
html.campus-kxjas body #kxjas-index-card,
html.campus-kxjas body #kxjas-index-card > div,
html.campus-kxjas body .bh-emapCard-card-list,
html.campus-kxjas body .bh-emapCard-card-list > div,
html.campus-kxjas body #kxjas-index-card .bh-clearfix {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  float: none !important;
  margin-left: 0 !important;
  margin-right: 0 !important;
  padding-left: 0 !important;
  padding-right: 0 !important;
  box-sizing: border-box !important;
}
html.campus-kxjas body .sc-panel-user-1.bh-col-md-4 {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 10px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-kxjas body .sc-panel-user-1-container {
  width: 100% !important;
  height: auto !important;
  min-height: 96px !important;
  padding: 10px 12px !important;
  box-sizing: border-box !important;
}
html.campus-kxjas body .sc-panel-user-1-operate {
  width: 100% !important;
  height: auto !important;
  box-sizing: border-box !important;
}
html.campus-kxjas body input,
html.campus-kxjas body select,
html.campus-kxjas body textarea {
  max-width: 100% !important;
  box-sizing: border-box !important;
}

/* 空闲教室：详情 */
html.campus-kxjas .bh-paper-pile-dialog section {
  display: flex !important;
  flex-direction: column !important;
  width: 100% !important;
  max-width: 100% !important;
  padding: 0 !important;
  margin: 0 !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog .bh-l-inline {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 !important;
  padding: 0 0 10px 0 !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog .bh-clearfix {
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  float: none !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog #rightBarDiv {
  order: -1 !important;
  width: 100% !important;
  float: none !important;
  padding: 0 0 8px 0 !important;
  margin: 0 !important;
  height: auto !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog #xxxqDiv {
  width: 100% !important;
  height: auto !important;
  margin: 0 0 2px 0 !important;
  padding: 0 !important;
}
html.campus-kxjas .bh-paper-pile-dialog #xxxqDivA {
  font-size: 12px !important;
}
html.campus-kxjas .bh-paper-pile-dialog ul.kxjas-school-buildings {
  display: flex !important;
  flex-direction: row !important;
  flex-wrap: nowrap !important;
  width: 100% !important;
  height: auto !important;
  max-height: none !important;
  padding: 4px 0 !important;
  margin: 0 !important;
  overflow-x: auto !important;
  overflow-y: hidden !important;
  -webkit-overflow-scrolling: touch !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog ul.kxjas-school-buildings li {
  flex: 0 0 auto !important;
  float: none !important;
  width: auto !important;
  height: auto !important;
  min-height: 0 !important;
  line-height: 1.4 !important;
  padding: 4px 0 !important;
  margin: 0 18px 0 0 !important;
  white-space: nowrap !important;
  font-size: 14px !important;
}
html.campus-kxjas .bh-paper-pile-dialog #selectDate {
  width: 100% !important;
  margin: 4px 0 10px 0 !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog #selectDate .jqx-max-size {
  width: 100% !important;
}
html.campus-kxjas .bh-paper-pile-dialog input#inputselectDate {
  width: calc(100% - 28px) !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog input#mcOrdm {
  width: 100% !important;
  max-width: 100% !important;
  box-sizing: border-box !important;
  margin-bottom: 8px !important;
}
html.campus-kxjas .bh-paper-pile-dialog .zylxtooltip {
  float: none !important;
  display: flex !important;
  flex-wrap: wrap !important;
  width: 100% !important;
  height: auto !important;
  margin: 0 0 8px 0 !important;
  padding: 0 !important;
  gap: 4px 12px !important;
}
html.campus-kxjas .bh-paper-pile-dialog .zylxtooltip > span {
  float: none !important;
  display: inline-flex !important;
  align-items: center !important;
  width: auto !important;
  height: auto !important;
  min-height: 0 !important;
  padding: 2px 0 !important;
  margin: 0 !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  white-space: nowrap !important;
}
html.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-search {
  width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  margin: 0 !important;
  padding: 0 !important;
}
html.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  height: 338px !important;
  min-height: 338px !important;
  margin: 0 !important;
  box-sizing: border-box !important;
}
html.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table .jqx-grid-content,
html.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table .jqx-grid-columns,
html.campus-kxjas .bh-paper-pile-dialog #kxjascx-index-table .jqx-grid-header {
  max-width: none !important;
}

/* 评教：首页卡片 */
html.campus-wspj body .pj-total,
html.campus-wspj body .pj-total-card {
  float: none !important;
  display: flex !important;
  flex-wrap: wrap !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 !important;
  padding: 0 !important;
  gap: 10px !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .pj-total-card {
  margin: 0 !important;
}
html.campus-wspj body .pj-total-card::before,
html.campus-wspj body .pj-total-card::after {
  display: none !important;
  content: none !important;
}
html.campus-wspj body .top-card-item {
  float: none !important;
  width: calc(50% - 5px) !important;
  max-width: calc(50% - 5px) !important;
  height: 150px !important;
  min-height: 150px !important;
  margin: 0 !important;
  padding: 14px !important;
  box-sizing: border-box !important;
  border-radius: 10px !important;
  overflow: hidden !important;
}
html.campus-wspj body .top-card-item .title {
  margin: 0 0 5px 0 !important;
  font-size: 15px !important;
  line-height: 1.35 !important;
}
html.campus-wspj body .top-card-item .sub-title {
  margin: 0 0 4px 0 !important;
  font-size: 28px !important;
  line-height: 1.1 !important;
}
html.campus-wspj body .top-card-item .content {
  margin: 0 !important;
  font-size: 11px !important;
  line-height: 1.35 !important;
  white-space: normal !important;
  overflow: visible !important;
  text-overflow: clip !important;
}
html.campus-wspj body .top-card-item .bh-clearfix {
  height: auto !important;
}
html.campus-wspj body .pj-notice,
html.campus-wspj body .xspj-notice,
html.campus-wspj body .bh-alert {
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  box-sizing: border-box !important;
  white-space: normal !important;
}

/* 评教：问卷/结果 */
html.campus-wspj .bh-paper-pile-dialog section.lsjl,
html.campus-wspj .bh-paper-pile-dialog .tab,
html.campus-wspj .bh-paper-pile-dialog .tab-content-0,
html.campus-wspj .bh-paper-pile-dialog .tab-content-1,
html.campus-wspj .bh-paper-pile-dialog .tab-content-2,
html.campus-wspj .bh-paper-pile-dialog .back-div,
html.campus-wspj .bh-paper-pile-dialog #bhCollapsiblePanel,
html.campus-wspj .bh-paper-pile-dialog .jsfkxx,
html.campus-wspj .bh-paper-pile-dialog #tmtj-xswj,
html.campus-wspj .bh-paper-pile-dialog .txwj,
html.campus-wspj .bh-paper-pile-dialog #txwj-index-card {
  width: 100% !important;
  max-width: 100% !important;
  min-width: 0 !important;
  float: none !important;
  height: auto !important;
  box-sizing: border-box !important;
  margin-left: 0 !important;
  margin-right: 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .back-div {
  overflow: hidden !important;
  padding-top: 0 !important;
  margin-bottom: 8px !important;
  background-image: none !important;
  background-color: #F7F8FB !important;
}
html.campus-wspj .bh-paper-pile-dialog .wj-div,
html.campus-wspj .bh-paper-pile-dialog .xnxq-div {
  color: #1F2937 !important;
}
html.campus-wspj .bh-paper-pile-dialog .wj-div {
  padding-right: 44px !important;
}
html.campus-wspj .bh-paper-pile-dialog .sc-panel-thingNoImg-1 {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 8px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .back-img {
  display: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .wj-div {
  width: 100% !important;
  height: auto !important;
  padding: 10px 0 !important;
  margin: 0 !important;
  font-size: 16px !important;
  line-height: 1.35 !important;
  white-space: normal !important;
  word-break: break-word !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xnxq-div {
  width: 100% !important;
  height: auto !important;
  padding: 0 0 8px 0 !important;
  margin: 0 !important;
  white-space: normal !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xnxq-span,
html.campus-wspj .bh-paper-pile-dialog .jztime-spantx {
  display: block !important;
  width: 100% !important;
  white-space: normal !important;
  line-height: 1.4 !important;
  font-size: 12px !important;
}
html.campus-wspj .bh-paper-pile-dialog .leftTopRotate {
  display: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .bh-collapsible-panel {
  width: 100% !important;
  height: auto !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .bh-collapsible-panel-content {
  width: 100% !important;
  height: auto !important;
  padding-left: 0 !important;
  padding-right: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .sc-panel-thingNoImg-1-container {
  width: 100% !important;
  max-width: 100% !important;
  float: none !important;
  margin: 0 0 12px 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .sc-panel-thingNoImg-1-header {
  width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  float: none !important;
  padding: 10px 10px 0 10px !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-title {
  display: block !important;
  width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  margin: 0 !important;
  font-size: 15px !important;
  line-height: 1.45 !important;
  white-space: normal !important;
  word-break: break-word !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc::before,
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc::after {
  display: none !important;
  content: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc {
  display: flex !important;
  flex-direction: column !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  float: none !important;
  clear: both !important;
  margin: 0 !important;
  padding: 9px 10px !important;
  box-sizing: border-box !important;
  border-top: 1px solid #EEF0F5 !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .kc-js-array {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 0 6px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .kc-js-array .sc-panel-js {
  width: 100% !important;
  float: none !important;
  margin: 0 0 1px 0 !important;
  font-size: 14px !important;
  font-weight: 600 !important;
  line-height: 1.4 !important;
}
html.campus-wspj .bh-paper-pile-dialog .kc-js-array .sc-panel-kc {
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  float: none !important;
  margin: 0 !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  white-space: normal !important;
  word-break: break-word !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-radio-group-h {
  display: flex !important;
  flex-wrap: wrap !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 !important;
  padding: 0 !important;
  position: static !important;
  float: none !important;
  clear: both !important;
  gap: 4px 10px !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-radio-label {
  display: inline-flex !important;
  align-items: center !important;
  gap: 4px !important;
  width: auto !important;
  max-width: 100% !important;
  float: none !important;
  margin: 0 !important;
  padding: 0 !important;
  font-size: 12px !important;
  line-height: 1.45 !important;
  white-space: nowrap !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-radio-label input {
  position: static !important;
  display: inline-block !important;
  width: 16px !important;
  height: 16px !important;
  margin: 0 !important;
  opacity: 1 !important;
  visibility: visible !important;
  appearance: auto !important;
  -webkit-appearance: radio !important;
  flex: 0 0 auto !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc .bh-choice-helper {
  display: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .wjzb-card-jskc + .wjzb-card-jskc {
  border-top: 1px solid #EEF0F5 !important;
}

/* 评教：历史记录列表 */
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs {
  width: 100% !important;
  max-width: 100% !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-headerWrapper {
  width: 100% !important;
  max-width: 100% !important;
  background: #fff !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-title-container {
  display: flex !important;
  width: 100% !important;
  max-width: 100% !important;
  padding: 0 !important;
  margin: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-title {
  flex: 1 1 0 !important;
  width: auto !important;
  min-width: 0 !important;
  max-width: 33.333% !important;
  float: none !important;
  margin: 0 !important;
  padding: 0 !important;
  display: flex !important;
  align-items: center !important;
  justify-content: center !important;
  color: #6B7280 !important;
  font-weight: 400 !important;
  background: transparent !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-titleWrapper {
  display: flex !important;
  align-items: center !important;
  justify-content: center !important;
  width: 100% !important;
  height: 100% !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-titleContentWrapper {
  float: none !important;
  width: auto !important;
  max-width: 100% !important;
  margin: 0 !important;
  padding: 0 6px !important;
  font-size: 13px !important;
  line-height: 46px !important;
  text-align: center !important;
  white-space: nowrap !important;
  overflow: hidden !important;
  text-overflow: ellipsis !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-title-selected-top {
  color: #2F4BB3 !important;
  font-weight: 600 !important;
  background: transparent !important;
  box-shadow: inset 0 -3px 0 #4054B2 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .jqx-tabs-arrow-background {
  display: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .tab-content-1 {
  margin-top: 8px !important;
  padding: 10px !important;
  background: #F6F8FB !important;
  border-radius: 12px !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .qmpjwj-list {
  margin-top: 0 !important;
  padding-top: 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 !important;
  padding: 14px 14px 10px !important;
  border: 1px solid #E8ECF3 !important;
  border-radius: 12px !important;
  background: #fff !important;
  box-shadow: 0 2px 8px rgba(15, 23, 42, .04) !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card + .pj-card {
  margin-top: 12px !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title {
  display: flex !important;
  align-items: flex-start !important;
  gap: 8px !important;
  margin: 0 !important;
  padding: 0 !important;
  height: auto !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title-name {
  flex: 1 1 auto !important;
  min-width: 0 !important;
  margin: 0 !important;
  font-size: 15px !important;
  font-weight: 600 !important;
  line-height: 1.45 !important;
  color: #1F2937 !important;
  white-space: normal !important;
  word-break: break-word !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title .tab.bh-tag {
  flex: 0 0 auto !important;
  display: inline-flex !important;
  align-items: center !important;
  justify-content: center !important;
  width: auto !important;
  height: auto !important;
  margin: 2px 0 0 0 !important;
  padding: 3px 9px !important;
  border-radius: 999px !important;
  background: #EEF2FF !important;
  color: #4F46E5 !important;
  font-size: 11px !important;
  line-height: 1.3 !important;
  font-weight: 500 !important;
  float: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .pj-card .title .tab.bh-tag.ycj {
  background: #E8F7EE !important;
  color: #16A34A !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .bpjs-item {
  display: flex !important;
  flex-wrap: wrap !important;
  align-items: center !important;
  gap: 4px 8px !important;
  margin: 10px 0 0 0 !important;
  line-height: 1.45 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .bpjs-item .bpjs {
  font-size: 14px !important;
  font-weight: 500 !important;
  color: #374151 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .bpjs-item .bpjs-length {
  font-size: 12px !important;
  color: #6B7280 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .card-item {
  display: flex !important;
  align-items: center !important;
  gap: 6px !important;
  margin: 8px 0 0 0 !important;
  line-height: 1.4 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .card-item .label {
  font-size: 12px !important;
  color: #9CA3AF !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .card-item .value {
  font-size: 12px !important;
  color: #4B5563 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .card-bottom {
  display: flex !important;
  justify-content: flex-end !important;
  align-items: center !important;
  width: 100% !important;
  margin: 12px 0 0 0 !important;
  padding: 10px 0 0 0 !important;
  border-top: 1px solid #EEF1F6 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .card-bottom .card-btn {
  display: inline-flex !important;
  align-items: center !important;
  gap: 6px !important;
  width: auto !important;
  height: auto !important;
  margin: 0 !important;
  padding: 8px 12px !important;
  border-radius: 10px !important;
  background: #EEF4FF !important;
  color: #0B57D0 !important;
  font-size: 13px !important;
  font-weight: 500 !important;
  line-height: 1.2 !important;
}
html.campus-wspj .bh-paper-pile-dialog .lsjl .card-bottom .card-btn .iconfont {
  font-size: 15px !important;
}

/* 评教问卷：如果以后以整页方式打开，也不依赖弹层祖先 */
html.campus-wspj body .wjzb-card {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 12px 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .wjzb-card .sc-panel-thingNoImg-1-header {
  float: none !important;
  width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  padding: 10px 10px 0 10px !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .wjzb-card .wjzb-card-title {
  display: block !important;
  width: 100% !important;
  height: auto !important;
  margin: 0 !important;
  font-size: 15px !important;
  line-height: 1.45 !important;
  white-space: normal !important;
  word-break: break-word !important;
}
html.campus-wspj body .wjzb-card-jskc {
  display: flex !important;
  flex-direction: column !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  float: none !important;
  clear: both !important;
  margin: 0 !important;
  padding: 9px 10px !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .wjzb-card-jskc::before,
html.campus-wspj body .wjzb-card-jskc::after {
  display: none !important;
  content: none !important;
}
html.campus-wspj body .wjzb-card-jskc .kc-js-array {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 0 6px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .wjzb-card-jskc .kc-js-array .sc-panel-js {
  float: none !important;
  width: 100% !important;
  margin: 0 0 1px 0 !important;
  font-size: 14px !important;
  font-weight: 600 !important;
  line-height: 1.4 !important;
}
html.campus-wspj body .wjzb-card-jskc .kc-js-array .sc-panel-kc {
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  float: none !important;
  margin: 0 !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  white-space: normal !important;
  word-break: break-word !important;
}
html.campus-wspj body .wjzb-card-jskc .bh-radio-group-h {
  display: flex !important;
  flex-wrap: wrap !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 !important;
  padding: 0 !important;
  position: static !important;
  float: none !important;
  clear: both !important;
  gap: 4px 10px !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .wjzb-card-jskc .bh-radio-label {
  display: inline-flex !important;
  align-items: center !important;
  gap: 4px !important;
  width: auto !important;
  max-width: 100% !important;
  float: none !important;
  margin: 0 !important;
  padding: 0 !important;
  font-size: 12px !important;
  line-height: 1.45 !important;
  white-space: nowrap !important;
  box-sizing: border-box !important;
}
html.campus-wspj body .wjzb-card-jskc .bh-radio-label input {
  position: static !important;
  display: inline-block !important;
  width: 16px !important;
  height: 16px !important;
  margin: 0 !important;
  opacity: 1 !important;
  visibility: visible !important;
  appearance: auto !important;
  -webkit-appearance: radio !important;
  flex: 0 0 auto !important;
}
html.campus-wspj body .wjzb-card-jskc .bh-choice-helper {
  display: none !important;
}
html.campus-wspj body .wjzb-card-jskc + .wjzb-card-jskc {
  border-top: 1px solid #EEF0F5 !important;
}

/* 评教：报告查询 */
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail {
  width: 100% !important;
  max-width: 100% !important;
  padding: 8px 0 20px 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail > .bh-clearfix {
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .total-left,
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .total-right {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 12px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .left-top,
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .left-bottom,
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .right-item {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 0 12px 0 !important;
  padding: 14px !important;
  border: 1px solid #EDF0F5 !important;
  border-radius: 12px !important;
  background: #F7F8FB !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .left-top > .bh-clearfix {
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .top-left.item,
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .top-right.item,
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .item.kcpjycj {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  height: auto !important;
  margin: 0 0 16px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .echart {
  width: 100% !important;
  max-width: 100% !important;
  height: 280px !important;
  min-height: 240px !important;
  margin: 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail #kcpjycjechart {
  height: 210px !important;
  min-height: 200px !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .title {
  display: block !important;
  width: 100% !important;
  height: auto !important;
  min-height: 0 !important;
  margin: 0 0 8px 0 !important;
  padding: 0 !important;
  font-size: 15px !important;
  line-height: 1.45 !important;
  font-weight: 600 !important;
  color: #1F2937 !important;
  white-space: normal !important;
  word-break: break-word !important;
  writing-mode: horizontal-tb !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .py-content {
  width: 100% !important;
  height: auto !important;
  padding: 0 !important;
  font-size: 12px !important;
  line-height: 1.5 !important;
  color: #6B7280 !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item {
  display: flex !important;
  align-items: center !important;
  width: 100% !important;
  margin: 0 !important;
  padding: 8px 0 !important;
  border-top: 1px solid #EEF1F6 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item:first-child {
  border-top: 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item > .left {
  float: none !important;
  flex: 0 0 34px !important;
  width: 34px !important;
  height: 34px !important;
  margin: 0 10px 0 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item > .left img {
  display: block !important;
  width: 34px !important;
  height: 34px !important;
  border-radius: 50% !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item > .right {
  float: none !important;
  flex: 1 1 auto !important;
  width: auto !important;
  max-width: 100% !important;
  padding: 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item .bpr {
  font-size: 14px !important;
  line-height: 1.4 !important;
  font-weight: 600 !important;
  color: #1F2937 !important;
}
html.campus-wspj .bh-paper-pile-dialog .xsbgdetail .js-item .kcm {
  font-size: 12px !important;
  line-height: 1.4 !important;
  color: #6B7280 !important;
}

/* 评教：反馈意见/放弃评教查询表单 */
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-container {
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 8px 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-filters {
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  padding: 8px 0 !important;
  margin: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-filter-group {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 0 10px 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-label {
  float: none !important;
  display: block !important;
  width: auto !important;
  padding: 0 0 4px 0 !important;
  margin: 0 !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  color: #4B5563 !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-input-warp {
  float: none !important;
  display: block !important;
  width: 100% !important;
  max-width: 100% !important;
  margin: 0 !important;
  padding: 0 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-input-warp .jqx-widget,
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-input-warp input,
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-filter-group .bh-form-control {
  float: none !important;
  width: 100% !important;
  max-width: 100% !important;
  height: 36px !important;
  min-height: 36px !important;
  line-height: 36px !important;
  font-size: 13px !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-bottom {
  display: flex !important;
  flex-wrap: wrap !important;
  align-items: center !important;
  justify-content: space-between !important;
  width: 100% !important;
  height: auto !important;
  margin: 12px 0 0 0 !important;
  padding: 10px 0 0 0 !important;
  border-top: 1px solid #EEF1F6 !important;
  box-sizing: border-box !important;
  text-align: left !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-bottom > .bh-btn {
  flex: 0 0 auto !important;
  height: 36px !important;
  line-height: 24px !important;
  margin: 0 !important;
  padding: 6px 18px !important;
  border-radius: 8px !important;
  background: #0B57D0 !important;
  color: #fff !important;
  font-size: 13px !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-btn-wrap {
  position: static !important;
  float: none !important;
  flex: 1 1 auto !important;
  display: inline-block !important;
  width: auto !important;
  height: auto !important;
  margin: 0 0 0 8px !important;
  padding: 0 !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  text-align: right !important;
  white-space: nowrap !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-footer-btn-wrap a {
  width: auto !important;
  margin: 0 4px !important;
  padding: 0 !important;
  font-size: 12px !important;
  color: #0B57D0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .jqx-grid {
  height: 220px !important;
  min-height: 180px !important;
}
html.campus-wspj .bh-paper-pile-dialog .emap-FQ-label {
  text-align: left !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-empty-query-grid {
  display: none !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-empty-result {
  display: block !important;
  width: 100% !important;
  margin: 10px 0 0 0 !important;
  padding: 30px 16px !important;
  text-align: center !important;
  color: #9CA3AF !important;
  font-size: 13px !important;
  line-height: 1.5 !important;
  background: #F7F8FB !important;
  border: 1px solid #EDF0F5 !important;
  border-radius: 12px !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-radar-list {
  width: 100% !important;
  margin: 6px 0 0 0 !important;
  padding: 0 !important;
  border-top: 1px solid #E8ECF3 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-radar-row {
  display: flex !important;
  align-items: flex-start !important;
  gap: 6px !important;
  padding: 7px 0 !important;
  border-bottom: 1px solid #EEF1F6 !important;
  box-sizing: border-box !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-radar-row:last-child {
  border-bottom: 0 !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-radar-index {
  flex: 0 0 18px !important;
  width: 18px !important;
  height: 18px !important;
  line-height: 18px !important;
  margin-top: 2px !important;
  text-align: center !important;
  border-radius: 50% !important;
  background: #EAF2FF !important;
  color: #0B57D0 !important;
  font-size: 10px !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-radar-name {
  flex: 1 1 auto !important;
  min-width: 0 !important;
  font-size: 12px !important;
  line-height: 1.45 !important;
  color: #374151 !important;
  word-break: break-word !important;
}
html.campus-wspj .bh-paper-pile-dialog .campus-radar-value {
  flex: 0 0 auto !important;
  margin-left: 4px !important;
  font-size: 11px !important;
  line-height: 1.45 !important;
  color: #6B7280 !important;
  white-space: nowrap !important;
}
`;

export const JWAPP_FIT_SCRIPT: string = `(function () {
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
})();`;
