import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { TotpAccount, TotpAccountManager, TotpAlgorithm, base32Decode } from '../model/TotpModel';
import { markRefresh } from '../model/RefreshNotifier';

const ALGORITHM_NAMES: string[] = ['SHA1', 'SHA256', 'SHA512'];
const ALGORITHM_VALUES: TotpAlgorithm[] = [TotpAlgorithm.SHA1, TotpAlgorithm.SHA256, TotpAlgorithm.SHA512];
const DIGIT_OPTIONS: number[] = [6, 8];
const PERIOD_OPTIONS: number[] = [15, 30, 60];

@Entry
@Component
struct EditAccountPage {
  private accountManager: TotpAccountManager = TotpAccountManager.getInstance();
  @State accountId: number = 0;
  @State isEdit: boolean = false;
  @State title: string = '添加账户';
  @State name: string = '';
  @State issuer: string = '';
  @State secret: string = '';
  @State algorithmIndex: number = 0;
  @State digitsIndex: number = 0;
  @State periodIndex: number = 1;
  @State importUrl: string = '';

  async aboutToAppear(): Promise<void> {
    await this.accountManager.initDb(this.getUIContext().getHostContext() as Context);
    let params: Record<string, Object> = router.getParams() as Record<string, Object>;
    if (params !== undefined && params !== null) {
      let idVal: Object = params['id'];
      if (idVal !== undefined && idVal !== null) {
        let id: number = idVal as number;
        if (id > 0) {
          this.accountId = id;
          this.isEdit = true;
          this.title = '编辑账户';
          await this.loadAccount(id);
        }
      }
    }
  }

  async loadAccount(id: number): Promise<void> {
    let account: TotpAccount | null = await this.accountManager.getAccount(id);
    if (account !== null) {
      this.name = account.name;
      this.issuer = account.issuer;
      this.secret = account.secret;
      this.algorithmIndex = account.algorithm;
      this.digitsIndex = account.digits === 8 ? 1 : 0;
      this.periodIndex = account.period === 15 ? 0 : (account.period === 60 ? 2 : 1);
    }
  }

