import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

/**
 * 日历页的“重要事件”数据：用户自己添加的标题、日期、颜色和备注。
 * 只保存在应用私有目录，不上传。
 */
export interface ImportantEventColor {
  value: string;
  name: string;
}

export interface ImportantEvent {
  id: string;
  title: string;
  date: string;
  color: string;
  note: string;
  createdAt: number;
}

export const IMPORTANT_EVENT_COLORS: ImportantEventColor[] = [
  { value: '#0B57D0', name: '蓝色' },
  { value: '#12B76A', name: '绿色' },
  { value: '#F79009', name: '橙色' },
  { value: '#F04438', name: '红色' },
  { value: '#7A5AF8', name: '紫色' },
  { value: '#06AED4', name: '青色' }
];

export const IMPORTANT_EVENT_MAX_TITLE: number = 40;
export const IMPORTANT_EVENT_MAX_NOTE: number = 200;

const FILE_NAME: string = 'important_events.json';

let storePath: string = '';
let initialized: boolean = false;
let events: ImportantEvent[] = [];
let sequence: number = 0;

function validColor(value: string): boolean {
  for (let i = 0; i < IMPORTANT_EVENT_COLORS.length; i++) {
    if (IMPORTANT_EVENT_COLORS[i].value === value) {
      return true;
    }
  }
  return false;
}

function sanitize(raw: ImportantEvent): ImportantEvent | null {
  if (!raw || !raw.id || !raw.title || !raw.date) {
    return null;
  }
  const title = String(raw.title).trim();
  if (title.length === 0) {
    return null;
  }
  let note = raw.note ? String(raw.note) : '';
  if (note.length > IMPORTANT_EVENT_MAX_NOTE) {
    note = note.substring(0, IMPORTANT_EVENT_MAX_NOTE);
  }
  return {
    id: String(raw.id),
    title: title.length > IMPORTANT_EVENT_MAX_TITLE ? title.substring(0, IMPORTANT_EVENT_MAX_TITLE) : title,
    date: String(raw.date),
    color: validColor(String(raw.color)) ? String(raw.color) : IMPORTANT_EVENT_COLORS[0].value,
    note: note,
    createdAt: Number(raw.createdAt) || Date.now()
  };
}

export function initializeImportantEventStore(context: common.UIAbilityContext): void {
  if (initialized) {
    return;
  }
  storePath = context.filesDir + '/' + FILE_NAME;
  initialized = true;
  try {
    if (!fileIo.accessSync(storePath)) {
      return;
    }
    const text = fileIo.readTextSync(storePath);
    const parsed = JSON.parse(text) as ImportantEvent[];
    if (Array.isArray(parsed)) {
      for (let i = 0; i < parsed.length; i++) {
        const item = sanitize(parsed[i]);
        if (item) {
          events.push(item);
        }
      }
    }
  } catch (error) {
    hilog.error(0x0000, 'CampusImportantEvents', 'read important events failed: %{public}s',
      (error as Error).message || String(error));
  }
}

export function getImportantEvents(): ImportantEvent[] {
  return events.slice();
}

function persist(): void {
  if (storePath.length === 0) {
    return;
  }
  try {
    const file = fileIo.openSync(storePath,
      fileIo.OpenMode.CREATE | fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
    fileIo.writeSync(file.fd, JSON.stringify(events));
    fileIo.closeSync(file);
  } catch (error) {
    hilog.error(0x0000, 'CampusImportantEvents', 'write important events failed: %{public}s',
      (error as Error).message || String(error));
  }
}

function newId(): string {
  sequence += 1;
  return 'evt-' + Date.now() + '-' + sequence;
}

export function addImportantEvent(title: string, date: string, color: string, note: string): ImportantEvent {
  const trimmedTitle = title.trim();
  const item: ImportantEvent = {
    id: newId(),
    title: trimmedTitle.length > IMPORTANT_EVENT_MAX_TITLE
      ? trimmedTitle.substring(0, IMPORTANT_EVENT_MAX_TITLE) : trimmedTitle,
    date: date,
    color: validColor(color) ? color : IMPORTANT_EVENT_COLORS[0].value,
    note: note.length > IMPORTANT_EVENT_MAX_NOTE ? note.substring(0, IMPORTANT_EVENT_MAX_NOTE) : note,
    createdAt: Date.now()
  };
  events.push(item);
  persist();
  return item;
}

export function updateImportantEvent(id: string, title: string, date: string, color: string, note: string): void {
  for (let i = 0; i < events.length; i++) {
    if (events[i].id === id) {
      events[i].title = title.trim();
      events[i].date = date;
      events[i].color = validColor(color) ? color : IMPORTANT_EVENT_COLORS[0].value;
      events[i].note = note.length > IMPORTANT_EVENT_MAX_NOTE
        ? note.substring(0, IMPORTANT_EVENT_MAX_NOTE) : note;
      persist();
      return;
    }
  }
}

export function deleteImportantEvent(id: string): void {
  const kept: ImportantEvent[] = [];
  let changed = false;
  for (let i = 0; i < events.length; i++) {
    if (events[i].id === id) {
      changed = true;
    } else {
      kept.push(events[i]);
    }
  }
  if (changed) {
    events = kept;
    persist();
  }
}
