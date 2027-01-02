import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { CalendarTab } from '../components/CalendarTab';
import { PortalTab } from '../components/PortalTab';
import { XsxkTab } from '../components/XsxkTab';
import { WashTab } from '../components/WashTab';
import { laundryWebController } from '../components/LaundryTab';
import { OfficialTab } from '../components/OfficialTab';
import { MyTab } from '../components/MyTab';
import { portalWebController } from '../common/PortalWebController';
import { xsxkWebController } from '../common/XsxkWebController';
import { initializeCalendarCache, refreshCalendarData } from '../common/CalendarStore';
import { SCHOOL_CALENDAR_PAGE_URL } from '../common/SchoolCalendarStore';
import { restoreSessionCookieSnapshot } from '../common/SessionCookieVault';

@Entry
@Component
struct Index {
  @State currentIndex: number = 0;
  @State calendarResetTick: number = 0;
  @State portalResetTick: number = 0;
  @State xsxkResetTick: number = 0;
  @State washResetTick: number = 0;
  @State officialResetTick: number = 0;
  @State myResetTick: number = 0;
  @State washLaundryVisible: boolean = true;
  @StorageLink('calendarShowAllEvents') calendarShowAllEvents: boolean = false;
  @StorageLink('calendarEditorVisible') calendarEditorVisible: boolean = false;
  private tabsController: TabsController = new TabsController();

  aboutToAppear(): void {
    initializeCalendarCache(getContext(this) as common.UIAbilityContext);
    restoreSessionCookieSnapshot(getContext(this) as common.UIAbilityContext);
    refreshCalendarData();
  }

  // 点击底部页签时，除了切换页签，还把对应板块重置到首页/顶部
  private onTabSelected(index: number): void {
    if (index === 0) {
      this.calendarResetTick += 1;
    } else if (index === 1) {
      this.portalResetTick += 1;
    } else if (index === 2) {
      this.xsxkResetTick += 1;
    } else if (index === 3) {
      this.washResetTick += 1;
    } else if (index === 4) {
      this.officialResetTick += 1;
    } else {
      this.myResetTick += 1;
    }
    this.currentIndex = index;
    this.tabsController.changeIndex(index);
  }

  // 边缘侧滑（系统返回）优先逐层回退门户网页历史；到达门户首页后再退回桌面
  onBackPress(): boolean {
    if (this.currentIndex === 0) {
      if (this.calendarEditorVisible) {
        this.calendarEditorVisible = false;
        return true;
      }
      if (this.calendarShowAllEvents) {
        this.calendarShowAllEvents = false;
        return true;
      }
    }
    if (this.currentIndex === 1) {
      try {
        // 门户打开服务时会先经过一个会自动再次跳转的 ServiceShow 中间页，
        // 返回时跳过它，直接回到“全部服务/工作台”，避免刚返回又自动打开服务。
        const entries = portalWebController.getBackForwardEntries();
        if (entries.currentIndex >= 2) {
          const previous = entries.getItemAtIndex(entries.currentIndex - 1);
          const beforePrevious = entries.getItemAtIndex(entries.currentIndex - 2);
          if (previous.historyUrl.includes('/ServiceShow')
            && beforePrevious.historyUrl.includes('/xsnew/index.html')) {
            portalWebController.runJavaScript('history.go(-2)').catch(() => {});
            return true;
          }
        }
      } catch (error) {
        hilog.error(0x0000, 'CampusHubBack', 'skip ServiceShow failed: %{public}s', JSON.stringify(error) ?? '');
      }
      try {
        const currentUrl = portalWebController.getUrl();
        const hashIndex = currentUrl.indexOf('#');
        const hash = hashIndex >= 0 ? currentUrl.substring(hashIndex) : '';
        const isPortalHome = currentUrl.includes('/xsnew/index.html')
          && (hash === '' || hash === '#/' || hash === '#/work' || hash.startsWith('#/work?'));

        if (!isPortalHome) {
          if (portalWebController.accessBackward()) {
            portalWebController.backward();
            return true;
          }
          // 个别路由没有进入浏览器历史时，至少退回工作台首页，不直接退出
          if (currentUrl.includes('/xsnew/index.html')) {
            portalWebController.runJavaScript("location.hash = '#/'");
            return true;
          }
        }
      } catch (error) {
        hilog.error(0x0000, 'CampusHubBack', 'portalWebController back failed: %{public}s', JSON.stringify(error) ?? '');
      }
    } else if (this.currentIndex === 2) {
      // 选课页先按网页历史返回；回到选课首页后再退到桌面
      try {
        if (xsxkWebController.accessBackward()) {
          xsxkWebController.backward();
          return true;
        }
      } catch (error) {
        hilog.error(0x0000, 'CampusHubBack', 'xsxkWebController back failed: %{public}s', JSON.stringify(error) ?? '');
      }
    } else if (this.currentIndex === 3 && this.washLaundryVisible) {
      // 订单详情等子页按网页历史返回；回到进行中订单列表后再退到桌面
      try {
        if (laundryWebController.accessBackward()) {
          laundryWebController.backward();
          return true;
        }
      } catch (error) {
        hilog.error(0x0000, 'CampusHubBack', 'laundryWebController back failed: %{public}s', JSON.stringify(error) ?? '');
      }
    }
    const hostContext = this.getUIContext().getHostContext();
    if (hostContext) {
      const context: common.UIAbilityContext = hostContext as common.UIAbilityContext;
      context.moveAbilityToBackground().catch(() => {});
      return true;
    }
    return false;
  }

