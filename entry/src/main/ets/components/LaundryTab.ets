import { webview } from '@kit.ArkWeb';
import { common, Want, wantConstant } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { PANGHUAI_ALIPAY_URI, PANGHUAI_LOGIN_URL, PANGHUAI_ORDERS_URL } from '../common/AppConfig';
import { AdBlock } from '../common/AdBlock';
import { LAUNDRY_CLEAR_ACCOUNT_SCRIPT, LAUNDRY_ORDERS_FILTER_SCRIPT } from '../common/LaundryFit';
import {
  cancelLaundryReminder,
  ensureLaundryNotification,
  LaundryReminderInfo,
  publishLaundryNotification,
  scheduleLaundryReminder
} from '../common/LaundryReminder';
import {
  fetchLaundryMachines,
  fetchLaundryMachineTypes,
  groupLaundryMachines,
  LAUNDRY_STORE_NAME,
  LaundryMachine,
  LaundryMachineGroup,
  LaundryMachineType
} from '../common/LaundryMachines';

interface LaundryBridge {
  scheduleOrderReminder: (payload: string) => void;
}

interface ScheduledReminder {
  reminderId: number;
  timerId: number;
  dueAt: number;
}

/**
 * 洗衣页 WebView 控制器。放在模块级，页面级 onBackPress 才能回退订单详情历史。
 */
export const laundryWebController: webview.WebviewController = new webview.WebviewController();

@Component
export struct LaundryTab {
  private controller: webview.WebviewController = laundryWebController;
  private bridge: LaundryBridge | null = null;
  private scheduledReminders: Map<string, ScheduledReminder> = new Map();
  private reminderAgentBlocked: boolean = false;
  private machineListScroller: Scroller = new Scroller();
  @State isLoading: boolean = true;
  @State tip: string = '';
  @Prop @Watch('onResetRequested') resetTick: number = 0;
  @State machineBoardExpanded: boolean = false;
  @State machineTypes: LaundryMachineType[] = [];
  @State selectedMachineTypeId: string = '';
  @State machineGroups: LaundryMachineGroup[] = [];
  @State selectedMachineArea: string = '全部';
  @State machineBoardLoading: boolean = false;
  @State machineBoardError: string = '';

  aboutToAppear(): void {
    this.bridge = {
      scheduleOrderReminder: (payload: string): void => {
        this.handleScheduleReminder(payload);
      }
    };
  }

  aboutToDisappear(): void {
    try {
      this.controller.deleteJavaScriptRegister('campusLaundry');
    } catch (error) {}
  }

  private resetMachineListScroll(): void {
    setTimeout(() => {
      try {
        this.machineListScroller.scrollEdge(Edge.Top);
      } catch (error) {}
    }, 150);
  }

  private async toggleMachineBoard(): Promise<void> {
    this.machineBoardExpanded = !this.machineBoardExpanded;
    if (this.machineBoardExpanded) {
      await this.refreshMachineBoard();
    }
  }

  private async refreshMachineBoard(): Promise<void> {
    if (this.machineBoardLoading) {
      return;
    }
    this.machineBoardLoading = true;
    this.machineBoardError = '';
    try {
      const types = await fetchLaundryMachineTypes();
      this.machineTypes = types;
      let selectedExists = false;
      for (let i = 0; i < types.length; i++) {
        if (types[i].machineTypeId === this.selectedMachineTypeId) {
          selectedExists = true;
          break;
        }
      }
      if (!selectedExists && types.length > 0) {
        this.selectedMachineTypeId = types[0].machineTypeId;
      }
      if (this.selectedMachineTypeId.length === 0) {
        this.machineGroups = [];
      } else {
        const machines = await fetchLaundryMachines(this.selectedMachineTypeId);
        this.machineGroups = groupLaundryMachines(machines);
        this.ensureSelectedMachineArea();
      }
    } catch (error) {
      this.machineBoardError = '机器状态加载失败，请检查网络后重试。';
      this.machineGroups = [];
    } finally {
      this.machineBoardLoading = false;
      this.resetMachineListScroll();
    }
  }

