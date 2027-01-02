import { http } from '@kit.NetworkKit';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { pdfService } from '@kit.PDFKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { PORTAL_UA } from './PortalFit';

export const SCHOOL_CALENDAR_PAGE_URL: string = 'https://www.njxzc.edu.cn/7238/list.psp';
export const SCHOOL_CALENDAR_TITLE: string = '2026-2027学年校历';

export interface SchoolEvent {
  id: string;
  date: string;
  endDate: string;
  title: string;
  kind: string;
  note: string;
}

export interface SchoolTerm {
  id: string;
  name: string;
  start: string;
  end: string;
  weekCount: number;
}

export interface SchoolVacation {
  label: string;
  start: string;
  end: string;
}

export interface SchoolDaySummary {
  termName: string;
  badge: string;
  range: string;
  note: string;
  inTerm: boolean;
  events: SchoolEvent[];
}

export interface SchoolCalendarData {
  title: string;
  terms: SchoolTerm[];
  openings: SchoolVacation[];
  vacations: SchoolVacation[];
  events: SchoolEvent[];
  sourcePdfUrl: string;
  fetchedAt: number;
  fetchedLabel: string;
  pageCheckedAt: number;
}

export const SCHOOL_CALENDAR_VERSION_KEY: string = 'schoolCalendarVersion';
export const SCHOOL_CALENDAR_DEFAULT_PDF_URL: string =
  'https://www.njxzc.edu.cn/_upload/article/files/71/e2/299939a2403c95b378ccad9be703/671966cc-0350-4491-b4e1-c1ef279ded88.pdf';

export const SCHOOL_TERMS: SchoolTerm[] = [
  {
    id: '2026-2027-1',
    name: '2026-2027学年第一学期',
    start: '2026-09-07',
    end: '2027-01-15',
    weekCount: 19
  },
  {
    id: '2026-2027-2',
    name: '2026-2027学年第二学期',
    start: '2027-02-22',
    end: '2027-07-02',
    weekCount: 19
  }
];

export const SCHOOL_OPENING_PERIODS: SchoolVacation[] = [
  { label: '第一学期报到', start: '2026-09-05', end: '2026-09-06' },
  { label: '第二学期报到', start: '2027-02-20', end: '2027-02-21' }
];

export const SCHOOL_VACATIONS: SchoolVacation[] = [
  { label: '寒假', start: '2027-01-16', end: '2027-02-19' },
  { label: '暑假', start: '2027-07-03', end: '2027-09-05' }
];

