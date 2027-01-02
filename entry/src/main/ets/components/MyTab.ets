import { bundleManager, common, Want, wantConstant } from '@kit.AbilityKit';
import { clearAppLogCache, exportAppLog, generateAppLog, shareAppLog } from '../common/AppLogExport';
import { GITHUB_REPO_URL } from '../common/AppConfig';
import { APP_UPDATE_NOTES, AppUpdateNote } from '../common/AppUpdates';

@Component
export struct MyTab {
  @State logGenerating: boolean = false;
  @State logExporting: boolean = false;
  @State logSharing: boolean = false;
  @State githubMessage: string = '';
  @State logError: string = '';
  @State logInfo: string = '';
  @State logFileName: string = '';
  @State logFilePath: string = '';
  @State exportMessage: string = '';
  @State versionName: string = '';
  @Prop @Watch('onResetRequested') resetTick: number = 0;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    try {
      const info = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      this.versionName = info.versionName;
    } catch (error) {}
  }

  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    try {
      this.scroller.scrollEdge(Edge.Top);
    } catch (error) {}
  }

  private formatBytes(bytes: number): string {
    if (bytes < 1024) {
      return bytes + ' B';
    }
    if (bytes < 1024 * 1024) {
      return (bytes / 1024).toFixed(1) + ' KB';
    }
    return (bytes / 1024 / 1024).toFixed(2) + ' MB';
  }

  private async generateLogs(): Promise<void> {
    if (this.logGenerating) {
      return;
    }
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.logError = '无法获取应用上下文，生成日志失败。';
      return;
    }
    this.logGenerating = true;
    this.logError = '';
    this.logInfo = '';
    this.exportMessage = '';
    try {
      const result = await generateAppLog(hostContext as common.UIAbilityContext);
      this.logFilePath = result.filePath;
      this.logFileName = result.fileName;
      this.logInfo = '已生成 ' + result.fileName + ' · ' + this.formatBytes(result.sizeBytes) +
        ' · HiLog 文件 ' + result.sourceFileCount + ' 个';
    } catch (error) {
      this.logFilePath = '';
      this.logFileName = '';
      this.logError = '生成应用日志失败，请稍后重试。';
    } finally {
      this.logGenerating = false;
    }
  }

  private async shareLog(): Promise<void> {
    if (this.logSharing || this.logExporting || this.logFilePath.length === 0) {
      return;
    }
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.exportMessage = '无法获取应用上下文，分享失败。';
      return;
    }
    this.logSharing = true;
    this.exportMessage = '';
    try {
      const opened = await shareAppLog(hostContext as common.UIAbilityContext,
        this.logFilePath, this.logFileName);
      if (opened) {
        const cleared = await clearAppLogCache(hostContext as common.UIAbilityContext);
        this.logFilePath = '';
        this.logFileName = '';
        this.logInfo = '';
        this.exportMessage = cleared ? '分享面板已关闭，应用内日志缓存已清理。' :
          '分享面板已关闭，但应用内日志缓存清理失败。';
      } else {
        this.exportMessage = '无法打开系统分享面板，请稍后重试。';
      }
    } catch (error) {
      this.exportMessage = '分享失败，请重试。';
    } finally {
      this.logSharing = false;
    }
  }

  private openGithubRepository(): void {
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.githubMessage = '无法获取应用上下文，暂时无法打开 GitHub 仓库。';
      return;
    }
    this.githubMessage = '';
    try {
      const want: Want = {
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: GITHUB_REPO_URL,
        flags: wantConstant.Flags.FLAG_START_WITHOUT_TIPS
      };
      (hostContext as common.UIAbilityContext).startAbility(want).catch(() => {
        this.githubMessage = '未能打开系统浏览器，请手动访问：' + GITHUB_REPO_URL;
      });
    } catch (error) {
      this.githubMessage = '未能打开系统浏览器，请手动访问：' + GITHUB_REPO_URL;
    }
  }

  private async exportLog(): Promise<void> {
    if (this.logExporting || this.logFilePath.length === 0) {
      return;
    }
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.exportMessage = '无法获取应用上下文，导出失败。';
      return;
    }
    this.logExporting = true;
    this.exportMessage = '';
    try {
      const uris = await exportAppLog(hostContext as common.UIAbilityContext,
        this.logFilePath, this.logFileName);
      if (uris.length > 0) {
        const cleared = await clearAppLogCache(hostContext as common.UIAbilityContext);
        this.logFilePath = '';
        this.logFileName = '';
        this.logInfo = '';
        this.exportMessage = cleared ? '已导出到所选文件，应用内日志缓存已清理。' :
          '已导出到所选文件，但应用内日志缓存清理失败。';
      } else {
        this.exportMessage = '已取消导出。';
      }
    } catch (error) {
      this.exportMessage = '导出失败，请重试。';
    } finally {
      this.logExporting = false;
    }
  }

  build() {
    Column() {
      Column({ space: 2 }) {
        Text('我的')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        Text(this.versionName.length > 0 ? '应用日志与更新说明 · v' + this.versionName : '应用日志与更新说明')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 12, bottom: 10 })
      .backgroundColor('#FFFFFF')

      Scroll(this.scroller) {
        Column({ space: 12 }) {
          Column({ space: 10 }) {
            Text('日志导出')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1F2937')
              .width('100%')
            Text('生成应用运行日志，可直接分享或导出文本文件，方便排查问题。')
              .fontSize(12)
              .fontColor('#6B7280')
              .width('100%')
            Button(this.logGenerating ? '正在生成...' : '生成应用日志')
              .width('100%')
              .height(40)
              .fontSize(14)
              .fontColor('#FFFFFF')
              .backgroundColor('#0B57D0')
              .enabled(!this.logGenerating && !this.logSharing && !this.logExporting)
              .onClick(() => {
                this.generateLogs();
              })
            if (this.logError.length > 0) {
              Text(this.logError)
                .fontSize(12)
                .fontColor('#B45309')
                .width('100%')
            }
            if (this.logInfo.length > 0) {
              Text(this.logInfo)
                .fontSize(12)
                .fontColor('#15803D')
                .width('100%')
            }
            if (this.logFilePath.length > 0) {
              Button(this.logSharing ? '正在分享...' : '直接分享')
                .width('100%')
                .height(40)
                .fontSize(14)
                .fontColor('#FFFFFF')
                .backgroundColor('#0B57D0')
                .enabled(!this.logSharing && !this.logExporting)
                .onClick(() => {
                  this.shareLog();
                })
              Button(this.logExporting ? '正在导出...' : '导出到文件')
                .width('100%')
                .height(40)
                .fontSize(14)
                .fontColor('#0B57D0')
                .backgroundColor('#EDF3FF')
                .enabled(!this.logExporting && !this.logSharing)
                .onClick(() => {
                  this.exportLog();
                })
            }
            if (this.exportMessage.length > 0) {
              Text(this.exportMessage)
                .fontSize(12)
                .fontColor(this.exportMessage.startsWith('已导出') ||
                  this.exportMessage.startsWith('分享面板') ? '#15803D' : '#6B7280')
                .width('100%')
            }
            Text('日志包含应用版本、设备信息和最近 6 小时的运行日志，可能含有访问地址等排查信息，请谨慎分享。直接分享或导出完成后会自动清理应用内日志缓存。')
              .fontSize(11)
              .fontColor('#9CA3AF')
              .width('100%')
              .padding({ top: 2 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)

          Column({ space: 10 }) {
            Row() {
              Text('通知中心')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1F2937')
              Blank()
              if (this.versionName.length > 0) {
                Text('当前版本 v' + this.versionName)
                  .fontSize(12)
                  .fontColor('#6B7280')
              }
            }
            .width('100%')

            Text('应用更新时，开发者会在这里说明改动内容。')
              .fontSize(12)
              .fontColor('#6B7280')
              .width('100%')

            ForEach(APP_UPDATE_NOTES, (note: AppUpdateNote) => {
              Column({ space: 6 }) {
                Row({ space: 8 }) {
                  Text('v' + note.version)
                    .fontSize(11)
                    .fontColor('#0B57D0')
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .backgroundColor('#EDF3FF')
                    .borderRadius(10)
                  Text(note.date)
                    .fontSize(11)
                    .fontColor('#6B7280')
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Text(note.title)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#1F2937')
                  .width('100%')

                ForEach(note.points, (point: string) => {
                  Row({ space: 6 }) {
                    Text('•')
                      .fontSize(12)
                      .fontColor('#6B7280')
                    Text(point)
                      .fontSize(12)
                      .fontColor('#4B5563')
                      .lineHeight(18)
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Top)
                }, (point: string, index: number) => index + ':' + point)
              }
              .width('100%')
              .padding({ top: 8 })
            }, (note: AppUpdateNote) => note.version + note.date + note.title)

            Button('打开 GitHub 仓库')
              .width('100%')
              .height(40)
              .fontSize(14)
              .fontColor('#0B57D0')
              .backgroundColor('#EDF3FF')
              .onClick(() => {
                this.openGithubRepository();
              })

            if (this.githubMessage.length > 0) {
              Text(this.githubMessage)
                .fontSize(12)
                .fontColor('#6B7280')
                .width('100%')
            }

            Text('后续版本更新后，新的更新说明会继续显示在这里。')
              .fontSize(11)
              .fontColor('#9CA3AF')
              .width('100%')
              .padding({ top: 4, bottom: 4 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 16 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
