import { common, Want, wantConstant } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BATH_DEEP_LINK, BATH_LXT_ALIPAY_URI } from '../common/AppConfig';

@Component
export struct BathTab {
  @State tip: string = '';
  @Prop @Watch('onResetRequested') resetTick: number = 0;

  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    this.tip = '';
  }

  // 只调起官方入口（乐校通支付宝小程序）：登录、选设备、开阀、支付都在官方小程序里完成。
  private async openOfficialEntry(uri: string, appName: string, bundleName: string): Promise<void> {
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.tip = '无法获取页面上下文，请手动打开' + appName + '。';
      return;
    }
    const context: common.UIAbilityContext = hostContext as common.UIAbilityContext;
    try {
      const want: Want = {
        bundleName: bundleName,
        action: 'ohos.want.action.viewData',
        uri: uri,
        flags: wantConstant.Flags.FLAG_START_WITHOUT_TIPS
      };
      await context.startAbility(want);
      this.tip = '';
    } catch (error) {
      this.tip = '未能打开' + appName + '，请确认已安装支付宝，或在支付宝里搜索“乐校通”小程序。';
      hilog.error(0x0000, 'CampusHub', 'startAbility failed: %{public}s', JSON.stringify(error) ?? '');
    }
  }

  private async openBathApp(): Promise<void> {
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.tip = '无法获取页面上下文，请改用微信/支付宝小程序。';
      return;
    }
    const context: common.UIAbilityContext = hostContext as common.UIAbilityContext;
    try {
      await context.openLink(BATH_DEEP_LINK, { appLinkingOnly: false });
    } catch (error) {
      this.tip = '未能打开乐校通，请改用微信/支付宝小程序。';
      hilog.error(0x0000, 'CampusHub', 'openLink failed: %{public}s', JSON.stringify(error) ?? '');
    }
  }

  build() {
    Column({ space: 14 }) {
        // 声明卡片
          Row({ space: 12 }) {
            Stack() {
              Text('i')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#0B57D0')
            }
            .width(26)
            .height(26)
            .borderRadius(13)
            .backgroundColor('#E3EEFF')
            .margin({ top: 1 })

            Text('因乐校通在鸿蒙NEXT上没有可嵌入的公开H5，所以无法从本应用直接获取详情信息。若需要乐校通服务请点击“一键打开官方入口”进入小程序。因乐校通微信拒绝提供端口，故本应用不提供对应跳转。')
              .fontSize(14)
              .lineHeight(23)
              .fontColor('#4B5563')
              .layoutWeight(1)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFFFFF')
          .borderRadius(18)
          .alignItems(VerticalAlign.Top)

          // 入口卡片
          Column({ space: 14 }) {
            Row({ space: 12 }) {
              Stack() {
                Text('🚿')
                  .fontSize(22)
              }
              .width(46)
              .height(46)
              .borderRadius(15)
              .backgroundColor('#E8F1FF')

              Column({ space: 3 }) {
                Text('一键打开官方入口')
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#111827')
                Text('支付宝小程序，一键直达')
                  .fontSize(12)
                  .fontColor('#6B7280')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Text('登录、选设备、开阀和支付都由官方完成，本应用不读取账号、不代填、不代付。')
              .fontSize(13)
              .lineHeight(21)
              .fontColor('#6B7280')

            Button('打开乐校通（支付宝）')
              .width('100%')
              .height(48)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF')
              .backgroundColor('#0B57D0')
              .borderRadius(24)
              .shadow({ radius: 14, color: '#2A0B57D0', offsetX: 0, offsetY: 6 })
              .onClick(() => {
                this.openOfficialEntry(BATH_LXT_ALIPAY_URI, '乐校通', 'com.alipay.mobile.client');
              })
          }
          .width('100%')
          .padding(18)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .alignItems(HorizontalAlign.Start)
          .shadow({ radius: 18, color: '#12000000', offsetX: 0, offsetY: 6 })

          if (BATH_DEEP_LINK.length > 0) {
            Button('打开乐校通')
              .width('100%')
              .height(46)
              .fontSize(15)
              .onClick(() => {
                this.openBathApp();
              })
          }

          if (this.tip.length > 0) {
            Text(this.tip)
              .fontSize(13)
              .fontColor('#B45309')
              .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 4, right: 4, top: 8, bottom: 14 })
        .backgroundColor('#F5F6F8')
        .alignItems(HorizontalAlign.Start)
  }
}