export const SCHOOL_EVENTS: SchoolEvent[] = [
  {
    id: 'term1-register',
    date: '2026-09-05',
    endDate: '2026-09-06',
    title: '在校生报到',
    kind: '开学',
    note: '2024级“专转本”新生也于9月5日报到；9月7日正式上课。'
  },
  {
    id: 'term1-first-class',
    date: '2026-09-07',
    endDate: '2026-09-07',
    title: '第一学期正式上课',
    kind: '开学',
    note: '第一教学周开始，共19个教学周。'
  },
  {
    id: 'freshman-register',
    date: '2026-09-12',
    endDate: '2026-09-12',
    title: '2026级新生报到',
    kind: '新生',
    note: '2026级新生报到日。'
  },
  {
    id: 'mid-autumn-2026',
    date: '2026-09-25',
    endDate: '2026-09-25',
    title: '中秋节',
    kind: '假期',
    note: '假期安排按学校通知执行。'
  },
  {
    id: 'national-day-2026',
    date: '2026-10-01',
    endDate: '2026-10-01',
    title: '国庆节',
    kind: '假期',
    note: '假期安排按学校通知执行。'
  },
  {
    id: 'tao-anniversary',
    date: '2026-10-18',
    endDate: '2026-10-18',
    title: '陶行知诞辰135周年纪念日',
    kind: '活动',
    note: '陶行知先生诞辰纪念日。'
  },
  {
    id: 'sports-meeting-2026',
    date: '2026-10-29',
    endDate: '2026-10-30',
    title: '校运动会',
    kind: '活动',
    note: '校历标注的运动会日期。'
  },
  {
    id: 'new-year-2027',
    date: '2027-01-01',
    endDate: '2027-01-01',
    title: '元旦',
    kind: '假期',
    note: '假期安排按学校通知执行。'
  },
  {
    id: 'winter-vacation',
    date: '2027-01-16',
    endDate: '2027-02-19',
    title: '寒假',
    kind: '假期',
    note: '学生1月16日开始放寒假。'
  },
  {
    id: 'term2-register',
    date: '2027-02-20',
    endDate: '2027-02-21',
    title: '第二学期学生报到',
    kind: '开学',
    note: '2月20日、21日报到，2月22日正式上课。'
  },
  {
    id: 'term2-first-class',
    date: '2027-02-22',
    endDate: '2027-02-22',
    title: '第二学期正式上课',
    kind: '开学',
    note: '第二学期第一教学周开始，共19个教学周。'
  },
  {
    id: 'school-anniversary-2027',
    date: '2027-03-15',
    endDate: '2027-03-15',
    title: '校庆日',
    kind: '活动',
    note: '南京晓庄学院校庆日。'
  },
  {
    id: 'qingming-2027',
    date: '2027-04-05',
    endDate: '2027-04-05',
    title: '清明节',
    kind: '假期',
    note: '假期安排按学校通知执行。'
  },
  {
    id: 'labour-day-2027',
    date: '2027-05-01',
    endDate: '2027-05-01',
    title: '劳动节',
    kind: '假期',
    note: '假期安排按学校通知执行。'
  },
  {
    id: 'dragon-boat-2027',
    date: '2027-06-09',
    endDate: '2027-06-09',
    title: '端午节',
    kind: '假期',
    note: '假期安排按学校通知执行。'
  },
  {
    id: 'summer-vacation',
    date: '2027-07-03',
    endDate: '2027-09-05',
    title: '暑假',
    kind: '假期',
    note: '学生7月3日开始放暑假。'
  }
];

let activeSchoolCalendar: SchoolCalendarData = {
  title: SCHOOL_CALENDAR_TITLE,
  terms: SCHOOL_TERMS,
  openings: SCHOOL_OPENING_PERIODS,
  vacations: SCHOOL_VACATIONS,
  events: SCHOOL_EVENTS,
  sourcePdfUrl: SCHOOL_CALENDAR_DEFAULT_PDF_URL,
  fetchedAt: 0,
  fetchedLabel: '内置数据',
  pageCheckedAt: 0
};

export function getSchoolCalendarTitle(): string {
  return activeSchoolCalendar.title;
}

export function getSchoolCalendarUpdatedLabel(): string {
  return activeSchoolCalendar.fetchedLabel;
}

