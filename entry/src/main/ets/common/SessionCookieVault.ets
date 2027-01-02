import { webview } from '@kit.ArkWeb';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

interface CookieGroup {
  url: string;
  path: string;
}

interface CookieRecord {
  name: string;
  value: string;
  url: string;
  path: string;
}

interface CookieSnapshot {
  savedAt: number;
  records: CookieRecord[];
}

const VAULT_FILE_NAME: string = 'session_cookies_v1.json';
const COOKIE_MAX_AGE_SECONDS: number = 7 * 24 * 60 * 60;
const SNAPSHOT_MAX_AGE_MS: number = 7 * 24 * 60 * 60 * 1000;

const COOKIE_GROUPS: CookieGroup[] = [
  { url: 'https://authserver.njxzc.edu.cn/', path: '/' },
  { url: 'https://authserver.njxzc.edu.cn/authserver/login', path: '/authserver' },
  { url: 'https://ehall.njxzc.edu.cn/', path: '/' },
  { url: 'https://ehall.njxzc.edu.cn/xsnew/index.html', path: '/xsnew' },
  { url: 'https://ehall.njxzc.edu.cn/jwapp/', path: '/jwapp' },
  {
    url: 'https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp/',
    path: '/jwapp/sys/studentWdksapApp'
  },
  { url: 'https://appas.appcasb.njxzc.edu.cn/', path: '/' },
  // 选课系统是 http 站点；目前登录态主要在 sessionStorage，这里顺带保存它可能写入的 Cookie
  { url: 'http://xsxk.njxzc.edu.cn/', path: '/' },
  { url: 'http://xsxk.njxzc.edu.cn/xsxk', path: '/xsxk' }
];

function vaultPath(context: common.UIAbilityContext): string {
  return context.filesDir + '/' + VAULT_FILE_NAME;
}

function parseCookiePairs(raw: string): string[] {
  const pairs: string[] = [];
  if (!raw || raw.length === 0) {
    return pairs;
  }
  const parts = raw.split('; ');
  for (let i = 0; i < parts.length; i++) {
    const part = parts[i].trim();
    if (part.length > 0) {
      pairs.push(part);
    }
  }
  return pairs;
}

function pairName(pair: string): string {
  const equal = pair.indexOf('=');
  return equal >= 0 ? pair.substring(0, equal) : pair;
}

function pairValue(pair: string): string {
  const equal = pair.indexOf('=');
  return equal >= 0 ? pair.substring(equal + 1) : '';
}

function buildSnapshot(): CookieSnapshot {
  const records: CookieRecord[] = [];
  const seenPairs: string[] = [];
  for (let i = 0; i < COOKIE_GROUPS.length; i++) {
    const group = COOKIE_GROUPS[i];
    let raw = '';
    try {
      raw = webview.WebCookieManager.fetchCookieSync(group.url);
    } catch (error) {
      raw = '';
    }
    const pairs = parseCookiePairs(raw);
    for (let j = 0; j < pairs.length; j++) {
      const pair = pairs[j];
      const name = pairName(pair);
      if (name.length === 0 || seenPairs.indexOf(pair) >= 0) {
        continue;
      }
      seenPairs.push(pair);
      records.push({
        name: name,
        value: pairValue(pair),
        url: group.url,
        path: group.path
      });
    }
  }
  return { savedAt: Date.now(), records: records };
}

function clearCastgc(): void {
  try {
    const value = 'CASTGC=; Max-Age=0; Path=/authserver; Secure; HttpOnly';
    try {
      webview.WebCookieManager.configCookieSync(
        'https://authserver.njxzc.edu.cn/authserver/login', value, false, true);
    } catch (innerError) {
      webview.WebCookieManager.configCookieSync(
        'https://authserver.njxzc.edu.cn/authserver/login', value);
    }
  } catch (error) {}
}

export function saveSessionCookieSnapshot(context: common.UIAbilityContext): void {
  try {
    const snapshot = buildSnapshot();
    const path = vaultPath(context);
    let currentHasTgt = false;
    const kept: CookieRecord[] = [];
    for (let i = 0; i < snapshot.records.length; i++) {
      if (snapshot.records[i].name === 'CASTGC') {
        currentHasTgt = true;
        continue;
      }
      kept.push(snapshot.records[i]);
    }
    snapshot.records = kept;
    const file = fileIo.openSync(path,
      fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
    fileIo.writeSync(file.fd, JSON.stringify(snapshot));
    fileIo.closeSync(file);
    hilog.info(0x0000, 'CampusCookieVault',
      'saved %{public}d cookies (CASTGC not persisted), currentHadTgt=%{public}s',
      snapshot.records.length, String(currentHasTgt));
  } catch (error) {
    hilog.error(0x0000, 'CampusCookieVault', 'save failed: %{public}s',
      (error as Error).message || String(error));
  }
}

export function restoreSessionCookieSnapshot(context: common.UIAbilityContext): void {
  try {
    // 本校 CAS 的 CASTGC 使用一次后会被服务端作废；继续带着旧 TGT 访问会把本来有效的 ehall 会话踢回登录页。
    // 因此只恢复 ehall/jwapp/AppCASB 会话 Cookie，并主动清掉 WebView 磁盘里的旧 CASTGC。
    clearCastgc();
    const path = vaultPath(context);
    if (!fileIo.accessSync(path)) {
      return;
    }
    const snapshot = JSON.parse(fileIo.readTextSync(path)) as CookieSnapshot;
    if (!snapshot || !snapshot.records || snapshot.records.length === 0 ||
      Date.now() - snapshot.savedAt > SNAPSHOT_MAX_AGE_MS) {
      return;
    }
    let restored = 0;
    for (let i = 0; i < snapshot.records.length; i++) {
      const record = snapshot.records[i];
      if (!record.name || !record.value || !record.url || !record.path || record.name === 'CASTGC') {
        continue;
      }
      try {
        // 选课系统是 http 站点，给它的 Cookie 加 Secure 会导致浏览器不回传；只对 https 站点加 Secure。
        const securePart = record.url.indexOf('https://') === 0 ? '; Secure' : '';
        const cookieValue = record.name + '=' + record.value + '; Max-Age=' + COOKIE_MAX_AGE_SECONDS +
          '; Path=' + record.path + securePart;
        try {
          // includeHttpOnly=true 才允许覆盖 WebView/JWAPP 里带 HttpOnly 的旧会话 Cookie。
          webview.WebCookieManager.configCookieSync(record.url, cookieValue, false, true);
        } catch (innerError) {
          webview.WebCookieManager.configCookieSync(record.url, cookieValue);
        }
        restored++;
      } catch (error) {}
    }
    clearCastgc();
    if (restored > 0) {
      webview.WebCookieManager.saveCookieAsync().catch(() => {});
      hilog.info(0x0000, 'CampusCookieVault', 'restored %{public}d session cookies', restored);
    }
  } catch (error) {
    hilog.error(0x0000, 'CampusCookieVault', 'restore failed: %{public}s',
      (error as Error).message || String(error));
  }
}
