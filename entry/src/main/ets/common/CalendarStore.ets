import { http } from '@kit.NetworkKit';
import { webview } from '@kit.ArkWeb';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { PORTAL_UA } from './PortalFit';
import { portalWebController } from './PortalWebController';

/**
 * 日历页签使用的数据：只接学校《我的考试安排》。
 * 课程表暂不接入；后续如需接入，可复用同一个日历页签。
 */
export interface ExamItem {
  id: string;
  course: string;
  date: string;
  dateLabel: string;
  timeLabel: string;
  weekday: string;
  room: string;
  seat: string;
  teacher: string;
  examName: string;
  upcoming: boolean;
}

export interface CalendarPayload {
  semesterCode: string;
  semesterName: string;
  exams: ExamItem[];
  fetchedAt: number;
  fetchedLabel: string;
}

interface SemesterRow {
  DM?: string;
  MC?: string;
}

interface SemesterValue {
  DM: string;
  MC: string;
}

interface SemesterInfo {
  rows?: SemesterRow[];
}

interface SemesterData {
  dqxnxq?: SemesterInfo;
}

interface SemesterResponse {
  datas?: SemesterData;
}

interface ExamRow {
  KSRWID?: string;
  KCM?: string;
  KCH?: string;
  KSRQ?: string;
  KSSJMS?: string;
  JASMC?: string;
  ZWH?: string;
  ZJJSXM?: string;
  KSMC?: string;
}

interface ExamInfo {
  rows?: ExamRow[];
}

interface ExamData {
  cxxsksap?: ExamInfo;
}

interface ExamResponse {
  datas?: ExamData;
}

export const CALENDAR_DATA_KEY: string = 'calendarDataJson';
export const CALENDAR_LOADING_KEY: string = 'calendarLoading';
export const CALENDAR_ERROR_KEY: string = 'calendarError';

const EHAIL_BASE: string = 'https://ehall.njxzc.edu.cn';
const EXAM_API: string = EHAIL_BASE + '/jwapp/sys/studentWdksapApp';
const COOKIE_URL: string = EHAIL_BASE + '/jwapp/';

let calendarFetching: boolean = false;
let lastCalendarFetchAt: number = 0;

function dateKey(date: Date): string {
  const year = date.getFullYear();
  const month = date.getMonth() + 1;
  const day = date.getDate();
  return year + '-' + (month < 10 ? '0' + month : '' + month) + '-' + (day < 10 ? '0' + day : '' + day);
}

function shortDateLabel(value: string): string {
  const parts = value.split('-');
  if (parts.length < 3) {
    return value;
  }
  return Number(parts[1]) + '月' + Number(parts[2]) + '日';
}

function examTimeLabel(value: string): string {
  const space = value.indexOf(' ');
  if (space < 0) {
    return value;
  }
  let rest = value.substring(space + 1);
  const paren = rest.indexOf('(');
  if (paren >= 0) {
    rest = rest.substring(0, paren);
  }
  return rest.trim();
}

function examWeekday(value: string): string {
  const open = value.indexOf('(');
  const close = value.indexOf(')', open + 1);
  if (open >= 0 && close > open) {
    return value.substring(open + 1, close);
  }
  return '';
}

function examWeekdayFromDate(date: string): string {
  const parts = date.split('-');
  if (parts.length < 3) {
    return '';
  }
  const dateObj = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
  const names: string[] = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
  return names[dateObj.getDay()];
}

async function postForm(url: string, cookie: string, body: string): Promise<string> {
  const httpRequest = http.createHttp();
  try {
    const options: http.HttpRequestOptions = {
      method: http.RequestMethod.POST,
      header: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Cookie': cookie,
        'User-Agent': PORTAL_UA
      },
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 10000,
      readTimeout: 15000
    };
    if (body.length > 0) {
      options.extraData = body;
    }
    const response = await httpRequest.request(url, options);
    if (response.responseCode !== 200) {
      throw new Error('HTTP ' + response.responseCode + ' ' + url);
    }
    const text = response.result as string;
    if (text.length === 0 || text.charAt(0) !== '{') {
      if (text.indexOf('统一身份认证') >= 0 || text.indexOf('authserver') >= 0) {
        throw new Error('LOGIN_REQUIRED');
      }
      throw new Error('non-json response from ' + url + ': ' + text.substring(0, 120));
    }
    return text;
  } finally {
    httpRequest.destroy();
  }
}