function utcDay(key: string): number {
  const parts: string[] = key.split('-');
  return Date.UTC(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
}

function daysBetween(start: string, end: string): number {
  return Math.round((utcDay(end) - utcDay(start)) / 86400000);
}

function isWithin(dateKey: string, start: string, end: string): boolean {
  return dateKey >= start && dateKey <= end;
}

export function schoolEventsForDate(dateKey: string): SchoolEvent[] {
  const result: SchoolEvent[] = [];
  for (let i = 0; i < activeSchoolCalendar.events.length; i++) {
    const event = activeSchoolCalendar.events[i];
    if (isWithin(dateKey, event.date, event.endDate)) {
      result.push(event);
    }
  }
  return result;
}

export function schoolTermForDate(dateKey: string): SchoolTerm | null {
  for (let i = 0; i < activeSchoolCalendar.terms.length; i++) {
    const term = activeSchoolCalendar.terms[i];
    if (isWithin(dateKey, term.start, term.end)) {
      return term;
    }
  }
  return null;
}

export function schoolVacationForDate(dateKey: string): SchoolVacation | null {
  for (let i = 0; i < activeSchoolCalendar.vacations.length; i++) {
    const vacation = activeSchoolCalendar.vacations[i];
    if (isWithin(dateKey, vacation.start, vacation.end)) {
      return vacation;
    }
  }
  return null;
}

export function schoolOpeningPeriodForDate(dateKey: string): SchoolVacation | null {
  for (let i = 0; i < activeSchoolCalendar.openings.length; i++) {
    const period = activeSchoolCalendar.openings[i];
    if (isWithin(dateKey, period.start, period.end)) {
      return period;
    }
  }
  return null;
}

export function schoolWeekOfDate(term: SchoolTerm, dateKey: string): number {
  if (dateKey < term.start || dateKey > term.end) {
    return 0;
  }
  const week = Math.floor(daysBetween(term.start, dateKey) / 7) + 1;
  return Math.max(1, Math.min(term.weekCount, week));
}

export function schoolDaySummary(dateKey: string): SchoolDaySummary {
  const term = schoolTermForDate(dateKey);
  const opening = schoolOpeningPeriodForDate(dateKey);
  const vacation = schoolVacationForDate(dateKey);
  if (term) {
    const range = term.start.replace(/-/g, '.') + ' - ' + term.end.replace(/-/g, '.');
    return {
      termName: term.name,
      badge: '第' + schoolWeekOfDate(term, dateKey) + '周',
      range: range,
      note: '点击日期查看当天校历与考试安排。',
      inTerm: true,
      events: schoolEventsForDate(dateKey)
    };
  }
  if (opening) {
    return {
      termName: activeSchoolCalendar.title,
      badge: opening.label,
      range: opening.start.replace(/-/g, '.') + ' - ' + opening.end.replace(/-/g, '.'),
      note: '开学报到安排，具体以学校通知为准。',
      inTerm: false,
      events: schoolEventsForDate(dateKey)
    };
  }
  if (vacation) {
    return {
      termName: activeSchoolCalendar.title,
      badge: vacation.label,
      range: vacation.start.replace(/-/g, '.') + ' - ' + vacation.end.replace(/-/g, '.'),
      note: vacation.label + '期间，具体安排以学校通知为准。',
      inTerm: false,
      events: schoolEventsForDate(dateKey)
    };
  }
  return {
    termName: activeSchoolCalendar.title,
    badge: '非教学周',
    range: '',
    note: '当前日期不在校历教学周内。',
    inTerm: false,
    events: schoolEventsForDate(dateKey)
  };
}

interface DateRef {
  month: number;
  day: number;
}

interface ParsedSchoolPage {
  semester: number;
  firstYear: number;
  secondYear: number;
  calendarTitle: string;
  termName: string;
  classStart: string;
  registrationStart: string;
  registrationEnd: string;
  vacationStart: string;
  vacationLabel: string;
  vacationNote: string;
  weekCount: number;
  openings: SchoolVacation[];
  events: SchoolEvent[];
}

interface SchoolCalendarPageRef {
  pdfUrl: string;
}

const WEEK_LABELS: string[] = [
  '十九', '十八', '十七', '十六', '十五', '十四', '十三', '十二', '十一',
  '十', '九', '八', '七', '六', '五', '四', '三', '二', '一'
];

const TABLE_EVENT_LABELS: string[] = [
  '校运动会', '运动会', '校庆日', '中秋节', '国庆节', '元旦',
  '清明节', '劳动节', '端午节', '寒假', '暑假'
];

const HOLIDAY_EVENT_LABELS: string[] = [
  '中秋节', '国庆节', '元旦', '清明节', '劳动节', '端午节'
];

const PAGE_CHECK_INTERVAL_MS: number = 24 * 60 * 60 * 1000;
const CACHE_FILE_NAME: string = 'school_calendar_cache_v1.json';
const CACHE_PDF_NAME: string = 'school_calendar_parse.pdf';

let schoolCalendarTaskRunning: boolean = false;
let schoolCalendarVersionCounter: number = 0;

function pad2(value: number): string {
  return value < 10 ? '0' + value : '' + value;
}

function dateKeyOfParts(year: number, month: number, day: number): string {
  return year + '-' + pad2(month) + '-' + pad2(day);
}

function dateFromKey(key: string): Date {
  const parts: string[] = key.split('-');
  return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
}

function addDaysToKey(key: string, days: number): string {
  const parts: string[] = key.split('-');
  const date = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]) + days);
  return dateKeyOfParts(date.getFullYear(), date.getMonth() + 1, date.getDate());
}

