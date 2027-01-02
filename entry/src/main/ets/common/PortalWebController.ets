import { webview } from '@kit.ArkWeb';
import { AUTH_MOBILE_UA, PORTAL_UA } from './PortalFit';

/**
 * 门户页签的 WebView 控制器。
 * 放在模块级，页面级 onBackPress 才能检查/回退网页历史。
 */
export const portalWebController: webview.WebviewController = new webview.WebviewController();

/**
 * 融合门户和 JW APP 接口需要桌面 UA；学校统一身份认证页需要手机 UA 才能返回
 * 手机版登录模板。API 20 起可按 host 设置应用级 UA，避免运行中切换 UA 触发整页重新加载
 * （切换 UA 会把已经渲染好的登录页刷掉，表现为要输入两次密码）。
 */
let perHostUserAgentActive: boolean = false;

export function setupPortalUserAgents(): void {
  try {
    webview.WebviewController.setAppCustomUserAgent(PORTAL_UA);
    // 统一身份认证页和选课系统（xsxk）都按手机 UA 走手机版/手机登录；其余站点保持桌面 UA。
    webview.WebviewController.setUserAgentForHosts(AUTH_MOBILE_UA, ['authserver.njxzc.edu.cn', 'xsxk.njxzc.edu.cn']);
    perHostUserAgentActive = true;
  } catch (error) {
    // API < 20 不支持按 host 设置 UA。此时退回桌面 UA，保证门户可用；
    // 登录页会是学校认证页的桌面版，但不会反复刷新。
    perHostUserAgentActive = false;
    try {
      webview.WebviewController.setAppCustomUserAgent(PORTAL_UA);
    } catch (fallbackError) {}
  }
}

export function isPerHostUserAgentActive(): boolean {
  return perHostUserAgentActive;
}
