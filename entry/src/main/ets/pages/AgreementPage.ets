import { router } from '@kit.ArkUI';
import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { DatabaseManager } from '../model/DatabaseManager';
import { AgreementViewModel } from '../viewmodel/AgreementViewModel';
import { AgreementItem } from '../model/AgreementModel';

@Entry
@Component
struct AgreementPage {
  private dbManager: DatabaseManager = DatabaseManager.getInstance();
  private viewModel: AgreementViewModel = new AgreementViewModel();
  private scroller: Scroller = new Scroller();
  @State expandedIndex: number = -1;

  async aboutToAppear(): Promise<void> {
    let context: Context = this.getUIContext().getHostContext() as Context;
    await this.viewModel.loadLicenseText(context);
    this.scroller.scrollToIndex(1);
  }

  build() {
    Column() {
      Column() {
        Text('请阅读并同意以下协议')
          .fontSize(12)
          .fontColor('#AAAAAA')
          .margin({ top: 16, bottom: 6 })

        ArcList({ scroller: this.scroller }) {
          ForEach(this.viewModel.items, (item: AgreementItem, index: number) => {
            ArcListItem() {
              this.buildAgreementItem(item, index)
            }
            .width('100%')
            .autoScale(false)
          }, (item: AgreementItem, index: number) => index.toString())
        }
        .width('100%')
        .height(0)
        .layoutWeight(1)
        .space(LengthMetrics.vp(4))
        .focusable(true)
        .focusOnTouch(true)
        .defaultFocus(true)
        .scrollBar(BarState.Off)

        Row() {
          Button('拒绝')
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor('#444444')
            .width('46%')
            .height(24)
            .borderRadius(12)
            .onClick(() => {
              this.onDecline();
            })
          Button('同意')
            .fontSize(10)
            .fontColor('#C0B8E0')
            .backgroundColor(Color.White)
            .width('46%')
            .height(24)
            .borderRadius(12)
            .onClick(() => {
              this.onAgree();
            })
        }
        .width('70%')
        .justifyContent(FlexAlign.SpaceBetween)
        .margin({ bottom: 24 })
      }
      .width('70%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  buildAgreementItem(item: AgreementItem, index: number) {
    Column() {
      Row() {
        Text(item.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
          .layoutWeight(1)
        Text(this.expandedIndex === index ? '▲' : '▼')
          .fontSize(12)
          .fontColor('#888888')
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })

      if (this.expandedIndex === index) {
        Text(item.content)
          .fontSize(11)
          .fontColor('#CCCCCC')
          .width('100%')
          .padding({ left: 12, right: 12, bottom: 8 })
          .maxLines(999)
      }
    }
    .width('100%')
    .onClick(() => {
      this.expandedIndex = this.expandedIndex === index ? -1 : index;
    })
  }

  async onAgree(): Promise<void> {
    await this.dbManager.setAgreementStatus(true);
    router.replaceUrl({ url: 'pages/Index' });
  }

  onDecline(): void {
    let context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.terminateSelf();
  }
}
