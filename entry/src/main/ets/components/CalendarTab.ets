import { common } from '@kit.AbilityKit';
import { CalendarPayload, ExamItem, refreshCalendarData } from '../common/CalendarStore';
import {
  SchoolEvent,
  getSchoolCalendarTitle,
  getSchoolCalendarUpdatedLabel,
  initializeSchoolCalendar,
  refreshSchoolCalendar,
  schoolDaySummary,
  schoolEventsForDate
} from '../common/SchoolCalendarStore';
import {
  ImportantEvent,
  ImportantEventColor,
  IMPORTANT_EVENT_COLORS,
  IMPORTANT_EVENT_MAX_NOTE,
  IMPORTANT_EVENT_MAX_TITLE,
  addImportantEvent,
  deleteImportantEvent,
  getImportantEvents,
  initializeImportantEventStore,
  updateImportantEvent
} from '../common/ImportantEventStore';

interface CalendarCell {
  day: number;
  dateKey: string;
  examCount: number;
  schoolEventCount: number;
  customColors: string[];
  isToday: boolean;
  isSelected: boolean;
}

interface ImportantItem {
  kind: string;
  id: string;
  date: string;
  title: string;
  note: string;
  color: string;
  sortTime: string;
  createdAt: number;
  exam: ExamItem | null;
  custom: ImportantEvent | null;
}

interface CalendarWeek {
  cells: CalendarCell[];
}

function keyOfDate(date: Date): string {
  const year = date.getFullYear();
  const month = date.getMonth() + 1;
  const day = date.getDate();
  return year + '-' + (month < 10 ? '0' + month : '' + month) + '-' + (day < 10 ? '0' + day : '' + day);
}

function parseKeyDate(key: string): Date {
  const parts = key.split('-');
  return new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
}

function labelOfKey(key: string): string {
  const date = parseKeyDate(key);
  return (date.getMonth() + 1) + '月' + date.getDate() + '日';
}

function weekdayOfDate(date: Date): string {
  const names: string[] = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
  return names[date.getDay()];
}

function fullLabelOfKey(key: string): string {
  const date = parseKeyDate(key);
  return date.getFullYear() + '年' + (date.getMonth() + 1) + '月' + date.getDate() + '日';
}

function importantColorName(value: string): string {
  for (let i = 0; i < IMPORTANT_EVENT_COLORS.length; i++) {
    if (IMPORTANT_EVENT_COLORS[i].value === value) {
      return IMPORTANT_EVENT_COLORS[i].name;
    }
  }
  return '';
}

function examNoteOf(exam: ExamItem): string {
  return exam.dateLabel + ' · ' + exam.timeLabel + ' · ' + (exam.room.length > 0 ? exam.room : '地点待定') +
    (exam.seat.length > 0 ? ' · 座位 ' + exam.seat : '');
}

function customNoteOf(event: ImportantEvent): string {
  const note = event.note.trim();
  return labelOfKey(event.date) + (note.length > 0 ? ' · ' + note : '');
}

@Component
struct SwipeImportantEventRow {
  @Prop eventId: string = '';
  @Prop eventTitle: string = '';
  @Prop eventNote: string = '';
  @Prop eventColor: string = '';
  @StorageLink('calendarSwipedEventId') @Watch('onOpenedChanged') openedId: string = '';
  onEdit: () => void = () => {};
  onDelete: () => void = () => {};
  @State reveal: number = 0;
  private startReveal: number = 0;

  onOpenedChanged(): void {
    if (this.openedId !== this.eventId) {
      this.reveal = 0;
    }
  }

  private openRow(): void {
    this.openedId = this.eventId;
    this.reveal = 76;
  }

  private closeRow(): void {
    this.openedId = '';
    this.reveal = 0;
  }

