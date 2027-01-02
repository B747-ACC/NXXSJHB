import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

/**
 * 普通话准考证号查询指引页。
 * 从“官网”页的查询入口跳转进来，避免直接跳转到公众号外链。
 */
@Entry
@Component
struct PscTicketGuide {
  @State qrPreviewVisible: boolean = false;
  @State qrSaving: boolean = false;
  @State qrSaveMessage: string = '';

  onBackPress(): boolean {
    if (this.qrPreviewVisible) {
      this.closeQrPreview();
      return true;
    }
    return false;
  }

  private openQrPreview(): void {
    this.qrSaveMessage = '';
    this.qrPreviewVisible = true;
  }

  private closeQrPreview(): void {
    if (this.qrSaving) {
      return;
    }
    this.qrPreviewVisible = false;
  }

  private async saveQrToGallery(): Promise<void> {
    if (this.qrSaving) {
      return;
    }
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.qrSaveMessage = '无法获取页面上下文，保存失败。';
      return;
    }
    const context = hostContext as common.UIAbilityContext;
    this.qrSaving = true;
    this.qrSaveMessage = '';
    try {
      const content = context.resourceManager.getRawFileContentSync('psc_ticket_qr.png');
      const helper = photoAccessHelper.getPhotoAccessHelper(context);
      const uri = await helper.createAsset(photoAccessHelper.PhotoType.IMAGE, 'png', {
        title: 'psc-ticket-qr'
      });
      const file = fileIo.openSync(uri, fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.CREATE);
      try {
        fileIo.writeSync(file.fd, content.buffer);
      } finally {
        try {
          fileIo.closeSync(file);
        } catch (error) {}
      }
      this.qrSaveMessage = '二维码已保存到相册';
    } catch (error) {
      this.qrSaveMessage = '保存失败，请重试。';
      hilog.error(0x0000, 'CampusOfficial', 'save qr to gallery failed: %{public}s',
        JSON.stringify(error) ?? '');
    } finally {
      this.qrSaving = false;
    }
  }

  @Builder
  qrPreviewModal() {
    Column() {
      Column() {
        Row() {
          Text('扫码关注公众号')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1F2937')
          Text('×')
            .fontSize(28)
            .fontColor('#9CA3AF')
            .padding({ left: 12, bottom: 4 })
            .onClick(() => {
              this.closeQrPreview();
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Top)

        Text('关注后收到含下载链接的信息')
          .fontSize(12)
          .fontColor('#6B7280')
          .width('100%')
          .margin({ top: 4, bottom: 14 })

        Image($rawfile('psc_ticket_qr.png'))
          .width('78%')
          .aspectRatio(1)
          .objectFit(ImageFit.Contain)
          .borderRadius(10)
          .backgroundColor('#FFFFFF')

        Text('点击下方按钮保存到相册')
          .fontSize(11)
          .fontColor('#9CA3AF')
          .margin({ top: 8 })

        if (this.qrSaveMessage.length > 0) {
          Text(this.qrSaveMessage)
            .fontSize(12)
            .fontColor(this.qrSaveMessage.includes('失败') ? '#B45309' : '#0F766E')
            .margin({ top: 8 })
        }

        Row() {
          SaveButton({
            icon: SaveIconStyle.FULL_FILLED,
            text: SaveDescription.SAVE_TO_GALLERY
          })
            .width('100%')
            .padding(12)
            .onClick((_event: ClickEvent, result: SaveButtonOnClickResult) => {
              if (result === SaveButtonOnClickResult.SUCCESS) {
                this.saveQrToGallery();
              } else {
                this.qrSaveMessage = '未获得相册保存授权';
              }
            })
        }
        .width('100%')
        .margin({ top: 14 })
      }
      .width('84%')
      .padding({ left: 20, right: 20, top: 18, bottom: 20 })
      .backgroundColor('#FFFFFF')
      .borderRadius(22)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('rgba(15,23,42,0.58)')
  }

  build() {
    Stack() {
      Column() {
        Row() {
          Row() {
            Text('‹')
              .fontSize(34)
              .fontColor('#1F2937')
              .lineHeight(34)
          }
          .width(38)
          .height(38)
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.getUIContext().getRouter().back();
          })
          .margin({ right: 6 })

          Column({ space: 2 }) {
            Text('普通话准考证号查询')
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1F2937')
            Text('四步图文指引')
              .fontSize(11)
              .fontColor('#7B8491')
          }
          .layoutWeight(1)
        }
        .width('100%')
        .height(64)
        .padding({ left: 10, right: 16 })
        .backgroundColor('#FFFFFF')

        Scroll() {
          Column({ space: 8 }) {
            Text('请按以下步骤完成查询')
              .fontSize(12)
              .fontColor('#6B7280')
              .width('100%')
              .padding({ top: 4, bottom: 2 })
            Image($rawfile('psc_ticket_step1.png'))
              .width('100%')
              .aspectRatio(574 / 385)
              .objectFit(ImageFit.Contain)
              .borderRadius(12)
              .onClick(() => {
                this.openQrPreview();
              })
            Text('点击二维码可放大、保存到相册')
              .fontSize(11)
              .fontColor('#9CA3AF')
              .width('100%')
              .textAlign(TextAlign.Center)
              .onClick(() => {
                this.openQrPreview();
              })
            Image($rawfile('psc_ticket_step2.png'))
              .width('100%')
              .aspectRatio(548 / 385)
              .objectFit(ImageFit.Contain)
              .borderRadius(12)
            Image($rawfile('psc_ticket_step3.png'))
              .width('100%')
              .aspectRatio(574 / 385)
              .objectFit(ImageFit.Contain)
              .borderRadius(12)
            Image($rawfile('psc_ticket_step4.png'))
              .width('100%')
              .aspectRatio(548 / 385)
              .objectFit(ImageFit.Contain)
              .borderRadius(12)
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 24 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .width('100%')
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6F8')

      if (this.qrPreviewVisible) {
        this.qrPreviewModal()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F6F8')
  }
}
