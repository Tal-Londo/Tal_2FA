import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { DatabaseManager } from '../model/DatabaseManager';

@Entry
@Component
struct SplashPage {
  private dbManager: DatabaseManager = DatabaseManager.getInstance();
  @State routed: boolean = false;

  aboutToAppear(): void {
    AppStorage.setOrCreate('refreshCounter', 0);
    this.checkAgreement();
  }

  async checkAgreement(): Promise<void> {
    let context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    try {
      await this.dbManager.initDb(context);
      let agreed: boolean = await this.dbManager.getAgreementStatus();
      let targetUrl: string = agreed ? 'pages/Index' : 'pages/AgreementPage';
      setTimeout(() => {
        if (!this.routed) {
          this.routed = true;
          router.replaceUrl({ url: targetUrl });
        }
      }, 100);
    } catch (_err) {
      setTimeout(() => {
        if (!this.routed) {
          this.routed = true;
          router.replaceUrl({ url: 'pages/AgreementPage' });
        }
      }, 100);
    }
  }

  build() {
    Column() {
      Image($r('app.media.startIcon'))
        .width(80)
        .height(80)
        .objectFit(ImageFit.Contain)
      Text($r('app.string.app_name'))
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .margin({ top: 16 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