function dayBeforeKey(key: string): string {
  return addDaysToKey(key, -1);
}

function inferYearForMonth(month: number, firstYear: number): number {
  return month >= 8 ? firstYear : firstYear + 1;
}

function dateKeyFromRef(ref: DateRef, firstYear: number): string {
  return dateKeyOfParts(inferYearForMonth(ref.month, firstYear), ref.month, ref.day);
}

function firstMondayOfSeptember(year: number): string {
  const first = new Date(year, 8, 1);
  const offset = (8 - first.getDay()) % 7;
  return dateKeyOfParts(year, 9, 1 + offset);
}

function extractDateRefs(text: string): DateRef[] {
  const flat = text.replace(/\s+/g, '');
  const refs: DateRef[] = [];
  const matcher = /(?:(\d{1,2})月)?(\d{1,2})日/g;
  let lastMonth = 0;
  let match = matcher.exec(flat);
  while (match !== null) {
    if (match[1]) {
      lastMonth = Number(match[1]);
    }
    if (lastMonth > 0) {
      refs.push({ month: lastMonth, day: Number(match[2]) });
    }
    match = matcher.exec(flat);
  }
  return refs;
}

function extractCalendarNotes(raw: string): string[] {
  const flat = raw.replace(/\s+/g, '');
  const index = flat.indexOf('说明');
  if (index < 0) {
    return [];
  }
  const tail = flat.substring(index).replace(/^说明[:：]?/, '');
  const parts = tail.split(/\d+\./);
  const notes: string[] = [];
  for (let i = 1; i < parts.length; i++) {
    const note = parts[i].trim();
    if (note.length > 0) {
      notes.push(note);
    }
  }
  return notes;
}

function contentHasDayNumber(content: string, day: number): boolean {
  const matcher = /\d+/g;
  let match = matcher.exec(content);
  while (match !== null) {
    const value = Number(match[0]);
    if (value === day) {
      return true;
    }
    match = matcher.exec(content);
  }
  return false;
}

function findTableEventLabel(content: string): string {
  for (let i = 0; i < TABLE_EVENT_LABELS.length; i++) {
    if (content.includes(TABLE_EVENT_LABELS[i])) {
      return TABLE_EVENT_LABELS[i];
    }
  }
  return '';
}

function isHolidayLabel(label: string): boolean {
  return HOLIDAY_EVENT_LABELS.indexOf(label) >= 0;
}