async function fetchSemester(cookie: string): Promise<SemesterValue> {
  const response = await postForm(EXAM_API + '/modules/wdksap/dqxnxq.do', cookie, '');
  const parsed = JSON.parse(response) as SemesterResponse;
  const rows = parsed.datas?.dqxnxq?.rows;
  if (rows && rows.length > 0) {
    return {
      DM: rows[0].DM ? rows[0].DM : '',
      MC: rows[0].MC ? rows[0].MC : ''
    };
  }
  return { DM: '', MC: '' };
}

async function fetchExams(cookie: string, semesterCode: string): Promise<ExamItem[]> {
  const param = 'requestParamStr=' + encodeURIComponent(JSON.stringify({
    XNXQDM: semesterCode,
    '*order': '-KSRQ,-KSSJMS'
  }));
  const response = await postForm(EXAM_API + '/WdksapController/cxxsksap.do', cookie, param);
  const parsed = JSON.parse(response) as ExamResponse;
  const rows = parsed.datas?.cxxsksap?.rows || [];
  const today = dateKey(new Date());
  const exams: ExamItem[] = [];
  for (let i = 0; i < rows.length; i++) {
    const row = rows[i];
    const date = row.KSRQ || '';
    if (!date) {
      continue;
    }
    const rawTime = row.KSSJMS || '';
    const weekday = examWeekday(rawTime) || examWeekdayFromDate(date);
    exams.push({
      id: row.KSRWID || (date + '-' + (row.KCM || '')),
      course: row.KCM || '',
      date: date,
      dateLabel: shortDateLabel(date),
      timeLabel: examTimeLabel(rawTime),
      weekday: weekday,
      room: row.JASMC || '',
      seat: row.ZWH || '',
      teacher: row.ZJJSXM || '',
      examName: row.KSMC || '',
      upcoming: date >= today
    });
  }
  exams.sort((a: ExamItem, b: ExamItem) => {
    if (a.date !== b.date) {
      return a.date < b.date ? -1 : 1;
    }
    return a.timeLabel < b.timeLabel ? -1 : 1;
  });
  return exams;
}

const EXAM_CACHE_FILE_NAME: string = 'exam_calendar_cache.json';
let calendarCachePath: string = '';

function hasCachedCalendarData(): boolean {
  try {
    const json = AppStorage.get<string>(CALENDAR_DATA_KEY);
    return !!json && json.length > 0;
  } catch (error) {
    return false;
  }
}

export function initializeCalendarCache(context: common.UIAbilityContext): void {
  calendarCachePath = context.filesDir + '/' + EXAM_CACHE_FILE_NAME;
  try {
    if (hasCachedCalendarData()) {
      return;
    }
  } catch (error) {}
  try {
    if (!fileIo.accessSync(calendarCachePath)) {
      return;
    }
    const text = fileIo.readTextSync(calendarCachePath);
    const payload = JSON.parse(text) as CalendarPayload;
    if (!payload || !payload.exams || payload.fetchedAt <= 0) {
      return;
    }
    AppStorage.setOrCreate(CALENDAR_DATA_KEY, text);
    AppStorage.setOrCreate(CALENDAR_ERROR_KEY, '');
  } catch (error) {
    hilog.error(0x0000, 'CampusHubCalendar', 'read exam cache failed: %{public}s',
      (error as Error).message || String(error));
  }
}

