import { router } from '@kit.ArkUI';

@Entry
@Component
struct QrcodePage {
  @State imageRes: Resource = $r('app.media.qrcode_zhiyue');

  aboutToAppear(): void {
    let params: Record<string, string> = router.getParams() as Record<string, string>;
    let key: string = params['imageKey'];
    if (key === 'zhiyue') {
      this.imageRes = $r('app.media.qrcode_zhiyue');
    } else if (key === 'tal') {
      this.imageRes = $r('app.media.qrcode_tal');
    } else if (key === 'sponsor') {
      this.imageRes = $r('app.media.qrcode_sponsor');
    }
  }

  build() {
    Column() {
      Image(this.imageRes)
        .width('75%')
        .objectFit(ImageFit.Contain)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FF0F0F11')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
