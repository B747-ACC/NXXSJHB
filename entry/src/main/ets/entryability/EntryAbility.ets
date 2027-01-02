import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { setupPortalUserAgents } from '../common/PortalWebController';
import {
  restoreSessionCookieSnapshot,
  saveSessionCookieSnapshot
} from '../common/SessionCookieVault';

const DOMAIN: number = 0x0000;
const TAG: string = 'CampusHub';

export default class EntryAbility extends UIAbility {
  onCreate(): void {
    try {
      // API 26 起可以把本应用的 HiLog 写入私有沙箱，供“我的”页生成应用日志。
      hilog.setOutputType(hilog.OutputType.PRIVATE_SANDBOX_WITH_CONSOLE);
    } catch (error) {}
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    setupPortalUserAgents();
    restoreSessionCookieSnapshot(this.context);
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, TAG, 'Failed to load pages/Index: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(DOMAIN, TAG, 'Succeeded in loading pages/Index.');
    });
  }

  onBackground(): void {
    try {
      // 切到其他应用后系统可能在 30 秒定时落盘前回收进程，这里主动保存登录 Cookie。
      webview.WebCookieManager.saveCookieAsync().catch(() => {});
    } catch (error) {}
    try {
      saveSessionCookieSnapshot(this.context);
    } catch (error) {}
  }
}
