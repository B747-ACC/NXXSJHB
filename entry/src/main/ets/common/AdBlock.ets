import { AD_HOSTS } from './AppConfig';

/**
 * 仅用于判断 H5 请求是否命中广告域名，不处理原生 App 广告。
 */
export class AdBlock {
  static isAdRequest(url: string): boolean {
    const lowerUrl: string = url.toLowerCase();
    for (let i: number = 0; i < AD_HOSTS.length; i++) {
      if (lowerUrl.indexOf(AD_HOSTS[i].toLowerCase()) >= 0) {
        return true;
      }
    }
    return false;
  }
}
