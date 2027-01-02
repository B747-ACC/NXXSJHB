import { BathTab } from './BathTab';
import { LaundryTab } from './LaundryTab';

/**
 * 洗涤页：把原来的“洗澡”“洗衣”两个底部页签合并为一个页签。
 * 两个栏目各自可以折叠；栏目状态用 Visibility 保留，折叠后不会销毁内部 WebView。
 */
@Component
export struct WashTab {
  @Prop @Watch('onResetRequested') resetTick: number = 0;
  onLaundryVisibilityChange: (visible: boolean) => void = () => {};
  @State bathExpanded: boolean = true;
  @State laundryExpanded: boolean = true;
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.onLaundryVisibilityChange(this.laundryExpanded);
  }

  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    try {
      this.scroller.scrollEdge(Edge.Top);
    } catch (error) {}
  }

  private toggleBath(): void {
    this.bathExpanded = !this.bathExpanded;
  }

  private toggleLaundry(): void {
    this.laundryExpanded = !this.laundryExpanded;
    this.onLaundryVisibilityChange(this.laundryExpanded);
  }

  @Builder
  bathHeader() {
    Row() {
      Text('🚿')
        .fontSize(22)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor('#EAF2FF')
        .borderRadius(11)
      Column({ space: 2 }) {
        Text('洗澡')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111827')
        Text('乐校通 · 支付宝小程序')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 11 })
      Text(this.bathExpanded ? '收起' : '展开')
        .fontSize(12)
        .fontColor('#0B57D0')
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .backgroundColor('#EDF3FF')
        .borderRadius(13)
    }
    .width('100%')
    .padding({ left: 14, right: 12, top: 11, bottom: 11 })
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .onClick(() => {
      this.toggleBath();
    })
  }

  @Builder
  laundryHeader() {
    Row() {
      Text('🧺')
        .fontSize(22)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .backgroundColor('#EAF2FF')
        .borderRadius(11)
      Column({ space: 2 }) {
        Text('洗衣')
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111827')
        Text('胖乖生活 · 订单与空闲机位')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 11 })
      Text(this.laundryExpanded ? '收起' : '展开')
        .fontSize(12)
        .fontColor('#0B57D0')
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .backgroundColor('#EDF3FF')
        .borderRadius(13)
    }
    .width('100%')
    .padding({ left: 14, right: 12, top: 11, bottom: 11 })
    .backgroundColor('#FFFFFF')
    .borderRadius(14)
    .onClick(() => {
      this.toggleLaundry();
    })
  }

  build() {
    Column() {
      Column({ space: 2 }) {
        Text('洗涤')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        Text('洗澡与洗衣')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 12, bottom: 10 })
      .backgroundColor('#FFFFFF')

      Scroll(this.scroller) {
        Column({ space: 10 }) {
          this.bathHeader()
          Column() {
            BathTab({ resetTick: this.resetTick })
          }
          .width('100%')
          .visibility(this.bathExpanded ? Visibility.Visible : Visibility.None)

          this.laundryHeader()
          Column() {
            LaundryTab({ resetTick: this.resetTick })
          }
          .width('100%')
          .visibility(this.laundryExpanded ? Visibility.Visible : Visibility.None)
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 24 })
        .alignItems(HorizontalAlign.Start)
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