  build() {
    Stack({ alignContent: Alignment.End }) {
      Row({ space: 10 }) {
        Row()
          .width(8)
          .height(8)
          .borderRadius(4)
          .backgroundColor(this.eventColor)
          .margin({ top: 6 })
        Column({ space: 3 }) {
          Text(this.eventTitle)
            .fontSize(14.5)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.eventNote)
            .fontSize(11.5)
            .fontColor('#6B7280')
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height(56)
      .padding({ top: 8, bottom: 8 })
      .backgroundColor('#FFFFFF')
      .gesture(
        GestureGroup(
          GestureMode.Exclusive,
          TapGesture().onAction((event: GestureEvent) => {
            if (this.reveal !== 0) {
              this.closeRow();
            } else {
              this.onEdit();
            }
          }),
          PanGesture({ direction: PanDirection.Horizontal, distance: 5 })
            .onActionStart((event: GestureEvent) => {
              this.startReveal = this.reveal;
            })
            .onActionUpdate((event: GestureEvent) => {
              let next = this.startReveal - event.offsetX;
              if (next < 0) {
                next = 0;
              }
              if (next > 76) {
                next = 76;
              }
              this.reveal = next;
            })
            .onActionEnd((event: GestureEvent) => {
              if (this.reveal >= 38) {
                this.openRow();
              } else {
                this.closeRow();
              }
            })
            .onActionCancel(() => {
              this.closeRow();
            })
        )
      )

      Row() {
        Text('删除')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
      .width(76)
      .height(56)
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#E5484D')
      .borderRadius({ topLeft: 10, bottomLeft: 10 })
      .translate({ x: 76 - this.reveal })
      .onClick(() => {
        this.onDelete();
      })
    }
    .width('100%')
    .clip(true)
  }
}

@Component
export struct CalendarTab {
  @StorageProp('calendarLoading') calendarLoading: boolean = false;
  @StorageProp('calendarError') calendarError: string = '';
  @StorageProp('calendarDataJson') @Watch('onCalendarDataChanged') calendarDataJson: string = '';
  @StorageProp('schoolCalendarVersion') @Watch('onSchoolCalendarChanged') schoolCalendarVersion: number = 0;
  @Prop @Watch('onResetRequested') resetTick: number = 0;
  onOpenPortal: () => void = () => {};
  onOpenSchoolCalendar: () => void = () => {};

  @State calendarYear: number = new Date().getFullYear();
  @State calendarMonth: number = new Date().getMonth() + 1;
  @State selectedDate: string = keyOfDate(new Date());
  @State weekRows: CalendarWeek[] = [];
  @State dayExams: ExamItem[] = [];
  @State dayCustomEvents: ImportantEvent[] = [];
  @State importantEvents: ImportantEvent[] = [];
  @State importantPreview: ImportantItem[] = [];
  @State allImportant: ImportantItem[] = [];
  @State importantTotal: number = 0;
  @State semesterName: string = '';
  @State fetchedLabel: string = '';
  @State selectedTitle: string = '';
  @State selectedWeekday: string = '';
  @State calendarVersion: number = 0;
  @State hasData: boolean = true;
  @State schoolDayTermName: string = '';
  @State schoolDayBadge: string = '';
  @State schoolDayRange: string = '';
  @State schoolDayNote: string = '';
  @State schoolDayEvents: SchoolEvent[] = [];
  @State schoolCalendarUpdatedLabel: string = '内置数据';
  @StorageLink('calendarShowAllEvents') showAllEvents: boolean = false;
  @StorageLink('calendarEditorVisible') editorVisible: boolean = false;
  @StorageLink('calendarSwipedEventId') swipedEventId: string = '';
  @State editorEditingId: string = '';
  @State editorTitle: string = '';
  @State editorDate: string = keyOfDate(new Date());
  @State editorColor: string = IMPORTANT_EVENT_COLORS[0].value;
  @State editorNote: string = '';
  @State editorError: string = '';
  @State editorTitleFocused: boolean = false;
  @State editorNoteFocused: boolean = false;
  private exams: ExamItem[] = [];
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    initializeImportantEventStore(getContext(this) as common.UIAbilityContext);
    this.importantEvents = getImportantEvents();
    this.rebuildCalendar();
    if (this.calendarDataJson.length > 0) {
      this.onCalendarDataChanged();
    }
    initializeSchoolCalendar(getContext(this) as common.UIAbilityContext).catch(() => {});
  }

  onSchoolCalendarChanged(): void {
    this.rebuildCalendar();
  }

  onCalendarDataChanged(): void {
    if (this.calendarDataJson.length === 0) {
      return;
    }
    try {
      const payload = JSON.parse(this.calendarDataJson) as CalendarPayload;
      this.exams = payload.exams || [];
      this.semesterName = payload.semesterName || '';
      this.fetchedLabel = payload.fetchedLabel || '';
      this.hasData = true;
      this.rebuildCalendar();
    } catch (error) {
      // 考试接口失败时仍然保留校历和月历显示，不能把整个日历页隐藏掉。
      this.hasData = true;
    }
  }

  private examCountForDate(date: string): number {
    let count = 0;
    for (let i = 0; i < this.exams.length; i++) {
      if (this.exams[i].date === date) {
        count++;
      }
    }
    return count;
  }

  private schoolEventCountForDate(date: string): number {
    return schoolEventsForDate(date).length;
  }

  private customColorsForDate(date: string): string[] {
    const colors: string[] = [];
    for (let i = 0; i < this.importantEvents.length; i++) {
      const event = this.importantEvents[i];
      if (event.date === date && colors.indexOf(event.color) < 0) {
        colors.push(event.color);
        if (colors.length >= 2) {
          break;
        }
      }
    }
    return colors;
  }

  private compareImportant(a: ImportantItem, b: ImportantItem): number {
    if (a.date !== b.date) {
      return a.date < b.date ? -1 : 1;
    }
    if (a.kind !== b.kind) {
      return a.kind === 'exam' ? -1 : 1;
    }
    if (a.kind === 'exam') {
      if (a.sortTime !== b.sortTime) {
        return a.sortTime < b.sortTime ? -1 : 1;
      }
    } else if (a.createdAt !== b.createdAt) {
      return a.createdAt - b.createdAt;
    }
    if (a.id === b.id) {
      return 0;
    }
    return a.id < b.id ? -1 : 1;
  }

  private buildImportantItems(): ImportantItem[] {
    const items: ImportantItem[] = [];
    for (let i = 0; i < this.exams.length; i++) {
      const exam = this.exams[i];
      items.push({
        kind: 'exam',
        id: exam.id,
        date: exam.date,
        title: exam.course.length > 0 ? exam.course : '考试',
        note: examNoteOf(exam),
        color: '#F59E0B',
        sortTime: exam.timeLabel,
        createdAt: 0,
        exam: exam,
        custom: null
      });
    }
    for (let i = 0; i < this.importantEvents.length; i++) {
      const event = this.importantEvents[i];
      items.push({
        kind: 'custom',
        id: event.id,
        date: event.date,
        title: event.title,
        note: customNoteOf(event),
        color: event.color,
        sortTime: '',
        createdAt: event.createdAt,
        exam: null,
        custom: event
      });
    }
    items.sort((a: ImportantItem, b: ImportantItem) => {
      return this.compareImportant(a, b);
    });
    return items;
  }

  private buildWeeks(year: number, month: number): CalendarWeek[] {
    const result: CalendarWeek[] = [];
    const firstDay = new Date(year, month - 1, 1);
    const offset = (firstDay.getDay() + 6) % 7;
    const daysInMonth = new Date(year, month, 0).getDate();
    const today = keyOfDate(new Date());
    for (let rowIndex = 0; rowIndex < 6; rowIndex++) {
      const cells: CalendarCell[] = [];
      for (let col = 0; col < 7; col++) {
        const day = rowIndex * 7 + col - offset + 1;
        if (day < 1 || day > daysInMonth) {
          cells.push({
            day: 0,
            dateKey: '',
            examCount: 0,
            schoolEventCount: 0,
            customColors: [],
            isToday: false,
            isSelected: false
          });
        } else {
          const date = new Date(year, month - 1, day);
          const dateKey = keyOfDate(date);
          cells.push({
            day: day,
            dateKey: dateKey,
            examCount: this.examCountForDate(dateKey),
            schoolEventCount: this.schoolEventCountForDate(dateKey),
            customColors: this.customColorsForDate(dateKey),
            isToday: dateKey === today,
            isSelected: dateKey === this.selectedDate
          });
        }
      }
      result.push({ cells: cells });
    }
    while (result.length > 5) {
      const last = result[result.length - 1];
      let hasDay = false;
      for (let i = 0; i < last.cells.length; i++) {
        if (last.cells[i].day > 0) {
          hasDay = true;
        }
      }
      if (!hasDay) {
        result.pop();
      } else {
        break;
      }
    }
    return result;
  }

  private rebuildCalendar(): void {
    this.swipedEventId = '';
    const selected = parseKeyDate(this.selectedDate);
    this.selectedTitle = labelOfKey(this.selectedDate);
    this.selectedWeekday = weekdayOfDate(selected);
    this.dayExams = [];
    for (let i = 0; i < this.exams.length; i++) {
      if (this.exams[i].date === this.selectedDate) {
        this.dayExams.push(this.exams[i]);
      }
    }
    const dayCustom: ImportantEvent[] = [];
    for (let i = 0; i < this.importantEvents.length; i++) {
      if (this.importantEvents[i].date === this.selectedDate) {
        dayCustom.push(this.importantEvents[i]);
      }
    }
    dayCustom.sort((a: ImportantEvent, b: ImportantEvent) => {
      return a.createdAt - b.createdAt;
    });
    this.dayCustomEvents = dayCustom;
    const items = this.buildImportantItems();
    this.allImportant = items;
    this.importantTotal = items.length;
    const today = keyOfDate(new Date());
    const upcoming: ImportantItem[] = [];
    for (let i = 0; i < items.length; i++) {
      if (items[i].date >= today) {
        upcoming.push(items[i]);
      }
    }
    this.importantPreview = upcoming.slice(0, 3);
    const summary = schoolDaySummary(this.selectedDate);
    this.schoolDayTermName = summary.termName;
    this.schoolDayBadge = summary.badge;
    this.schoolDayRange = summary.range;
    this.schoolDayNote = summary.note;
    this.schoolDayEvents = summary.events;
    this.schoolCalendarUpdatedLabel = getSchoolCalendarUpdatedLabel();
    this.weekRows = this.buildWeeks(this.calendarYear, this.calendarMonth);
    this.calendarVersion += 1;
  }

  private selectDate(dateKey: string): void {
    this.selectedDate = dateKey;
    this.rebuildCalendar();
  }

  private jumpToDate(dateKey: string): void {
    const date = parseKeyDate(dateKey);
    this.selectedDate = dateKey;
    this.calendarYear = date.getFullYear();
    this.calendarMonth = date.getMonth() + 1;
    this.rebuildCalendar();
  }

  private changeMonth(delta: number): void {
    let year = this.calendarYear;
    let month = this.calendarMonth + delta;
    if (month < 1) {
      month = 12;
      year -= 1;
    } else if (month > 12) {
      month = 1;
      year += 1;
    }
    const daysInMonth = new Date(year, month, 0).getDate();
    let day = Number(this.selectedDate.substring(8, 10));
    if (Number.isNaN(day) || day > daysInMonth) {
      day = 1;
    }
    this.calendarYear = year;
    this.calendarMonth = month;
    this.selectedDate = keyOfDate(new Date(year, month - 1, day));
    this.rebuildCalendar();
  }

  private goToday(): void {
    const today = new Date();
    this.calendarYear = today.getFullYear();
    this.calendarMonth = today.getMonth() + 1;
    this.selectedDate = keyOfDate(today);
    this.rebuildCalendar();
    this.scroller.scrollEdge(Edge.Top);
  }

  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    this.showAllEvents = false;
    this.editorVisible = false;
    this.swipedEventId = '';
    this.editorError = '';
    this.editorTitleFocused = false;
    this.editorNoteFocused = false;
    this.goToday();
    refreshCalendarData(true);
    initializeSchoolCalendar(getContext(this) as common.UIAbilityContext, false).catch(() => {});
  }

