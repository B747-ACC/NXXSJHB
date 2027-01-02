import { webview } from '@kit.ArkWeb';

/**
 * 选课页签的 WebView 控制器。
 * 放在模块级，页面级 onBackPress 才能检查/回退选课网页历史。
 */
export const xsxkWebController: webview.WebviewController = new webview.WebviewController();

/**
 * 注入到选课页面里的原生桥名称，用于保存/读取登录 token。
 */
export const XSXK_BRIDGE_NAME: string = 'campusXsxk';
