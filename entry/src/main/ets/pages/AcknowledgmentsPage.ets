import { router } from '@kit.ArkUI';
import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';

@Entry
@Component
struct AcknowledgmentsPage {
  build() {
    ArcList() {
      ArcListItem() {
        Row() {
          Text('致谢')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .width('82%')

      ArcListItem() {
        Column() {
          Text('图标库')
            .fontSize(13)
            .fontColor('#888888')
            .margin({ bottom: 4 })
          Text('aegis-icons')
            .fontSize(14)
            .fontColor('#C0B8E0')
            .margin({ bottom: 2 })
          Text('https://github.com/aegis-icons/aegis-icons')
            .fontSize(10)
            .fontColor('#666666')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 12, right: 12, top: 14, bottom: 14 })
      }
      .width('82%')

      ArcListItem() {
        Column() {
          Text('开发指导')
            .fontSize(13)
            .fontColor('#888888')
            .margin({ bottom: 4 })
          Text('秋冥、烤鱼')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 12, right: 12, top: 14, bottom: 14 })
      }
      .width('82%')

      ArcListItem() {
        Text('Tal Londo系列软件的开发离不开你们的帮助！')
          .fontSize(12)
          .fontColor('#AAAAAA')
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ left: 12, right: 12, top: 20, bottom: 14 })
      }
      .width('82%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .space(LengthMetrics.vp(4))
    .focusable(true)
    .focusOnTouch(true)
    .defaultFocus(true)
    .scrollBar(BarState.Off)
    .padding({ left: 12, right: 12 })
  }
}
