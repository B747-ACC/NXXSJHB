import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

interface XsxkTokenRecord {
  token: string;
  savedAt: number;
}

const TOKEN_FILE_NAME: string = 'xsxk_token_v1.json';
// 选课系统的 token 由教务端控制有效期；这里只做上限保护，失效时页面返回 401 会自动清掉。
const TOKEN_MAX_AGE_MS: number = 30 * 24 * 60 * 60 * 1000;

function tokenPath(context: common.UIAbilityContext): string {
  return context.filesDir + '/' + TOKEN_FILE_NAME;
}

/**
 * 读取上次保存的选课登录 token。
 * 选课页面把登录态放在 sessionStorage 里，WebView 重新创建或应用重启后会丢，
 * 导致每次打开都要重新登录；这里读出来交给页面注入脚本恢复。
 */
export function loadXsxkToken(context: common.UIAbilityContext): string {
  try {
    const path = tokenPath(context);
    if (!fileIo.accessSync(path)) {
      return '';
    }
    const record = JSON.parse(fileIo.readTextSync(path)) as XsxkTokenRecord;
    if (!record || !record.token || !record.savedAt ||
      Date.now() - record.savedAt > TOKEN_MAX_AGE_MS) {
      return '';
    }
    return record.token;
  } catch (error) {
    return '';
  }
}

export function saveXsxkToken(context: common.UIAbilityContext, token: string): void {
  try {
    if (!token || token.length === 0) {
      return;
    }
    const record: XsxkTokenRecord = { token: token, savedAt: Date.now() };
    const file = fileIo.openSync(tokenPath(context),
      fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
    fileIo.writeSync(file.fd, JSON.stringify(record));
    fileIo.closeSync(file);
    hilog.info(0x0000, 'CampusXsxk', 'saved xsxk token, length=%{public}d', token.length);
  } catch (error) {
    hilog.error(0x0000, 'CampusXsxk', 'save token failed: %{public}s',
      (error as Error).message || String(error));
  }
}

export function clearXsxkToken(context: common.UIAbilityContext): void {
  try {
    const path = tokenPath(context);
    if (fileIo.accessSync(path)) {
      fileIo.unlinkSync(path);
    }
  } catch (error) {
    hilog.error(0x0000, 'CampusXsxk', 'clear token failed: %{public}s',
      (error as Error).message || String(error));
  }
}
