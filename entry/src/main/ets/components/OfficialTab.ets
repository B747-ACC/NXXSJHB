import { common, Want, wantConstant } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  CET_REGISTER_URL,
  CET_SCORE_URL,
  NCRE_REGISTER_URL,
  NCRE_SCORE_URL,
  NTCE_REGISTER_URL,
  NTCE_SCORE_URL,
  PSC_REGISTER_URL,
  PSC_SCORE_URL,
  TEM_SCORE_INFO_URL,
  TEM_URL
} from '../common/AppConfig';

/**
 * 官网页签：只放国家级考试的官方入口。
 * 点击后交给系统浏览器打开，报名/查分页面由考试院官网提供（含验证码、跳转、下载等）。
 * 普通话准考证号查询不直接跳外链，而是进入站内四步图文指引。
 */
@Component
export struct OfficialTab {
  @State tip: string = '';
  @Prop @Watch('onResetRequested') resetTick: number = 0;
  private scroller: Scroller = new Scroller();

  onResetRequested(): void {
    if (this.resetTick <= 0) {
      return;
    }
    this.tip = '';
    try {
      this.scroller.scrollEdge(Edge.Top);
    } catch (error) {}
  }

  private async openWebsite(url: string, name: string): Promise<void> {
    const hostContext = this.getUIContext().getHostContext();
    if (!hostContext) {
      this.tip = '无法获取页面上下文，请手动在浏览器中搜索“' + name + '”。';
      return;
    }
    const context = hostContext as common.UIAbilityContext;
    try {
      const want: Want = {
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: url,
        flags: wantConstant.Flags.FLAG_START_WITHOUT_TIPS
      };
      await context.startAbility(want);
      this.tip = '';
    } catch (error) {
      this.tip = '未能打开系统浏览器，请手动访问：' + name;
      hilog.error(0x0000, 'CampusOfficial', 'open browser failed: %{public}s', JSON.stringify(error) ?? '');
    }
  }

  private openPscTicketGuide(): void {
    this.tip = '';
    try {
      this.getUIContext().getRouter().pushUrl({
        url: 'pages/PscTicketGuide'
      }).catch((error: Error) => {
        this.tip = '无法打开准考证号查询指引，请重试。';
        hilog.error(0x0000, 'CampusOfficial', 'open psc guide failed: %{public}s', JSON.stringify(error) ?? '');
      });
    } catch (error) {
      this.tip = '无法打开准考证号查询指引，请重试。';
      hilog.error(0x0000, 'CampusOfficial', 'open psc guide failed: %{public}s', JSON.stringify(error) ?? '');
    }
  }

  @Builder
  linkCard(title: string, subtitle: string, tag: string, tagColor: string, url: string, name: string) {
    Row() {
      Text(tag)
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
        .width(50)
        .height(40)
        .backgroundColor(tagColor)
        .borderRadius(10)
      Column({ space: 3 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
        Text(subtitle)
          .fontSize(12)
          .fontColor('#6B7280')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      Text('›')
        .fontSize(24)
        .fontColor('#9CA3AF')
    }
    .width('100%')
    .padding({ left: 14, right: 12, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .onClick(() => {
      this.openWebsite(url, name);
    })
  }

  @Builder
  ticketGuideCard() {
    Row() {
      Text('PSC')
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
        .width(50)
        .height(40)
        .backgroundColor('#6D28D9')
        .borderRadius(10)
      Column({ space: 3 }) {
        Text('普通话准考证号查询')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1F2937')
        Text('四步图文指引 · 扫码关注公众号')
          .fontSize(12)
          .fontColor('#6B7280')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
      Text('›')
        .fontSize(24)
        .fontColor('#9CA3AF')
    }
    .width('100%')
    .padding({ left: 14, right: 12, top: 12, bottom: 12 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .onClick(() => {
      this.openPscTicketGuide();
    })
  }

  build() {
    Column() {
      Column({ space: 2 }) {
        Text('官网')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1F2937')
        Text('考试官网入口')
          .fontSize(12)
          .fontColor('#6B7280')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 12, bottom: 10 })
      .backgroundColor('#FFFFFF')

      if (this.tip.length > 0) {
        Text(this.tip)
          .fontSize(12)
          .fontColor('#B45309')
          .width('100%')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .backgroundColor('#FFF7E6')
      }

      Scroll(this.scroller) {
        Column({ space: 10 }) {
          Text('全国大学英语四、六级考试（CET）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#4B5563')
            .width('100%')
            .padding({ top: 6, bottom: 2 })
          this.linkCard('四六级报名', '全国大学英语四、六级考试报名网', 'CET', '#0B57D0',
            CET_REGISTER_URL, '全国大学英语四、六级考试报名网')
          this.linkCard('四六级成绩查询', '中国教育考试网 CET 成绩查询', 'CET', '#0B57D0',
            CET_SCORE_URL, '中国教育考试网 CET 成绩查询')

          Text('中小学教师资格考试（NTCE）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#4B5563')
            .width('100%')
            .padding({ top: 14, bottom: 2 })
          this.linkCard('教资报名', '中小学教师资格考试报名系统', 'NTCE', '#B45309',
            NTCE_REGISTER_URL, '中小学教师资格考试报名系统')
          this.linkCard('教资成绩查询', '中国教育考试网中小学教师资格考试成绩查询', 'NTCE', '#B45309',
            NTCE_SCORE_URL, '中国教育考试网中小学教师资格考试成绩查询')

          Text('全国计算机等级考试（NCRE）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#4B5563')
            .width('100%')
            .padding({ top: 14, bottom: 2 })
          this.linkCard('计算机等级报名', '全国计算机等级考试报名网（南晓设考点）', 'NCRE', '#0F766E',
            NCRE_REGISTER_URL, '全国计算机等级考试报名网')
          this.linkCard('计算机等级成绩查询', '中国教育考试网 NCRE 成绩查询', 'NCRE', '#0F766E',
            NCRE_SCORE_URL, '中国教育考试网 NCRE 成绩查询')

          Text('普通话水平测试（PSC）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#4B5563')
            .width('100%')
            .padding({ top: 14, bottom: 2 })
          this.linkCard('普通话报名', '江苏省普通话水平测试在线报名系统', 'PSC', '#6D28D9',
            PSC_REGISTER_URL, '江苏省普通话水平测试在线报名系统')
          this.ticketGuideCard()
          this.linkCard('普通话成绩查询', '国家普通话水平测试网 · 成绩查询', 'PSC', '#6D28D9',
            PSC_SCORE_URL, '国家普通话水平测试网成绩查询')

          Text('全国高等学校英语专业四、八级考试（TEM）')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor('#4B5563')
            .width('100%')
            .padding({ top: 14, bottom: 2 })
          this.linkCard('专四专八报名', '全国高等学校英语专业四、八级考试官网', 'TEM', '#0B57D0',
            TEM_URL, '全国高等学校英语专业四、八级考试官网')
          this.linkCard('专四专八成绩说明', '成绩由考点院校发布 · 官方说明', 'TEM', '#0B57D0',
            TEM_SCORE_INFO_URL, '全国高等学校英语专业四、八级考试成绩说明')

          Text('点击入口将打开系统浏览器访问官方网站。报名时间、缴费和成绩以考试院官网通知为准；专四专八仅限英语专业，成绩由考点院校发布。')
            .fontSize(11)
            .fontColor('#9CA3AF')
            .width('100%')
            .padding({ top: 8, bottom: 16 })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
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
