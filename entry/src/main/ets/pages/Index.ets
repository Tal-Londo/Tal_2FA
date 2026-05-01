import { common } from '@kit.AbilityKit';
import { ArcSwiper, ArcSwiperAttribute, ArcSwiperController, ArcDotIndicator, ArcDirection } from '@kit.ArkUI';
import { ViewPage } from './ViewPage';
import { ManagePage } from './ManagePage';
import { SettingsPage } from './SettingsPage';

@Entry
@Component
struct Index {
  private swiperController: ArcSwiperController = new ArcSwiperController();
  @State currentIndex: number = 0;

  build() {
    ArcSwiper(this.swiperController) {
      ViewPage()
      ManagePage()
      SettingsPage()
    }
    .indicator(
      new ArcDotIndicator()
        .arcDirection(ArcDirection.SIX_CLOCK_DIRECTION)
        .itemColor(Color.Gray)
        .selectedItemColor(Color.White)
    )
    .onChange((index: number) => {
      this.currentIndex = index;
    })
    .onAnimationStart((index: number, targetIndex: number, event: SwiperAnimationEvent) => {
      if (index === 0 && targetIndex === 0 && event.currentOffset > 0) {
        let ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
        ctx.moveAbilityToBackground();
      }
    })
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}