  private async selectMachineType(typeId: string): Promise<void> {
    if (this.machineBoardLoading || typeId === this.selectedMachineTypeId) {
      return;
    }
    this.selectedMachineTypeId = typeId;
    this.machineBoardError = '';
    this.machineBoardLoading = true;
    try {
      const machines = await fetchLaundryMachines(typeId);
      this.machineGroups = groupLaundryMachines(machines);
      this.ensureSelectedMachineArea();
    } catch (error) {
      this.machineBoardError = '机器状态加载失败，请检查网络后重试。';
      this.machineGroups = [];
    } finally {
      this.machineBoardLoading = false;
      this.resetMachineListScroll();
    }
  }

  private selectedMachineType(): LaundryMachineType | null {
    for (let i = 0; i < this.machineTypes.length; i++) {
      if (this.machineTypes[i].machineTypeId === this.selectedMachineTypeId) {
        return this.machineTypes[i];
      }
    }
    return null;
  }

  private selectedTypeName(): string {
    const type = this.selectedMachineType();
    return type === null ? '' : type.machineTypeName;
  }

  private selectedIdleCount(): number {
    const type = this.selectedMachineType();
    return type === null ? 0 : type.idleCount;
  }

  private selectedWorkingCount(): number {
    const type = this.selectedMachineType();
    return type === null ? 0 : type.workingCount;
  }

  private machineAreaOptions(): string[] {
    const areas: string[] = ['全部'];
    for (let i = 0; i < this.machineGroups.length; i++) {
      areas.push(this.machineGroups[i].area);
    }
    return areas;
  }

  private visibleMachineGroups(): LaundryMachineGroup[] {
    if (this.selectedMachineArea === '全部') {
      return this.machineGroups;
    }
    const visible: LaundryMachineGroup[] = [];
    for (let i = 0; i < this.machineGroups.length; i++) {
      if (this.machineGroups[i].area === this.selectedMachineArea) {
        visible.push(this.machineGroups[i]);
      }
    }
    return visible;
  }

  private ensureSelectedMachineArea(): void {
    if (this.selectedMachineArea === '全部') {
      return;
    }
    for (let i = 0; i < this.machineGroups.length; i++) {
      if (this.machineGroups[i].area === this.selectedMachineArea) {
        return;
      }
    }
    this.selectedMachineArea = '全部';
  }

  private machineSummary(): string {
    if (this.machineTypes.length === 0) {
      return LAUNDRY_STORE_NAME + ' · 按 A/B/C/D/E 区查看空闲机位';
    }
    const parts: string[] = [];
    for (let i = 0; i < this.machineTypes.length; i++) {
      parts.push(this.machineTypes[i].machineTypeName + ' ' + this.machineTypes[i].idleCount + '台');
    }
    return LAUNDRY_STORE_NAME + ' · ' + parts.join(' · ');
  }

  private handleScheduleReminder(payload: string): void {
    try {
      const info: LaundryReminderInfo = JSON.parse(payload) as LaundryReminderInfo;
      this.scheduleOrderReminder(info);
    } catch (error) {}
  }