  private importFromStore(): void {
    this.importantEvents = getImportantEvents();
  }

  private openEditor(event: ImportantEvent | null): void {
    this.swipedEventId = '';
    this.editorError = '';
    this.editorTitleFocused = false;
    this.editorNoteFocused = false;
    if (event) {
      this.editorEditingId = event.id;
      this.editorTitle = event.title;
      this.editorDate = event.date;
      this.editorColor = event.color;
      this.editorNote = event.note;
    } else {
      this.editorEditingId = '';
      this.editorTitle = '';
      this.editorDate = this.selectedDate;
      this.editorColor = IMPORTANT_EVENT_COLORS[0].value;
      this.editorNote = '';
    }
    this.editorVisible = true;
  }

  private closeEditor(): void {
    this.editorVisible = false;
    this.editorError = '';
    this.editorTitleFocused = false;
    this.editorNoteFocused = false;
  }

  private pickEditorDate(): void {
    DatePickerDialog.show({
      start: new Date(2020, 0, 1),
      end: new Date(2035, 11, 31),
      selected: parseKeyDate(this.editorDate),
      onDateAccept: (value: Date) => {
        this.editorDate = keyOfDate(value);
      }
    });
  }

  private saveEditor(): void {
    const title = this.editorTitle.trim();
    if (title.length === 0) {
      this.editorError = '请填写事件标题';
      return;
    }
    const date = this.editorDate;
    if (this.editorEditingId.length > 0) {
      updateImportantEvent(this.editorEditingId, title, date, this.editorColor, this.editorNote);
    } else {
      addImportantEvent(title, date, this.editorColor, this.editorNote);
    }
    this.importFromStore();
    this.editorVisible = false;
    this.editorError = '';
    this.jumpToDate(date);
  }