function parseSchoolCalendarPage(raw: string): ParsedSchoolPage | null {
  const flat = raw.replace(/\s+/g, '');
  const titleMatch = flat.match(/(\d{4})[-—–](\d{4})学年第([一二])学期校历/);
  if (!titleMatch) {
    return null;
  }
  const firstYear = Number(titleMatch[1]);
  const secondYear = Number(titleMatch[2]);
  const semester = titleMatch[3] === '一' ? 1 : 2;
  const notes = extractCalendarNotes(raw);

  let mainNote = '';
  let mainDates: DateRef[] = [];
  for (let i = 0; i < notes.length; i++) {
    const note = notes[i];
    if (note.includes('正式上课') && note.includes('报到')) {
      const dates = extractDateRefs(note);
      if (dates.length >= 2 && dates.length <= 4 && dates.length > mainDates.length) {
        mainNote = note;
        mainDates = dates;
      }
    }
  }
  if (mainDates.length < 2) {
    return null;
  }

  const classStart = dateKeyFromRef(mainDates[mainDates.length - 1], firstYear);
  const registrationStart = dateKeyFromRef(mainDates[0], firstYear);
  const registrationEnd = dateKeyFromRef(mainDates[mainDates.length - 2], firstYear);

  let vacationStart = '';
  let vacationLabel = '';
  let vacationNote = '';
  for (let i = 0; i < notes.length; i++) {
    const note = notes[i];
    if (note.includes('开始放') && (note.includes('寒假') || note.includes('暑假'))) {
      const dates = extractDateRefs(note);
      if (dates.length > 0) {
        vacationStart = dateKeyFromRef(dates[0], firstYear);
        vacationLabel = note.includes('寒假') ? '寒假' : '暑假';
        vacationNote = note;
        break;
      }
    }
  }

  const lines = raw.split(/\r?\n/);
  const weekRows: string[] = [];
  let started = false;
  let haveCurrent = false;
  let currentContent = '';
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trim();
    if (line.length === 0) {
      continue;
    }
    if (line.startsWith('说明')) {
      break;
    }
    const withoutMonthPrefix = line.replace(/^\d{1,2}\s*月\s*/, '');
    let weekLabel = '';
    let remainder = '';
    for (let j = 0; j < WEEK_LABELS.length; j++) {
      const label = WEEK_LABELS[j];
      if (withoutMonthPrefix.startsWith(label + ' ')) {
        weekLabel = label;
        remainder = withoutMonthPrefix.substring(label.length).trim();
        break;
      }
    }
    if (weekLabel.length > 0) {
      if (haveCurrent) {
        weekRows.push(currentContent);
      }
      currentContent = remainder;
      haveCurrent = true;
      started = true;
      continue;
    }
    if (!started) {
      continue;
    }
    if (/^\d{1,2}\s*月$/.test(line)) {
      continue;
    }
    if (line.startsWith('周次') || line.startsWith('月份') ||
      line.startsWith('南京') || line.includes('学年')) {
      continue;
    }
    if (haveCurrent) {
      currentContent = currentContent + ' ' + line;
    }
  }
  if (haveCurrent) {
    weekRows.push(currentContent);
  }
  if (weekRows.length === 0) {
    return null;
  }

  const events: SchoolEvent[] = [];
  const idBase = 'auto-' + firstYear + '-' + semester + '-';

  for (let weekIndex = 0; weekIndex < weekRows.length; weekIndex++) {
    const content = weekRows[weekIndex];
    const missingDates: string[] = [];
    for (let dayIndex = 0; dayIndex < 7; dayIndex++) {
      const dateKey = addDaysToKey(classStart, weekIndex * 7 + dayIndex);
      const dayNumber = dateFromKey(dateKey).getDate();
      if (!contentHasDayNumber(content, dayNumber)) {
        missingDates.push(dateKey);
      }
    }
    if (missingDates.length === 0) {
      continue;
    }
    const tableLabel = findTableEventLabel(content);
    if (tableLabel.length === 0 || tableLabel === '寒假' || tableLabel === '暑假') {
      continue;
    }
    const title = tableLabel === '运动会' ? '校运动会' : tableLabel;
    const kind = isHolidayLabel(tableLabel) ? '假期' : '活动';
    events.push({
      id: idBase + 'table-' + weekIndex + '-' + tableLabel,
      date: missingDates[0],
      endDate: missingDates[missingDates.length - 1],
      title: title,
      kind: kind,
      note: kind === '假期' ? '具体假期安排以学校通知为准。' : '校历标注。'
    });
  }

  for (let i = 0; i < notes.length; i++) {
    const note = notes[i];
    if (note.includes('新生') && note.includes('报到') && !note.includes('除新生外')) {
      const gradeMatch = note.match(/(\d{4})级/);
      const dates = extractDateRefs(note);
      if (gradeMatch && dates.length > 0) {
        let title = gradeMatch[1] + '级';
        if (note.includes('专转本')) {
          title = title + '“专转本”';
        }
        title = title + '新生报到';
        const date = dateKeyFromRef(dates[0], firstYear);
        events.push({
          id: idBase + 'note-newstudent-' + i,
          date: date,
          endDate: date,
          title: title,
          kind: '新生',
          note: note
        });
      }
    }
    if (note.includes('为') && note.includes('日') &&
      !note.includes('报到') && !note.includes('开始放')) {
      const eventMatch = note.match(/(\d{1,2})月(\d{1,2})日为([^。]+)/);
      if (eventMatch) {
        const date = dateKeyOfParts(inferYearForMonth(Number(eventMatch[1]), firstYear),
          Number(eventMatch[1]), Number(eventMatch[2]));
        events.push({
          id: idBase + 'note-event-' + i,
          date: date,
          endDate: date,
          title: eventMatch[3],
          kind: '活动',
          note: note
        });
      }
    }
  }

  const termName = firstYear + '-' + secondYear + '学年' +
    (semester === 1 ? '第一学期' : '第二学期');
  const calendarTitle = firstYear + '-' + secondYear + '学年校历';
  const accountTitle = semester === 1 ? '在校生报到' : '第二学期学生报到';
  events.push({
    id: idBase + 'registration',
    date: registrationStart,
    endDate: registrationEnd,
    title: accountTitle,
    kind: '开学',
    note: mainNote
  });
  events.push({
    id: idBase + 'first-class',
    date: classStart,
    endDate: classStart,
    title: termName.substring(termName.indexOf('学年') + 2) + '正式上课',
    kind: '开学',
    note: mainNote
  });

  return {
    semester: semester,
    firstYear: firstYear,
    secondYear: secondYear,
    calendarTitle: calendarTitle,
    termName: termName,
    classStart: classStart,
    registrationStart: registrationStart,
    registrationEnd: registrationEnd,
    vacationStart: vacationStart,
    vacationLabel: vacationLabel,
    vacationNote: vacationNote,
    weekCount: weekRows.length,
    openings: [{
      label: semester === 1 ? '第一学期报到' : '第二学期报到',
      start: registrationStart,
      end: registrationEnd
    }],
    events: events
  };
}