  build() {
    Scroll() {
      Column() {
        Text(this.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .width('80%')
          .textAlign(TextAlign.Center)
          .margin({ top: 20, bottom: 16 })

        Text('名称').fontSize(11).fontColor('#888888').width('80%').margin({ bottom: 4 })
        TextInput({ text: this.name, placeholder: '请输入名称' })
          .fontSize(14).fontColor(Color.White).backgroundColor('#1A1A2E').width('80%').height(40).borderRadius(8)
          .padding({ left: 12, right: 12 }).onChange((v: string) => { this.name = v; }).margin({ bottom: 12 })

        Text('发行方').fontSize(11).fontColor('#888888').width('80%').margin({ bottom: 4 })
        TextInput({ text: this.issuer, placeholder: '请输入发行方' })
          .fontSize(14).fontColor(Color.White).backgroundColor('#1A1A2E').width('80%').height(40).borderRadius(8)
          .padding({ left: 12, right: 12 }).onChange((v: string) => { this.issuer = v; }).margin({ bottom: 12 })

        Text('密钥').fontSize(11).fontColor('#888888').width('80%').margin({ bottom: 4 })
        TextInput({ text: this.secret, placeholder: '请输入密钥' })
          .fontSize(14).fontColor(Color.White).backgroundColor('#1A1A2E').width('80%').height(40).borderRadius(8)
          .padding({ left: 12, right: 12 }).onChange((v: string) => { this.secret = v; }).margin({ bottom: 12 })

        Button() {
          Row() {
            Text('算法')
              .fontSize(13)
              .fontColor('#AAAAAA')
            Text(ALGORITHM_NAMES[this.algorithmIndex])
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#C0B8E0')
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
        }
        .type(ButtonType.Normal)
        .backgroundColor('#1A1A2E')
        .width('80%')
        .height(44)
        .borderRadius(8)
        .onClick(() => {
          this.algorithmIndex = (this.algorithmIndex + 1) % ALGORITHM_NAMES.length;
        })
        .margin({ bottom: 12 })

        Button() {
          Row() {
            Text('位数')
              .fontSize(13)
              .fontColor('#AAAAAA')
            Text(DIGIT_OPTIONS[this.digitsIndex].toString())
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#C0B8E0')
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
        }
        .type(ButtonType.Normal)
        .backgroundColor('#1A1A2E')
        .width('80%')
        .height(44)
        .borderRadius(8)
        .onClick(() => {
          this.digitsIndex = (this.digitsIndex + 1) % DIGIT_OPTIONS.length;
        })
        .margin({ bottom: 12 })

        Button() {
          Row() {
            Text('周期')
              .fontSize(13)
              .fontColor('#AAAAAA')
            Text(PERIOD_OPTIONS[this.periodIndex].toString() + 's')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#C0B8E0')
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .padding({ left: 12, right: 12 })
        }
        .type(ButtonType.Normal)
        .backgroundColor('#1A1A2E')
        .width('80%')
        .height(44)
        .borderRadius(8)
        .onClick(() => {
          this.periodIndex = (this.periodIndex + 1) % PERIOD_OPTIONS.length;
        })
        .margin({ bottom: 20 })

        Text('快速导入')
          .fontSize(11)
          .fontColor('#888888')
          .width('80%')
          .margin({ bottom: 4 })

        TextInput({ text: this.importUrl, placeholder: 'otpauth://totp/...' })
          .fontSize(14)
          .fontColor(Color.White)
          .backgroundColor('#1A1A2E')
          .width('80%')
          .height(40)
          .borderRadius(8)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.importUrl = value;
          })

        Button('解析导入')
          .fontSize(13)
          .fontColor('#C0B8E0')
          .backgroundColor('#1A1A2E')
          .width('65%')
          .height(36)
          .borderRadius(18)
          .onClick(() => {
            this.doImport();
          })
          .margin({ top: 8, bottom: 12 })

        Row() {
          Button('保存')
            .fontSize(14)
            .fontColor(Color.White)
            .backgroundColor('#C0B8E0')
            .width('42%')
            .height(40)
            .borderRadius(20)
            .onClick(() => {
              this.onSave();
            })
          Button('取消')
            .fontSize(14)
            .fontColor('#888888')
            .backgroundColor('#333333')
            .width('42%')
            .height(40)
            .borderRadius(20)
            .onClick(() => {
              router.back();
            })
        }
        .width('80%')
        .justifyContent(FlexAlign.SpaceEvenly)
        .margin({ bottom: 24 })

      Button('疑难解答')
        .fontSize(13)
        .fontColor('#C0B8E0')
        .backgroundColor('#1A1A2E')
        .width('65%')
        .height(36)
        .borderRadius(18)
        .onClick(() => {
          router.pushUrl({ url: 'pages/TroubleshootingPage' });
        })
        .margin({ bottom: 24 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .scrollBar(BarState.Off)
  }

  doImport(): void {
    let url: string = this.importUrl.trim();
    if (url === '') {
      promptAction.showToast({ message: '请输入链接' });
      return;
    }
    if (url.indexOf('otpauth://totp/') !== 0) {
      promptAction.showToast({ message: '格式错误，需以 otpauth://totp/ 开头' });
      return;
    }
    let pathAndQuery: string = url.substring(15);
    let queryIdx: number = pathAndQuery.indexOf('?');
    if (queryIdx < 0) {
      promptAction.showToast({ message: '链接无参数' });
      return;
    }
    let label: string = pathAndQuery.substring(0, queryIdx);
    let query: string = pathAndQuery.substring(queryIdx + 1);
    let parsedName: string = label;
    let parsedIssuer: string = '';
    let colonIdx: number = label.indexOf(':');
    if (colonIdx > 0) {
      parsedIssuer = label.substring(0, colonIdx);
      parsedName = label.substring(colonIdx + 1);
    }
    let parsedSecret: string = '';
    let parsedAlg: TotpAlgorithm = TotpAlgorithm.SHA1;
    let parsedDigits: number = 6;
    let parsedPeriod: number = 30;
    let pairs: string[] = query.split('&');
    for (let i = 0; i < pairs.length; i++) {
      let eqIdx: number = pairs[i].indexOf('=');
      if (eqIdx < 0) {
        continue;
      }
      let k: string = pairs[i].substring(0, eqIdx);
      let v: string = decodeURIComponent(pairs[i].substring(eqIdx + 1));
      if (k === 'secret') {
        parsedSecret = v;
      } else if (k === 'issuer') {
        parsedIssuer = v;
      } else if (k === 'algorithm') {
        if (v === 'SHA256') {
          parsedAlg = TotpAlgorithm.SHA256;
        } else if (v === 'SHA512') {
          parsedAlg = TotpAlgorithm.SHA512;
        }
      } else if (k === 'digits') {
        let d: number = Number.parseInt(v);
        if (d === 8) {
          parsedDigits = 8;
        }
      } else if (k === 'period') {
        let p: number = Number.parseInt(v);
        if (p > 0) {
          parsedPeriod = p;
        }
      }
    }
    if (parsedSecret === '') {
      promptAction.showToast({ message: '密钥缺失' });
      return;
    }
    this.name = parsedName;
    this.issuer = parsedIssuer;
    this.secret = parsedSecret;
    this.algorithmIndex = parsedAlg;
    this.digitsIndex = parsedDigits === 8 ? 1 : 0;
    this.periodIndex = parsedPeriod === 15 ? 0 : (parsedPeriod === 60 ? 2 : 1);
  }

  async onSave(): Promise<void> {
    if (this.name.trim() === '') {
      promptAction.showToast({ message: '名称不能为空' });
      return;
    }
    if (this.secret.trim() === '') {
      promptAction.showToast({ message: '密钥不能为空' });
      return;
    }
    let decoded: Uint8Array = base32Decode(this.secret.trim());
    if (decoded.length === 0) {
      promptAction.showToast({ message: '密钥格式无效' });
      return;
    }
    let account: TotpAccount = new TotpAccount();
    account.name = this.name.trim();
    account.issuer = this.issuer.trim();
    account.secret = this.secret.trim();
    account.algorithm = ALGORITHM_VALUES[this.algorithmIndex];
    account.digits = DIGIT_OPTIONS[this.digitsIndex];
    account.period = PERIOD_OPTIONS[this.periodIndex];

    let result: number = 0;
    if (this.isEdit) {
      await this.accountManager.updateAccount(this.accountId, account);
    } else {
      result = await this.accountManager.addAccount(account);
    }
    if (result < 0 && !this.isEdit) {
      promptAction.showToast({ message: '保存失败，请重试' });
    } else {
      let currentVal: number | undefined = AppStorage.get<number>('refreshCounter');
      AppStorage.set('refreshCounter', (currentVal !== undefined ? currentVal : 0) + 1);
      markRefresh();
      router.back();
    }
  }

  async onDelete(): Promise<void> {
    AlertDialog.show({
      title: '确认删除',
      message: '确定删除此账户？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '删除',
        fontColor: '#FF6666',
        action: () => {
          this.doDelete();
        }
      }
    });
  }

  async doDelete(): Promise<void> {
    await this.accountManager.deleteAccount(this.accountId);
    markRefresh();
    router.back();
  }
}