  private async scheduleOrderReminder(info: LaundryReminderInfo): Promise<void> {
    try {
      if (!info || info.id.length === 0 || !(info.remainingSeconds > 0)) {
        return;
      }
      const dueAt = Date.now() + Math.round(info.remainingSeconds * 1000);
      const existing = this.scheduledReminders.get(info.id);
      if (existing && Math.abs(existing.dueAt - dueAt) < 120000) {
        return;
      }
      if (existing) {
        if (existing.reminderId > 0) {
          await cancelLaundryReminder(existing.reminderId);
        }
        if (existing.timerId > 0) {
          clearTimeout(existing.timerId);
        }
        this.scheduledReminders.delete(info.id);
      }
      const hostContext = this.getUIContext().getHostContext();
      if (!hostContext) {
        return;
      }
      const context = hostContext as common.UIAbilityContext;
      const permission = await ensureLaundryNotification(context);
      if (!permission) {
        this.tip = '开启通知权限后才能在状态栏提醒洗衣完成。';
        return;
      }
      if (!this.reminderAgentBlocked) {
        const reminderId = await scheduleLaundryReminder(context, info);
        if (reminderId > 0) {
          this.tip = '';
          this.scheduledReminders.set(info.id, { reminderId: reminderId, timerId: 0, dueAt: dueAt });
          return;
        }
        // 本机对第三方应用的系统代理提醒配额为 0（1700002）时，改用应用内定时器 + 普通系统通知。
        this.reminderAgentBlocked = true;
      }
      const delay = Math.max(0, dueAt - Date.now());
      const timerId = setTimeout(() => {
        this.publishOrderReminder(context, info);
      }, delay);
      this.scheduledReminders.set(info.id, { reminderId: 0, timerId: timerId, dueAt: dueAt });
    } catch (error) {}
  }

  private async publishOrderReminder(context: common.UIAbilityContext, info: LaundryReminderInfo): Promise<void> {
    const published = await publishLaundryNotification(context, info);
    if (!published) {
      this.tip = '无法发送洗衣完成通知，请在系统设置中开启通知权限。';
    }
  }