function buildSchoolCalendarData(pagesInput: ParsedSchoolPage[], pdfUrl: string, now: number): SchoolCalendarData | null {
  if (pagesInput.length === 0) {
    return null;
  }
  const pages = pagesInput.slice();
  pages.sort((a: ParsedSchoolPage, b: ParsedSchoolPage) => a.semester - b.semester);
  const primary = pages[0];
  const terms: SchoolTerm[] = [];
  const openings: SchoolVacation[] = [];
  const vacations: SchoolVacation[] = [];
  const events: SchoolEvent[] = [];

  for (let i = 0; i < pages.length; i++) {
    const page = pages[i];
    const fallbackEnd = addDaysToKey(page.classStart, page.weekCount * 7 - 3);
    const termEnd = page.vacationStart.length > 0 ? dayBeforeKey(page.vacationStart) : fallbackEnd;
    terms.push({
      id: page.firstYear + '-' + page.secondYear + '-' + page.semester,
      name: page.termName,
      start: page.classStart,
      end: termEnd,
      weekCount: page.weekCount
    });
    for (let j = 0; j < page.openings.length; j++) {
      openings.push(page.openings[j]);
    }
    for (let j = 0; j < page.events.length; j++) {
      events.push(page.events[j]);
    }
    if (page.vacationStart.length > 0) {
      let vacationEnd = page.vacationStart;
      if (page.vacationLabel === '寒假') {
        for (let j = 0; j < pages.length; j++) {
          if (pages[j].semester === 2 && pages[j].registrationStart.length > 0) {
            vacationEnd = dayBeforeKey(pages[j].registrationStart);
            break;
          }
        }
      } else if (page.vacationLabel === '暑假') {
        const year = Number(page.vacationStart.substring(0, 4));
        vacationEnd = dayBeforeKey(firstMondayOfSeptember(year));
      }
      vacations.push({
        label: page.vacationLabel,
        start: page.vacationStart,
        end: vacationEnd
      });
      events.push({
        id: 'auto-' + page.firstYear + '-' + page.semester + '-vacation',
        date: page.vacationStart,
        endDate: vacationEnd,
        title: page.vacationLabel,
        kind: '假期',
        note: page.vacationNote
      });
    }
  }

  const seen: string[] = [];
  const uniqueEvents: SchoolEvent[] = [];
  for (let i = 0; i < events.length; i++) {
    const event = events[i];
    const key = event.title + '|' + event.date + '|' + event.endDate;
    if (seen.indexOf(key) >= 0) {
      continue;
    }
    seen.push(key);
    uniqueEvents.push(event);
  }
  uniqueEvents.sort((a: SchoolEvent, b: SchoolEvent) => {
    if (a.date !== b.date) {
      return a.date < b.date ? -1 : 1;
    }
    if (a.endDate !== b.endDate) {
      return a.endDate < b.endDate ? -1 : 1;
    }
    return a.title < b.title ? -1 : (a.title > b.title ? 1 : 0);
  });

  return {
    title: primary.calendarTitle,
    terms: terms,
    openings: openings,
    vacations: vacations,
    events: uniqueEvents,
    sourcePdfUrl: pdfUrl,
    fetchedAt: now,
    fetchedLabel: formatFetchedLabel(now),
    pageCheckedAt: now
  };
}