  private deleteEditorEvent(): void {
    if (this.editorEditingId.length > 0) {
      deleteImportantEvent(this.editorEditingId);
    }
    this.importFromStore();
    this.closeEditor();
    this.rebuildCalendar();
  }

  private confirmDeleteEvent(event: ImportantEvent): void {
    AlertDialog.show({
      title: '删除重要事件',
      message: '确定删除“' + event.title + '”吗？',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
          this.swipedEventId = '';
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#D92D20',
        action: () => {
          deleteImportantEvent(event.id);
          this.swipedEventId = '';
          this.importFromStore();
          this.rebuildCalendar();
        }
      }
    });
  }

  private confirmDeleteEditor(): void {
    AlertDialog.show({
      title: '删除重要事件',
      message: '确定删除“' + this.editorTitle + '”吗？',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#D92D20',
        action: () => {
          this.deleteEditorEvent();
        }
      }
    });
  }

  @Builder
  dayCell(cell: CalendarCell) {
    Column() {
      if (cell.day > 0) {
        Text(String(cell.day))
          .fontSize(15)
          .fontWeight(cell.isSelected ? FontWeight.Bold : FontWeight.Regular)
          .fontColor(cell.isSelected ? '#FFFFFF' : '#1F2937')
          .width(28)
          .height(28)
          .textAlign(TextAlign.Center)
          .borderRadius(14)
          .backgroundColor(cell.isSelected ? '#0B57D0' : Color.Transparent)
          .border({ width: cell.isToday && !cell.isSelected ? 1 : 0, color: '#0B57D0' })
        Row({ space: 3 }) {
          if (cell.examCount > 0) {
            Row()
              .width(5)
              .height(5)
              .backgroundColor('#F59E0B')
              .borderRadius(3)
          }
          if (cell.schoolEventCount > 0) {
            Row()
              .width(5)
              .height(5)
              .backgroundColor('#16A34A')
              .borderRadius(3)
          }
          ForEach(cell.customColors, (color: string, index: number) => {
            Row()
              .width(5)
              .height(5)
              .backgroundColor(color)
              .borderRadius(3)
          }, (color: string, index: number) => 'custom-dot-' + color + '-' + index)
        }
        .height(8)
      }
    }
    .layoutWeight(1)
    .height(46)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (cell.day > 0) {
        this.selectDate(cell.dateKey);
      }
    })
  }

  @Builder
  examCard(exam: ExamItem) {
    Column({ space: 7 }) {
      Row({ space: 8 }) {
        Text('考试')
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor('#B45309')
          .backgroundColor('#FFF7E6')
          .borderRadius(999)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
        Text(exam.weekday)
          .fontSize(12)
          .fontColor('#6B7280')
        Blank()
        Text(exam.dateLabel)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
      }
      .width('100%')
      Text(exam.course)
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2937')
        .width('100%')
      Text(exam.timeLabel)
        .fontSize(13)
        .fontColor('#4B5563')
        .width('100%')
      Text((exam.room.length > 0 ? exam.room : '地点待定') + (exam.seat.length > 0 ? ' · 座位 ' + exam.seat : ''))
        .fontSize(13)
        .fontColor('#4B5563')
        .width('100%')
      if (exam.teacher.length > 0) {
        Text('监考/教师：' + exam.teacher)
          .fontSize(12)
          .fontColor('#9CA3AF')
          .width('100%')
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .border({ width: 1, color: '#FDE7C2' })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  schoolEventRow(event: SchoolEvent) {
    Column({ space: 4 }) {
      Row({ space: 8 }) {
        Text(event.kind)
          .fontSize(11)
          .fontColor('#15803D')
          .backgroundColor('#DCFCE7')
          .borderRadius(999)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
        Text(event.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      if (event.note.length > 0) {
        Text(event.note)
          .fontSize(12)
          .fontColor('#4B5563')
          .lineHeight(18)
          .width('100%')
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#F0FDF4')
    .borderRadius(12)
    .border({ width: 1, color: '#DCFCE7' })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  schoolCalendarCard() {
    Column({ space: 8 }) {
      Row() {
        Row({ space: 6 }) {
          Text('校历')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor('#15803D')
            .backgroundColor('#DCFCE7')
            .borderRadius(999)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          Text(this.schoolDayBadge)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#15803D')
        }
        .alignItems(VerticalAlign.Center)
        Blank()
        Button('官网校历')
          .height(30)
          .fontSize(12)
          .fontColor('#15803D')
          .backgroundColor('#ECFDF3')
          .onClick(() => {
            this.onOpenSchoolCalendar();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(this.schoolDayTermName)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1F2937')
        .width('100%')
      if (this.schoolDayRange.length > 0) {
        Text(this.schoolDayRange)
          .fontSize(12)
          .fontColor('#6B7280')
          .width('100%')
      }
      if (this.schoolDayNote.length > 0) {
        Text(this.schoolDayNote)
          .fontSize(12)
          .fontColor('#4B5563')
          .lineHeight(18)
          .width('100%')
      }
      Text('校历数据：' + this.schoolCalendarUpdatedLabel)
        .fontSize(11)
        .fontColor('#9CA3AF')
        .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .border({ width: 1, color: '#DCFCE7' })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  dayCustomEventRow(event: ImportantEvent) {
    Row({ space: 10 }) {
      Row()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(event.color)
        .margin({ top: 5 })
      Column({ space: 4 }) {
        Text(event.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
          .width('100%')
        if (event.note.length > 0) {
          Text(event.note)
            .fontSize(12)
            .fontColor('#4B5563')
            .lineHeight(18)
            .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .border({ width: 1, color: '#EEF1F5' })
    .onClick(() => {
      this.openEditor(event);
    })
  }

  @Builder
  importantRow(item: ImportantItem) {
    Row({ space: 10 }) {
      Row()
        .width(8)
        .height(8)
        .borderRadius(4)
        .backgroundColor(item.color)
        .margin({ top: 6 })
      Column({ space: 3 }) {
        Row({ space: 6 }) {
          Text(item.title)
            .fontSize(14.5)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (item.kind === 'exam') {
            Text('考试')
              .fontSize(10)
              .fontWeight(FontWeight.Medium)
              .fontColor('#B45309')
              .backgroundColor('#FFF7E6')
              .borderRadius(999)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        Text(item.note)
          .fontSize(11.5)
          .fontColor('#6B7280')
          .width('100%')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Top)
    .onClick(() => {
      if (item.kind === 'exam' && item.exam) {
        this.showAllEvents = false;
        this.jumpToDate(item.exam.date);
      } else if (item.custom) {
        this.openEditor(item.custom);
      }
    })
  }

  @Builder
  importantCard() {
    Column({ space: 2 }) {
      Row() {
        Text('重要事件')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        Blank()
        Button('＋ 添加')
          .height(30)
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#0B57D0')
          .onClick(() => {
            this.openEditor(null);
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.importantPreview.length === 0) {
        Text(this.importantTotal > 0 ? '暂无即将到来的重要事件' : '还没有重要事件，点“添加”记一件吧。')
          .fontSize(13)
          .fontColor('#6B7280')
          .width('100%')
          .padding({ top: 12, bottom: 10 })
      } else {
        ForEach(this.importantPreview, (item: ImportantItem) => {
          if (item.kind === 'exam') {
            this.importantRow(item)
          } else if (item.custom) {
            SwipeImportantEventRow({
              eventId: item.id,
              eventTitle: item.title,
              eventNote: item.note,
              eventColor: item.color,
              onEdit: () => {
                if (item.custom) {
                  this.openEditor(item.custom);
                }
              },
              onDelete: () => {
                if (item.custom) {
                  this.confirmDeleteEvent(item.custom);
                }
              }
            })
          }
        }, (item: ImportantItem) => 'preview-' + item.kind + '-' + item.id + '-' + item.date + '-' + this.calendarVersion)
      }

      if (this.fetchedLabel.length > 0 || this.importantTotal > 0) {
        Row() {
          if (this.fetchedLabel.length > 0) {
            Text('考试数据更新于 ' + this.fetchedLabel)
              .fontSize(11)
              .fontColor('#9CA3AF')
          }
          Blank()
          if (this.importantTotal > 0) {
            Text('查看全部 ' + this.importantTotal + ' 个 ›')
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor('#0B57D0')
              .onClick(() => {
                this.swipedEventId = '';
                this.showAllEvents = true;
              })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ top: 4, bottom: 2 })
      }
    }
    .width('100%')
    .padding(14)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  allEventsOverlay() {
    Column({ space: 12 }) {
      Row() {
        Text('‹')
          .fontSize(26)
          .fontColor('#0B57D0')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .backgroundColor('#EDF3FF')
          .borderRadius(18)
          .onClick(() => {
            this.swipedEventId = '';
            this.showAllEvents = false;
          })
        Text('全部重要事件')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
          .margin({ left: 10 })
        Blank()
        Button('＋ 添加')
          .height(30)
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#0B57D0')
          .onClick(() => {
            this.openEditor(null);
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.allImportant.length === 0) {
        Column({ space: 8 }) {
          Text('还没有重要事件')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2937')
          Text('点右上角“＋ 添加”，记下考试以外的安排。')
            .fontSize(13)
            .fontColor('#6B7280')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
      } else {
        Scroll() {
          Column() {
            Column() {
              ForEach(this.allImportant, (item: ImportantItem) => {
                if (item.kind === 'exam') {
                  this.importantRow(item)
                } else if (item.custom) {
                  SwipeImportantEventRow({
                    eventId: item.id,
                    eventTitle: item.title,
                    eventNote: item.note,
                    eventColor: item.color,
                    onEdit: () => {
                      if (item.custom) {
                        this.openEditor(item.custom);
                      }
                    },
                    onDelete: () => {
                      if (item.custom) {
                        this.confirmDeleteEvent(item.custom);
                      }
                    }
                  })
                }
              }, (item: ImportantItem) => 'all-' + item.kind + '-' + item.id + '-' + item.date + '-' + this.calendarVersion)
              if (this.fetchedLabel.length > 0) {
                Text('考试数据更新于 ' + this.fetchedLabel)
                  .fontSize(11)
                  .fontColor('#9CA3AF')
                  .width('100%')
                  .margin({ top: 6 })
              }
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 4, bottom: 14 })
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .constraintSize({ minHeight: '100%' })
          .justifyContent(FlexAlign.Start)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 12 })
    .backgroundColor('#F5F6F8')
    .alignItems(HorizontalAlign.Start)
    .zIndex(10)
  }

  @Builder
  editorOverlay() {
    Stack({ alignContent: Alignment.Bottom }) {
      Row()
        .width('100%')
        .height('100%')
        .backgroundColor('#73101828')
        .onClick(() => {
          this.closeEditor();
        })

      Column() {
        Row() {
          Row()
            .width(36)
            .height(4)
            .borderRadius(2)
            .backgroundColor('#E4E7EC')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })

        Row() {
          Text(this.editorEditingId.length > 0 ? '编辑重要事件' : '添加重要事件')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
          Blank()
          if (this.editorEditingId.length > 0) {
            Text('删除')
              .fontSize(13)
              .fontColor('#D92D20')
              .margin({ right: 14 })
              .onClick(() => {
                this.confirmDeleteEditor();
              })
          }
          Text('×')
            .fontSize(18)
            .fontColor('#667085')
            .width(30)
            .height(30)
            .textAlign(TextAlign.Center)
            .backgroundColor('#F2F4F7')
            .borderRadius(15)
            .onClick(() => {
              this.closeEditor();
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 14 })

        Row() {
          Text('标题')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#667085')
          Blank()
          Text('必填')
            .fontSize(12)
            .fontColor('#98A2B3')
        }
        .width('100%')
        .margin({ bottom: 7 })

        TextInput({ text: this.editorTitle, placeholder: '例如：英语四级报名截止' })
          .maxLength(IMPORTANT_EVENT_MAX_TITLE)
          .height(46)
          .fontSize(15)
          .fontColor('#1F2937')
          .placeholderColor('#98A2B3')
          .backgroundColor('#F6F8FB')
          .borderRadius(12)
          .border({ width: this.editorTitleFocused ? 1.5 : 0, color: '#0B57D0' })
          .width('100%')
          .onFocus(() => {
            this.editorTitleFocused = true;
          })
          .onBlur(() => {
            this.editorTitleFocused = false;
          })
          .onChange((value: string) => {
            this.editorTitle = value;
            this.editorError = '';
          })

        if (this.editorError.length > 0) {
          Text(this.editorError)
            .fontSize(12)
            .fontColor('#D92D20')
            .width('100%')
            .margin({ top: 6 })
        }

        Text('日期')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor('#667085')
          .width('100%')
          .margin({ top: 13, bottom: 7 })

        Row() {
          Text(fullLabelOfKey(this.editorDate) + ' · ' + weekdayOfDate(parseKeyDate(this.editorDate)))
            .fontSize(15)
            .fontColor('#1F2937')
          Blank()
          Text('›')
            .fontSize(18)
            .fontColor('#98A2B3')
        }
        .width('100%')
        .height(46)
        .padding({ left: 14, right: 14 })
        .backgroundColor('#F6F8FB')
        .borderRadius(12)
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          this.pickEditorDate();
        })

        Row() {
          Text('颜色')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#667085')
          Blank()
          Text(importantColorName(this.editorColor))
            .fontSize(12)
            .fontColor('#98A2B3')
        }
        .width('100%')
        .margin({ top: 13, bottom: 8 })

        Row({ space: 8 }) {
          ForEach(IMPORTANT_EVENT_COLORS, (color: ImportantEventColor) => {
            Stack() {
              Row()
                .width(30)
                .height(30)
                .borderRadius(15)
                .backgroundColor(color.value)
              if (this.editorColor === color.value) {
                Text('✓')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
              }
            }
            .width(36)
            .height(36)
            .borderRadius(18)
            .backgroundColor('#FFFFFF')
            .border({ width: this.editorColor === color.value ? 2 : 0, color: color.value })
            .onClick(() => {
              this.editorColor = color.value;
            })
          }, (color: ImportantEventColor) => color.value)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row() {
          Text('备注')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor('#667085')
          Blank()
          Text(this.editorNote.length + '/' + IMPORTANT_EVENT_MAX_NOTE)
            .fontSize(12)
            .fontColor('#98A2B3')
        }
        .width('100%')
        .margin({ top: 13, bottom: 7 })

        TextArea({ text: this.editorNote, placeholder: '写点备注，比如需要带什么、在哪里集合…' })
          .maxLength(IMPORTANT_EVENT_MAX_NOTE)
          .height(84)
          .fontSize(13)
          .fontColor('#344054')
          .placeholderColor('#98A2B3')
          .backgroundColor('#F6F8FB')
          .borderRadius(12)
          .border({ width: this.editorNoteFocused ? 1.5 : 0, color: '#0B57D0' })
          .padding(12)
          .width('100%')
          .onFocus(() => {
            this.editorNoteFocused = true;
          })
          .onBlur(() => {
            this.editorNoteFocused = false;
          })
          .onChange((value: string) => {
            this.editorNote = value;
          })

        Button('保存')
          .height(48)
          .width('100%')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .backgroundColor('#0B57D0')
          .borderRadius(24)
          .margin({ top: 16 })
          .onClick(() => {
            this.saveEditor();
          })
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .borderRadius({ topLeft: 26, topRight: 26 })
      .padding({ left: 20, right: 20, top: 8, bottom: 20 })
      .shadow({ radius: 30, color: '#33101828', offsetY: -8 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .zIndex(20)
  }

  @Builder
  dayDetailBlock() {
    Column({ space: 10 }) {
      Row() {
        Text(this.selectedTitle)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        Text(this.selectedWeekday)
          .fontSize(13)
          .fontColor('#6B7280')
          .margin({ left: 8 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Bottom)

      if (this.dayExams.length === 0 && this.schoolDayEvents.length === 0 &&
        this.dayCustomEvents.length === 0) {
        Text('当天没有安排')
          .fontSize(14)
          .fontColor('#6B7280')
          .width('100%')
          .padding({ top: 8, bottom: 8 })
      } else if (this.dayExams.length === 0 && this.dayCustomEvents.length === 0) {
        Text('当天没有考试或重要事件')
          .fontSize(14)
          .fontColor('#6B7280')
          .width('100%')
          .padding({ top: 8, bottom: 8 })
      }

      ForEach(this.dayExams, (exam: ExamItem) => {
        this.examCard(exam)
      }, (exam: ExamItem) => 'day-exam-' + exam.id + '-' + exam.date)

      ForEach(this.dayCustomEvents, (event: ImportantEvent) => {
        this.dayCustomEventRow(event)
      }, (event: ImportantEvent) => 'day-custom-' + event.id + '-' + this.calendarVersion)

      if (this.schoolDayEvents.length > 0) {
        ForEach(this.schoolDayEvents, (event: SchoolEvent) => {
          this.schoolEventRow(event)
        }, (event: SchoolEvent) => 'day-school-' + event.id + '-' + this.selectedDate)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Stack() {
      Scroll(this.scroller) {
        Column({ space: 16 }) {
        Row() {
          Column({ space: 4 }) {
            Text('日历')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
            Text('考试与校历')
              .fontSize(13)
              .fontColor('#6B7280')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('刷新')
            .height(34)
            .fontSize(13)
            .fontColor('#0B57D0')
            .backgroundColor('#EDF3FF')
            .onClick(() => {
              refreshCalendarData(true);
              refreshSchoolCalendar(getContext(this) as common.UIAbilityContext, true).catch(() => {});
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        this.dayDetailBlock()

        if (this.calendarError.length > 0 && this.hasData) {
          Text(this.calendarError)
            .fontSize(12)
            .fontColor('#B45309')
            .width('100%')
        }

        if (this.calendarLoading && this.exams.length === 0) {
          Row({ space: 8 }) {
            LoadingProgress()
              .width(18)
              .height(18)
              .color('#0B57D0')
            Text('正在读取考试安排…')
              .fontSize(13)
              .fontColor('#6B7280')
          }
          .width('100%')
        }

        if (this.calendarError.length > 0) {
          Row({ space: 10 }) {
            Button('重试')
              .height(34)
              .fontSize(13)
              .fontColor('#0B57D0')
              .backgroundColor('#EDF3FF')
              .onClick(() => {
                refreshCalendarData(true);
              })
            if (this.calendarError.includes('门户')) {
              Button('去门户登录')
                .height(34)
                .fontSize(13)
                .fontColor('#FFFFFF')
                .backgroundColor('#0B57D0')
                .onClick(() => {
                  this.onOpenPortal();
                })
            }
          }
          .width('100%')
        }

        if (this.calendarLoading && !this.hasData) {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(34)
              .height(34)
              .color('#0B57D0')
            Text('正在读取考试安排…')
              .fontSize(14)
              .fontColor('#6B7280')
          }
          .width('100%')
          .padding({ top: 80, bottom: 80 })
        } else if (this.calendarError.length > 0 && !this.hasData) {
          Column({ space: 12 }) {
            Text('暂时没有考试安排')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')
            Text(this.calendarError)
              .fontSize(14)
              .fontColor('#4B5563')
              .lineHeight(22)
              .textAlign(TextAlign.Center)
            Row({ space: 10 }) {
              Button('重试')
                .height(38)
                .fontSize(14)
                .fontColor('#0B57D0')
                .backgroundColor('#EDF3FF')
                .onClick(() => {
                  refreshCalendarData(true);
                })
              if (this.calendarError.includes('门户')) {
                Button('去门户登录')
                  .height(38)
                  .fontSize(14)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#0B57D0')
                  .onClick(() => {
                    this.onOpenPortal();
                  })
              }
            }
          }
          .width('100%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 20 })
        } else if (this.hasData) {
          Column({ space: 8 }) {
            Row() {
              Text('‹')
                .fontSize(24)
                .fontColor('#0B57D0')
                .width(34)
                .height(34)
                .textAlign(TextAlign.Center)
                .backgroundColor('#F3F7FF')
                .borderRadius(17)
                .onClick(() => {
                  this.changeMonth(-1);
                })
              Text(this.calendarYear + '年' + this.calendarMonth + '月')
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1F2937')
                .margin({ left: 6, right: 6 })
              Text('›')
                .fontSize(24)
                .fontColor('#0B57D0')
                .width(34)
                .height(34)
                .textAlign(TextAlign.Center)
                .backgroundColor('#F3F7FF')
                .borderRadius(17)
                .onClick(() => {
                  this.changeMonth(1);
                })
              Blank()
              Button('今天')
                .height(32)
                .fontSize(12)
                .fontColor('#0B57D0')
                .backgroundColor('#EDF3FF')
                .onClick(() => {
                  this.goToday();
                })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Row() {
              ForEach(['一', '二', '三', '四', '五', '六', '日'], (weekday: string) => {
                Text(weekday)
                  .fontSize(12)
                  .fontColor('#9CA3AF')
                  .textAlign(TextAlign.Center)
                  .layoutWeight(1)
              }, (weekday: string) => weekday)
            }
            .width('100%')
            .margin({ top: 4 })

            ForEach(this.weekRows, (week: CalendarWeek, weekIndex: number) => {
              Row() {
                ForEach(week.cells, (cell: CalendarCell, cellIndex: number) => {
                  this.dayCell(cell)
                }, (cell: CalendarCell, cellIndex: number) => this.calendarVersion + '-' + weekIndex + '-' + cellIndex)
              }
              .width('100%')
            }, (week: CalendarWeek, weekIndex: number) => this.calendarVersion + '-week-' + weekIndex)

            Row({ space: 14 }) {
              Row({ space: 6 }) {
                Row()
                  .width(6)
                  .height(6)
                  .backgroundColor('#F59E0B')
                  .borderRadius(3)
                Text('考试')
                  .fontSize(11)
                  .fontColor('#6B7280')
              }
              Row({ space: 6 }) {
                Row()
                  .width(6)
                  .height(6)
                  .backgroundColor('#16A34A')
                  .borderRadius(3)
                Text('校历')
                  .fontSize(11)
                  .fontColor('#6B7280')
              }
              Row({ space: 6 }) {
                Row()
                  .width(6)
                  .height(6)
                  .backgroundColor('#7A5AF8')
                  .borderRadius(3)
                Text('自定义')
                  .fontSize(11)
                  .fontColor('#6B7280')
              }
            }
            .width('100%')
            .margin({ top: 4 })
          }
          .width('100%')
          .padding(14)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .alignItems(HorizontalAlign.Start)

          this.importantCard()

          this.schoolCalendarCard()

          Text('校历来自学校官网《' + getSchoolCalendarTitle() + '》' +
            (this.schoolCalendarUpdatedLabel.length > 0 && this.schoolCalendarUpdatedLabel !== '内置数据'
              ? '（' + this.schoolCalendarUpdatedLabel + ' 自动更新）' : '') +
            '，考试数据来自学校《我的考试安排》，具体以学校通知为准。')
            .fontSize(11)
            .fontColor('#9CA3AF')
            .width('100%')
            .lineHeight(18)
        } else {
          Column({ space: 12 }) {
            Text('暂无考试安排')
              .fontSize(17)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')
            Text('打开“门户”登录后会自动读取考试安排。')
              .fontSize(14)
              .fontColor('#4B5563')
              .textAlign(TextAlign.Center)
            Button('去门户')
              .height(38)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#0B57D0')
              .onClick(() => {
                this.onOpenPortal();
              })
          }
          .width('100%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .margin({ top: 20 })
        }
      }
      .width('100%')
      .constraintSize({ minHeight: '100%' })
      .padding({ left: 16, right: 16, top: 16, bottom: 24 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
    .scrollBar(BarState.Off)

      if (this.showAllEvents) {
        this.allEventsOverlay()
      }
      if (this.editorVisible) {
        this.editorOverlay()
      }
    }
    .width('100%')
    .height('100%')
  }
}