  // 点击底部“洗衣”页签时重新读取订单（登录失效会由 H5 自己回到登录页）
  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    this.tip = '';
    this.isLoading = true;
    try {
      this.controller.loadUrl(PANGHUAI_ORDERS_URL);
    } catch (error) {}
    if (this.machineBoardExpanded) {
      this.refreshMachineBoard();
    }
  }

  private async openOfficialMiniProgram(): Promise<void> {
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.tip = '无法获取页面上下文，请手动打开胖乖生活小程序。';
      return;
    }
    const context: common.UIAbilityContext = hostContext as common.UIAbilityContext;
    try {
      const want: Want = {
        bundleName: 'com.alipay.mobile.client',
        action: 'ohos.want.action.viewData',
        uri: PANGHUAI_ALIPAY_URI,
        flags: wantConstant.Flags.FLAG_START_WITHOUT_TIPS
      };
      await context.startAbility(want);
      this.tip = '';
    } catch (error) {
      this.tip = '未能打开胖乖生活，请确认已安装支付宝，或在支付宝里搜索“胖乖生活”小程序。';
      hilog.error(0x0000, 'CampusHub', 'startAbility failed: %{public}s', JSON.stringify(error) ?? '');
    }
  }

  private cancelAllOrderReminders(): void {
    this.scheduledReminders.forEach((item: ScheduledReminder) => {
      if (item.reminderId > 0) {
        cancelLaundryReminder(item.reminderId);
      }
      if (item.timerId > 0) {
        clearTimeout(item.timerId);
      }
    });
    this.scheduledReminders.clear();
  }

  private confirmChangeAccount(): void {
    AlertDialog.show({
      title: '更换胖乖账号',
      message: '将退出当前账号并打开胖乖登录页，订单数据不会删除。',
      autoCancel: true,
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '更换账号',
        fontColor: '#0B57D0',
        action: () => {
          this.clearAccountAndLogin();
        }
      }
    });
  }

  private clearAccountAndLogin(): void {
    this.tip = '';
    this.isLoading = true;
    this.cancelAllOrderReminders();
    this.controller.runJavaScript(LAUNDRY_CLEAR_ACCOUNT_SCRIPT).then(() => {
      try {
        this.controller.clearHistory();
      } catch (error) {}
      try {
        this.controller.loadUrl(PANGHUAI_LOGIN_URL);
      } catch (error) {
        this.isLoading = false;
        this.tip = '无法打开胖乖登录页，请重试。';
      }
    }).catch(() => {
      this.isLoading = false;
      this.tip = '无法退出当前账号，请重试。';
    });
  }

  build() {
    Column() {
      Row() {
        Button('打开胖乖生活官方小程序')
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#0B57D0')
          .onClick(() => {
            this.openOfficialMiniProgram();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 8 })
      .backgroundColor('#FFFFFF')

      if (this.tip.length > 0) {
        Text(this.tip)
          .fontSize(12)
          .fontColor('#B45309')
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .backgroundColor('#FFF7E6')
      }

      Column() {
        Row() {
          Column({ space: 2 }) {
            Text('各区域空闲机位')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')
            Text(this.machineSummary())
              .fontSize(12)
              .fontColor('#6B7280')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
          Button(this.machineBoardExpanded ? '收起' : '展开')
            .height(30)
            .fontSize(12)
            .fontColor('#0B57D0')
            .backgroundColor('#EDF3FF')
            .onClick(() => {
              this.toggleMachineBoard();
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })

        if (this.machineBoardExpanded) {
          Divider().color('#EEF0F3')
          if (this.machineBoardLoading) {
            Row() {
              LoadingProgress()
                .width(22)
                .height(22)
                .color('#0B57D0')
              Text('正在读取机位...')
                .fontSize(12)
                .fontColor('#6B7280')
                .margin({ left: 8 })
            }
            .padding({ top: 16, bottom: 16 })
            .justifyContent(FlexAlign.Center)
          } else if (this.machineBoardError.length > 0) {
            Column({ space: 8 }) {
              Text(this.machineBoardError)
                .fontSize(12)
                .fontColor('#B45309')
              Button('重试')
                .height(30)
                .fontSize(12)
                .fontColor('#0B57D0')
                .backgroundColor('#EDF3FF')
                .onClick(() => {
                  this.refreshMachineBoard();
                })
            }
            .width('100%')
            .padding({ top: 16, bottom: 16 })
          } else {
            Scroll() {
              Row({ space: 8 }) {
                ForEach(this.machineTypes, (type: LaundryMachineType) => {
                  Column({ space: 2 }) {
                    Text(type.machineTypeName)
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(type.machineTypeId === this.selectedMachineTypeId ? '#FFFFFF' : '#1F2937')
                    Text('空闲' + type.idleCount + ' · 使用中' + type.workingCount)
                      .fontSize(10)
                      .fontColor(type.machineTypeId === this.selectedMachineTypeId ? '#E8F0FF' : '#6B7280')
                  }
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(type.machineTypeId === this.selectedMachineTypeId ? '#0B57D0' : '#F2F4F7')
                  .borderRadius(8)
                  .onClick(() => {
                    this.selectMachineType(type.machineTypeId);
                  })
                }, (type: LaundryMachineType) => type.machineTypeId)
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .width('100%')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })

            Text('当前类型：' + this.selectedTypeName() +
              '　空闲 ' + this.selectedIdleCount() +
              ' 台 · 使用中 ' + this.selectedWorkingCount() + ' 台')
              .fontSize(12)
              .fontColor('#4B5563')
              .width('100%')
              .padding({ left: 16, right: 16, bottom: 6 })

            Scroll() {
              Row({ space: 6 }) {
                Text('按区：')
                  .fontSize(12)
                  .fontColor('#6B7280')
                  .padding({ top: 5, bottom: 5 })
                ForEach(this.machineAreaOptions(), (area: string) => {
                  Text(area)
                    .fontSize(12)
                    .fontColor(area === this.selectedMachineArea ? '#0B57D0' : '#4B5563')
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .backgroundColor(area === this.selectedMachineArea ? '#EDF3FF' : '#F2F4F7')
                    .borderRadius(12)
                    .onClick(() => {
                      this.selectedMachineArea = area;
                      this.resetMachineListScroll();
                    })
                }, (area: string) => area)
              }
            }
            .scrollable(ScrollDirection.Horizontal)
            .width('100%')
            .padding({ left: 16, right: 16, bottom: 8 })

            if (this.visibleMachineGroups().length === 0) {
              Text(this.selectedMachineArea === '全部' ? '当前没有空闲机器' : '当前区域没有空闲机器')
                .fontSize(12)
                .fontColor('#6B7280')
                .width('100%')
                .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            } else {
              Scroll(this.machineListScroller) {
                Column({ space: 10 }) {
                  ForEach(this.visibleMachineGroups(), (group: LaundryMachineGroup) => {
                    Column({ space: 2 }) {
                      Row() {
                        Text(group.area)
                          .fontSize(13)
                          .fontWeight(FontWeight.Medium)
                          .fontColor('#1F2937')
                        Text(group.machines.length + ' 台空闲')
                          .fontSize(11)
                          .fontColor('#16A34A')
                      }
                      .width('100%')
                      .justifyContent(FlexAlign.SpaceBetween)

                      ForEach(group.machines, (machine: LaundryMachine) => {
                        Row() {
                          Text(machine.name)
                            .fontSize(12)
                            .fontColor('#374151')
                          Text('空闲')
                            .fontSize(11)
                            .fontColor('#16A34A')
                        }
                        .width('100%')
                        .justifyContent(FlexAlign.SpaceBetween)
                        .padding({ top: 4, bottom: 4 })
                      }, (machine: LaundryMachine) => machine.id)
                    }
                    .width('100%')
                  }, (group: LaundryMachineGroup) => group.area)
                }
                .width('100%')
                .padding({ left: 16, right: 16 })
              }
              .width('100%')
              .height(230)
              .align(Alignment.Top)
            }

            Row() {
              Text('仅列出空闲机位；使用中机器不逐台显示，逐台状态请到官方小程序门店详情查看。')
                .fontSize(11)
                .fontColor('#9CA3AF')
                .layoutWeight(1)
              Button('刷新')
                .height(28)
                .fontSize(11)
                .fontColor('#0B57D0')
                .backgroundColor('#EDF3FF')
                .onClick(() => {
                  this.refreshMachineBoard();
                })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 6, bottom: 10 })
          }
        }
      }
      .width('100%')
      .backgroundColor('#FFFFFF')
      .margin({ bottom: 8 })

      Row() {
        Text('正在进行')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 8 })
      .backgroundColor('#FFFFFF')

      Stack() {
        Web({ src: PANGHUAI_ORDERS_URL, controller: this.controller })
          .width('100%')
          .height('100%')
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .javaScriptOnDocumentStart([{
            script: LAUNDRY_ORDERS_FILTER_SCRIPT,
            scriptRules: ['*']
          }])
          .onControllerAttached(() => {
            if (this.bridge !== null) {
              try {
                this.controller.registerJavaScriptProxy(this.bridge, 'campusLaundry',
                  ['scheduleOrderReminder']);
              } catch (error) {}
            }
          })
          .onPageBegin(() => {
            this.isLoading = true;
          })
          .onPageEnd(() => {
            this.isLoading = false;
          })
          .onInterceptRequest((event) => {
            if (event) {
              const url: string = event.request.getRequestUrl();
              if (AdBlock.isAdRequest(url)) {
                const response: WebResourceResponse = new WebResourceResponse();
                response.setResponseData('');
                response.setResponseEncoding('utf-8');
                response.setResponseMimeType('text/plain');
                response.setResponseCode(204);
                response.setReasonMessage('No Content');
                response.setResponseIsReady(true);
                return response;
              }
            }
            return null;
          })

        if (this.isLoading) {
          LoadingProgress()
            .width(34)
            .height(34)
            .color('#0B57D0')
        }
      }
      .width('100%')
      .height(540)

      Row() {
        Button('更换胖乖账号')
          .height(36)
          .fontSize(13)
          .fontColor('#0B57D0')
          .backgroundColor('#EDF3FF')
          .onClick(() => {
            this.confirmChangeAccount();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 10 })
      .backgroundColor('#FFFFFF')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .backgroundColor('#F5F6F8')
  }
}