function formatFetchedLabel(timestamp: number): string {
  const date = new Date(timestamp);
  return dateKeyOfParts(date.getFullYear(), date.getMonth() + 1, date.getDate()) + ' ' +
    pad2(date.getHours()) + ':' + pad2(date.getMinutes());
}

function applySchoolCalendarData(data: SchoolCalendarData): void {
  activeSchoolCalendar = data;
  schoolCalendarVersionCounter += 1;
  AppStorage.setOrCreate(SCHOOL_CALENDAR_VERSION_KEY, schoolCalendarVersionCounter);
}

function schoolCalendarCachePath(context: common.UIAbilityContext): string {
  return context.filesDir + '/' + CACHE_FILE_NAME;
}

function readSchoolCalendarCache(context: common.UIAbilityContext): SchoolCalendarData | null {
  const path = schoolCalendarCachePath(context);
  try {
    if (!fileIo.accessSync(path)) {
      return null;
    }
    const text = fileIo.readTextSync(path);
    const data = JSON.parse(text) as SchoolCalendarData;
    if (!data || !data.terms || data.terms.length === 0 || !data.events) {
      return null;
    }
    if (typeof data.pageCheckedAt !== 'number') {
      data.pageCheckedAt = data.fetchedAt > 0 ? data.fetchedAt : 0;
    }
    return data;
  } catch (error) {
    hilog.error(0x0000, 'CampusSchoolCalendar', 'read cache failed: %{public}s',
      (error as Error).message || String(error));
    return null;
  }
}

function writeSchoolCalendarCache(context: common.UIAbilityContext, data: SchoolCalendarData): void {
  const path = schoolCalendarCachePath(context);
  try {
    const file = fileIo.openSync(path,
      fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
    fileIo.writeSync(file.fd, JSON.stringify(data));
    fileIo.closeSync(file);
  } catch (error) {
    hilog.error(0x0000, 'CampusSchoolCalendar', 'write cache failed: %{public}s',
      (error as Error).message || String(error));
  }
}

async function fetchSchoolCalendarPageRef(): Promise<SchoolCalendarPageRef | null> {
  const httpRequest = http.createHttp();
  try {
    const response = await httpRequest.request(SCHOOL_CALENDAR_PAGE_URL, {
      method: http.RequestMethod.GET,
      expectDataType: http.HttpDataType.STRING,
      header: { 'User-Agent': PORTAL_UA },
      connectTimeout: 10000,
      readTimeout: 15000
    });
    if (response.responseCode !== 200) {
      throw new Error('HTTP ' + response.responseCode);
    }
    const html = response.result as string;
    const match = html.match(/pdfsrc="([^"]+\.pdf)"/);
    if (!match || match.length < 2) {
      throw new Error('pdf link not found');
    }
    let pdfUrl = match[1];
    if (pdfUrl.startsWith('//')) {
      pdfUrl = 'https:' + pdfUrl;
    } else if (pdfUrl.startsWith('/')) {
      pdfUrl = 'https://www.njxzc.edu.cn' + pdfUrl;
    } else if (!pdfUrl.startsWith('http')) {
      pdfUrl = 'https://www.njxzc.edu.cn/' + pdfUrl;
    }
    return { pdfUrl: pdfUrl };
  } catch (error) {
    hilog.error(0x0000, 'CampusSchoolCalendar', 'page fetch failed: %{public}s',
      (error as Error).message || String(error));
    return null;
  } finally {
    httpRequest.destroy();
  }
}