function saveCalendarCache(json: string): void {
  if (calendarCachePath.length === 0) {
    return;
  }
  try {
    const file = fileIo.openSync(calendarCachePath,
      fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
    fileIo.writeSync(file.fd, json);
    fileIo.closeSync(file);
  } catch (error) {
    hilog.error(0x0000, 'CampusHubCalendar', 'write exam cache failed: %{public}s',
      (error as Error).message || String(error));
  }
}

function delay(ms: number): Promise<void> {
  return new Promise<void>((resolve: () => void) => {
    setTimeout(() => {
      resolve();
    }, ms);
  });
}

async function warmupJwappSession(): Promise<boolean> {
  let currentUrl = '';
  try {
    currentUrl = portalWebController.getUrl();
  } catch (error) {
    return false;
  }
  if (currentUrl.length === 0 || currentUrl.indexOf('authserver.njxzc.edu.cn') >= 0) {
    return false;
  }
  const script = "(function(){try{var id='__campus_jwapp_warmup';" +
    "var old=document.getElementById(id);if(old&&old.parentNode){old.parentNode.removeChild(old);}" +
    "var f=document.createElement('iframe');f.id=id;f.style.display='none';" +
    "var service='https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp/modules/wdksap/dqxnxq.do';" +
    "f.src='https://authserver.njxzc.edu.cn/authserver/login?service='+encodeURIComponent(service)+'&_t='+Date.now();" +
    "(document.body||document.documentElement).appendChild(f);" +
    "setTimeout(function(){try{if(f.parentNode){f.parentNode.removeChild(f);}}catch(e){}},12000);" +
    "return 'ok';}catch(e){return 'err';}})()";
  try {
    const injected = await portalWebController.runJavaScript(script);
    hilog.info(0x0000, 'CampusHubCalendar', 'jwapp warmup injected: %{public}s', String(injected));
    if (String(injected).indexOf('ok') < 0) {
      return false;
    }
    await delay(3000);
    return true;
  } catch (error) {
    hilog.error(0x0000, 'CampusHubCalendar', 'jwapp warmup failed: %{public}s',
      (error as Error).message || String(error));
    return false;
  }
}

/**
 * 门户登录态存在、但 jwapp 的会话 Cookie（_WEU，path=/jwapp/）缺失或过期时，
 * 《我的考试安排》接口会直接返回 403，而不是跳统一身份认证。
 * 在门户 WebView 里用隐藏 iframe 打开一次《我的考试安排》页面，让服务端重新种下 jwapp 会话 Cookie，
 * 然后再重试接口。
 */
async function warmupJwappApp(): Promise<boolean> {
  let currentUrl = '';
  try {
    currentUrl = portalWebController.getUrl();
  } catch (error) {
    return false;
  }
  if (currentUrl.length === 0 || currentUrl.indexOf('authserver.njxzc.edu.cn') >= 0) {
    return false;
  }
  const script = "(function(){try{var id='__campus_jwapp_app_warmup';" +
    "var old=document.getElementById(id);if(old&&old.parentNode){old.parentNode.removeChild(old);}" +
    "window.__campusJwappAppWarm=false;" +
    "var f=document.createElement('iframe');f.id=id;f.style.display='none';" +
    "f.onload=function(){window.__campusJwappAppWarm=true;};" +
    "f.src='https://ehall.njxzc.edu.cn/jwapp/sys/studentWdksapApp/*default/index.do?campus_warmup='+Date.now();" +
    "(document.body||document.documentElement).appendChild(f);" +
    "setTimeout(function(){try{if(f.parentNode){f.parentNode.removeChild(f);}}catch(e){}},20000);" +
    "return 'ok';}catch(e){return 'err';}})()";
  try {
    const injected = await portalWebController.runJavaScript(script);
    hilog.info(0x0000, 'CampusHubCalendar', 'jwapp app warmup injected: %{public}s', String(injected));
    if (String(injected).indexOf('ok') < 0) {
      return false;
    }
    let ready = false;
    for (let i = 0; i < 16; i++) {
      await delay(500);
      try {
        const state = await portalWebController.runJavaScript(
          "window.__campusJwappAppWarm ? 'ready' : 'waiting'");
        if (String(state).indexOf('ready') >= 0) {
          ready = true;
          break;
        }
      } catch (error) {}
    }
    // 页面加载完成后 JWAPP 还会异步请求并写入 _WEU(/jwapp/) 会话 Cookie；
    // 实测要数秒才稳定，这里固定多等 4.5 秒再重试接口，避开中间态 403。
    await delay(4500);
    hilog.info(0x0000, 'CampusHubCalendar', 'jwapp app warmup ready=%{public}s', String(ready));
    return true;
  } catch (error) {
    hilog.error(0x0000, 'CampusHubCalendar', 'jwapp app warmup failed: %{public}s',
      (error as Error).message || String(error));
    return false;
  }
}

function saveExamPayload(semester: SemesterValue, exams: ExamItem[]): void {
  const now = new Date();
  const nowTime: string = dateKey(now) + ' ' + (now.getHours() < 10 ? '0' + now.getHours() : '' + now.getHours())
    + ':' + (now.getMinutes() < 10 ? '0' + now.getMinutes() : '' + now.getMinutes());
  const payload: CalendarPayload = {
    semesterCode: semester.DM,
    semesterName: semester.MC,
    exams: exams,
    fetchedAt: Date.now(),
    fetchedLabel: nowTime
  };
  const payloadJson = JSON.stringify(payload);
  AppStorage.setOrCreate(CALENDAR_DATA_KEY, payloadJson);
  AppStorage.setOrCreate(CALENDAR_ERROR_KEY, '');
  saveCalendarCache(payloadJson);
  lastCalendarFetchAt = Date.now();
}

export async function refreshCalendarData(force: boolean = false): Promise<void> {
  if (calendarFetching) {
    return;
  }
  if (!force && lastCalendarFetchAt > 0 && Date.now() - lastCalendarFetchAt < 15000) {
    return;
  }
  calendarFetching = true;
  AppStorage.setOrCreate(CALENDAR_LOADING_KEY, true);
  try {
    let warmupCount = 0;
    while (true) {
      let cookie = '';
      try {
        cookie = webview.WebCookieManager.fetchCookieSync(COOKIE_URL);
      } catch (error) {
        cookie = '';
      }
      if (cookie.length === 0) {
        AppStorage.setOrCreate(CALENDAR_ERROR_KEY, hasCachedCalendarData()
          ? '门户登录状态已过期，当前显示的是上次保存的考试安排；请打开“门户”重新登录，再回到日历刷新。'
          : '请先打开“门户”完成登录，再回到日历查看考试安排。');
        return;
      }
      try {
        const semester = await fetchSemester(cookie);
        if (semester.DM.length === 0 || semester.MC.length === 0) {
          throw new Error('empty semester');
        }
        const exams = await fetchExams(cookie, semester.DM);
        saveExamPayload(semester, exams);
        return;
      } catch (error) {
        const err = error as Error;
        const message = err.message || String(error);
        if ((message === 'LOGIN_REQUIRED' || message.indexOf('HTTP 403') === 0) && warmupCount < 2) {
          warmupCount++;
          hilog.info(0x0000, 'CampusHubCalendar',
            'exam api failed (%{public}s); trying jwapp warmup #%{public}d', message, warmupCount);
          const warmed = message === 'LOGIN_REQUIRED'
            ? await warmupJwappSession()
            : await warmupJwappApp();
          if (warmed) {
            continue;
          }
        }
        hilog.error(0x0000, 'CampusHubCalendar', 'refresh exams failed: %{public}s', message);
        if (message === 'LOGIN_REQUIRED') {
          AppStorage.setOrCreate(CALENDAR_ERROR_KEY, hasCachedCalendarData()
            ? '门户登录状态已过期，当前显示的是上次保存的考试安排；请打开“门户”重新登录，再回到日历刷新。'
            : '门户登录状态已过期，请打开“门户”重新登录，再回到日历刷新。');
        } else {
          AppStorage.setOrCreate(CALENDAR_ERROR_KEY, hasCachedCalendarData()
            ? '读取考试安排失败，当前显示的是上次保存的考试安排，请检查网络后重试。'
            : '读取考试安排失败，请检查网络后重试。');
        }
        return;
      }
    }
  } finally {
    calendarFetching = false;
    AppStorage.setOrCreate(CALENDAR_LOADING_KEY, false);
  }
}