  @Builder
  tabBarBuilder(title: string, index: number) {
    Column() {
      Text(title)
        .fontSize(14)
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.currentIndex === index ? '#0B57D0' : '#6B7280')
      Divider()
        .width(18)
        .strokeWidth(2)
        .color(this.currentIndex === index ? '#0B57D0' : Color.Transparent)
        .margin({ top: 6 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.onTabSelected(index);
    })
  }

  openSchoolCalendar(): void {
    // 只切页签，不触发“门户”页签的重置，否则会把刚打开的校历页重新载回工作台。
    this.currentIndex = 1;
    this.tabsController.changeIndex(1);
    try {
      portalWebController.loadUrl(SCHOOL_CALENDAR_PAGE_URL);
    } catch (error) {}
  }

  build() {
    Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
      TabContent() {
        CalendarTab({
          resetTick: this.calendarResetTick,
          onOpenPortal: () => {
            this.onTabSelected(1);
          },
          onOpenSchoolCalendar: () => {
            this.openSchoolCalendar();
          }
        })
      }
      .tabBar(this.tabBarBuilder('日历', 0))

      TabContent() {
        PortalTab({ resetTick: this.portalResetTick })
      }
      .tabBar(this.tabBarBuilder('门户', 1))

      TabContent() {
        XsxkTab({ resetTick: this.xsxkResetTick })
      }
      .tabBar(this.tabBarBuilder('选课', 2))

      TabContent() {
        WashTab({
          resetTick: this.washResetTick,
          onLaundryVisibilityChange: (visible: boolean) => {
            this.washLaundryVisible = visible;
          }
        })
      }
      .tabBar(this.tabBarBuilder('洗涤', 3))

      TabContent() {
        OfficialTab({ resetTick: this.officialResetTick })
      }
      .tabBar(this.tabBarBuilder('官网', 4))

      TabContent() {
        MyTab({ resetTick: this.myResetTick })
      }
      .tabBar(this.tabBarBuilder('我的', 5))
    }
    .width('100%')
    .height('100%')
    .barHeight(62)
    .barBackgroundColor('#FFFFFF')
    .backgroundColor('#F5F6F8')
    .onChange((index: number) => {
      this.currentIndex = index;
    })
  }
}