async function fetchAndExtractSchoolPdf(context: common.UIAbilityContext, pdfUrl: string): Promise<string[]> {
  const httpRequest = http.createHttp();
  let arrayBuffer: ArrayBuffer;
  try {
    const response = await httpRequest.request(pdfUrl, {
      method: http.RequestMethod.GET,
      expectDataType: http.HttpDataType.ARRAY_BUFFER,
      connectTimeout: 10000,
      readTimeout: 20000
    });
    if (response.responseCode !== 200) {
      throw new Error('PDF HTTP ' + response.responseCode);
    }
    arrayBuffer = response.result as ArrayBuffer;
    if (!arrayBuffer || arrayBuffer.byteLength === 0) {
      throw new Error('empty PDF');
    }
  } finally {
    httpRequest.destroy();
  }

  const path = context.cacheDir + '/' + CACHE_PDF_NAME;
  const file = fileIo.openSync(path,
    fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
  fileIo.writeSync(file.fd, arrayBuffer);
  fileIo.closeSync(file);

  const document = new pdfService.PdfDocument();
  const pages: string[] = [];
  try {
    const parseResult = document.loadDocument(path);
    if (parseResult !== pdfService.ParseResult.PARSE_SUCCESS) {
      throw new Error('PDF parse result ' + parseResult);
    }
    const pageCount = document.getPageCount();
    for (let pageIndex = 0; pageIndex < pageCount; pageIndex++) {
      const page = document.getPage(pageIndex);
      try {
        if (typeof page.getTextContent !== 'function') {
          throw new Error('PDF text extraction is not supported on this device');
        }
        const raw = page.getTextContent();
        if (raw && raw.length > 0) {
          pages.push(raw);
        }
      } finally {
        page.release();
      }
    }
  } finally {
    try {
      document.releaseDocument();
    } catch (error) {}
    try {
      fileIo.unlinkSync(path);
    } catch (error) {}
  }
  return pages;
}

export async function initializeSchoolCalendar(context: common.UIAbilityContext,
  force: boolean = false): Promise<void> {
  if (schoolCalendarTaskRunning) {
    return;
  }
  schoolCalendarTaskRunning = true;
  try {
    const cached = readSchoolCalendarCache(context);
    if (cached) {
      applySchoolCalendarData(cached);
    }
    const now = Date.now();
    const needsPageCheck = !cached || force ||
      now - cached.pageCheckedAt > PAGE_CHECK_INTERVAL_MS;
    if (!needsPageCheck) {
      return;
    }
    const pageRef = await fetchSchoolCalendarPageRef();
    if (!pageRef) {
      return;
    }
    if (cached && pageRef.pdfUrl === cached.sourcePdfUrl) {
      cached.pageCheckedAt = now;
      writeSchoolCalendarCache(context, cached);
      return;
    }
    const rawPages = await fetchAndExtractSchoolPdf(context, pageRef.pdfUrl);
    const parsedPages: ParsedSchoolPage[] = [];
    for (let i = 0; i < rawPages.length; i++) {
      const parsed = parseSchoolCalendarPage(rawPages[i]);
      if (parsed) {
        parsedPages.push(parsed);
      }
    }
    const data = buildSchoolCalendarData(parsedPages, pageRef.pdfUrl, now);
    if (!data) {
      throw new Error('no calendar pages parsed');
    }
    applySchoolCalendarData(data);
    writeSchoolCalendarCache(context, data);
    hilog.info(0x0000, 'CampusSchoolCalendar',
      'updated: %{public}d terms, %{public}d events, %{public}s',
      data.terms.length, data.events.length, data.title);
  } catch (error) {
    hilog.error(0x0000, 'CampusSchoolCalendar', 'refresh failed: %{public}s',
      (error as Error).message || String(error));
  } finally {
    schoolCalendarTaskRunning = false;
  }
}

export async function refreshSchoolCalendar(context: common.UIAbilityContext,
  force: boolean = true): Promise<void> {
  await initializeSchoolCalendar(context, force);
}
