import { router } from '@kit.ArkUI';
import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { pasteboard, BusinessError } from '@kit.BasicServicesKit';
import { DatabaseManager } from '../model/DatabaseManager';
import { ConfigManager } from '../model/ConfigManager';
import { TotpAccount, TotpAccountManager } from '../model/TotpModel';

interface ExportAccount {
  name: string;
  issuer: string;
  secret: string;
  algorithm: number;
  digits: number;
  period: number;
}

interface ExportPayload {
  version: number;
  accounts: ExportAccount[];
}

@Component
export struct SettingsPage {
  private dbManager: DatabaseManager = DatabaseManager.getInstance();
  private configManager: ConfigManager = ConfigManager.getInstance();
  private accountManager: TotpAccountManager = TotpAccountManager.getInstance();
  private importDialogController: CustomDialogController = new CustomDialogController({
    builder: ImportPasteDialog(),
    autoCancel: true,
    alignment: DialogAlignment.Center,
    customStyle: true
  });

  async aboutToAppear(): Promise<void> {
    let context: Context = this.getUIContext().getHostContext() as Context;
    await this.configManager.initDb(context);
    await this.accountManager.initDb(context);
  }

  build() {
    ArcList() {
      ArcListItem() {
        Column() {
          Image($r('app.media.startIcon'))
            .width(72)
            .height(72)
            .objectFit(ImageFit.Contain)
          Text('Tal·2FA')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 16, bottom: 12 })
      }
      .width('82%')

      ArcListItem() {
        Column() {
          Text('开源地址')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Text('https://github.com/Tal-Londo/Tal_2FA')
            .fontSize(10)
            .fontColor('#4DA6FF')
            .margin({ top: 2 })
          Text('欢迎点 Star ⭐')
            .fontSize(10)
            .fontColor('#CCCCCC')
            .margin({ top: 2 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 10, bottom: 10 })
      }
      .width('82%')

      ArcListItem() {
        Column() {
          Text('本应用属于[织月计划]系列应用')
            .fontSize(12)
            .fontColor(Color.White)
          Text('https://zhiyue.qiumingsanyu.top/')
            .fontSize(10)
            .fontColor('#4DA6FF')
            .margin({ top: 2 })
          Row() {
            Text('官方QQ群：1087366295')
              .fontSize(10)
              .fontColor('#4DA6FF')
            SymbolGlyph($r('sys.symbol.chevron_forward'))
              .fontSize(10)
              .fontColor(['#4DA6FF'])
          }
          .margin({ top: 2 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/QrcodePage', params: { imageKey: 'zhiyue' } });
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 10, bottom: 10 })
      }
      .width('82%')

      ArcListItem() {
        Column() {
          Text('本应用包含在[塔尔隆德]计划')
            .fontSize(12)
            .fontColor(Color.White)
          Text('https://github.com/Tal-Londo')
            .fontSize(10)
            .fontColor('#4DA6FF')
            .margin({ top: 2 })
          Text('想要加入Tal-Londo，共同打造鸿蒙应用？进入QQ群细聊！')
            .fontSize(10)
            .fontColor('#CCCCCC')
            .margin({ top: 2 })
          Row() {
            Text('官方QQ群：584898226')
              .fontSize(10)
              .fontColor('#4DA6FF')
            SymbolGlyph($r('sys.symbol.chevron_forward'))
              .fontSize(10)
              .fontColor(['#4DA6FF'])
          }
          .margin({ top: 2 })
          .onClick(() => {
            router.pushUrl({ url: 'pages/QrcodePage', params: { imageKey: 'tal' } });
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 10, bottom: 10 })
      }
      .width('82%')

      ArcListItem() {
        Column() {
          Text('特坑工作室，一切只为坑！')
            .fontSize(12)
            .fontColor(Color.White)
          Text('欢迎使用TK Studio用爱开发的软件~')
            .fontSize(10)
            .fontColor('#CCCCCC')
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 10, bottom: 10 })
      }
      .width('82%')

      ArcListItem() {
        Row() {
          Text('赞助作者')
            .fontSize(14)
            .fontColor('#FFB347')
          SymbolGlyph($r('sys.symbol.chevron_forward'))
            .fontSize(14)
            .fontColor(['#FFB347'])
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/QrcodePage', params: { imageKey: 'sponsor' } });
        })
      }
      .width('82%')

      ArcListItem() {
        Row() {
          Text($r('app.string.export_data_label'))
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .onClick(() => {
          this.doExportData();
        })
      }
      .width('82%')

      ArcListItem() {
        Row() {
          Text($r('app.string.import_data_label'))
            .fontSize(14)
            .fontColor('#FFB347')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .onClick(() => {
          this.showImportInput();
        })
      }
      .width('82%')

      ArcListItem() {
        Row() {
          Text('重置应用数据')
            .fontSize(14)
            .fontColor('#FF6666')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .onClick(() => {
          this.showResetConfirm();
        })
      }
      .width('82%')

      ArcListItem() {
        Row() {
          Text('撤销同意协议')
            .fontSize(14)
            .fontColor('#FF6666')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .onClick(() => {
          this.showRevokeConfirm();
        })
      }
      .width('82%')

      ArcListItem() {
        Row() {
          Text('致谢')
            .fontSize(14)
            .fontColor(Color.White)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/AcknowledgmentsPage' });
        })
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

  showResetConfirm(): void {
    AlertDialog.show({
      title: '确认重置',
      message: '将删除所有账户数据并撤销协议同意，应用将退出。确定继续？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确定',
        fontColor: '#FF6666',
        action: () => {
          this.doResetData();
        }
      }
    });
  }

  showRevokeConfirm(): void {
    AlertDialog.show({
      title: '确认撤销',
      message: '撤销后下次启动需重新同意协议，应用将退出。确定继续？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确定',
        fontColor: '#FF6666',
        action: () => {
          this.doRevokeAgreement();
        }
      }
    });
  }

  async doResetData(): Promise<void> {
    let accounts: TotpAccount[] = await this.accountManager.getAllAccounts();
    for (let i = 0; i < accounts.length; i++) {
      await this.accountManager.deleteAccount(accounts[i].id);
    }
    await this.configManager.remove('agreement_accepted');
    let context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.terminateSelf();
  }

  async doRevokeAgreement(): Promise<void> {
    await this.dbManager.setAgreementStatus(false);
    let context: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.terminateSelf();
  }

  async doExportData(): Promise<void> {
    let accounts: TotpAccount[] = await this.accountManager.getAllAccounts();
    if (accounts.length === 0) {
      AlertDialog.show({
        title: '无数据可导出',
        message: '没有账户数据可导出',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
      return;
    }
    let exportList: ExportAccount[] = [];
    for (let i = 0; i < accounts.length; i++) {
      let acc: TotpAccount = accounts[i];
      let exp: ExportAccount = {
        name: acc.name,
        issuer: acc.issuer,
        secret: acc.secret,
        algorithm: acc.algorithm,
        digits: acc.digits,
        period: acc.period
      };
      exportList.push(exp);
    }
    let payload: ExportPayload = {
      version: 1,
      accounts: exportList
    };
    let jsonStr: string = JSON.stringify(payload);
    let pasteData: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, jsonStr);
    let systemPasteboard: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
    try {
      await systemPasteboard.setData(pasteData);
      AlertDialog.show({
        title: '导出成功',
        message: '已导出 ' + accounts.length + ' 个账户到剪切板',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      AlertDialog.show({
        title: '导出失败',
        message: e.message,
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
    }
  }

  showImportInput(): void {
    gImportCallback = (text: string): void => {
      this.processPastedText(text);
    };
    this.importDialogController.open();
  }

  processPastedText(text: string): void {
    if (text === undefined || text.length === 0) {
      AlertDialog.show({
        title: '导入失败',
        message: '未输入任何内容',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
      return;
    }
    let payload: ExportPayload;
    try {
      payload = JSON.parse(text) as ExportPayload;
    } catch (err) {
      AlertDialog.show({
        title: '导入失败',
        message: '数据格式无效，请检查粘贴内容是否为导出的JSON数据',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
      return;
    }
    if (payload === undefined || payload === null) {
      AlertDialog.show({
        title: '导入失败',
        message: '数据格式无效，请检查粘贴内容是否为导出的JSON数据',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
      return;
    }
    let accounts: ExportAccount[] = payload.accounts;
    if (accounts === undefined || accounts === null || accounts.length === 0) {
      AlertDialog.show({
        title: '导入失败',
        message: '数据格式无效，请检查粘贴内容是否为导出的JSON数据',
        autoCancel: true,
        alignment: DialogAlignment.Center,
        primaryButton: {
          value: '确定',
          action: () => {
          }
        }
      });
      return;
    }
    this.showImportConfirm(accounts);
  }

  showImportConfirm(accounts: ExportAccount[]): void {
    let count: number = accounts.length;
    AlertDialog.show({
      title: '确认导入',
      message: '在剪切板中找到 ' + count + ' 个账户。导入将覆盖所有现有数据，确定继续？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确定',
        fontColor: '#FFB347',
        action: () => {
          this.doImportAccounts(accounts);
        }
      }
    });
  }

  async doImportAccounts(accounts: ExportAccount[]): Promise<void> {
    let existingAccounts: TotpAccount[] = await this.accountManager.getAllAccounts();
    for (let i = 0; i < existingAccounts.length; i++) {
      await this.accountManager.deleteAccount(existingAccounts[i].id);
    }
    let successCount: number = 0;
    for (let i = 0; i < accounts.length; i++) {
      let exp: ExportAccount = accounts[i];
      let acc: TotpAccount = new TotpAccount();
      acc.name = exp.name;
      acc.issuer = exp.issuer;
      acc.secret = exp.secret;
      acc.algorithm = exp.algorithm;
      acc.digits = exp.digits;
      acc.period = exp.period;
      let newId: number = await this.accountManager.addAccount(acc);
      if (newId >= 0) {
        successCount = successCount + 1;
      }
    }
    AlertDialog.show({
      title: '导入完成',
      message: '成功导入 ' + successCount + ' / ' + accounts.length + ' 个账户',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '确定',
        action: () => {
        }
      }
    });
  }
}

let gImportCallback: (text: string) => void = (text: string): void => {
};

@CustomDialog
struct ImportPasteDialog {
  controller: CustomDialogController;
  @State inputText: string = '';

  build() {
    Column() {
      Text('请粘贴导出的数据')
        .fontSize(14)
        .fontColor(Color.White)
        .margin({ bottom: 10 })
      TextArea({ text: this.inputText, placeholder: '在此处长按粘贴已导出的数据' })
        .width('90%')
        .height(120)
        .fontSize(12)
        .onChange((value: string) => {
          this.inputText = value;
        })
        .margin({ bottom: 12 })
      Row() {
        Button('取消')
          .fontSize(13)
          .layoutWeight(1)
          .backgroundColor('#444444')
          .onClick(() => {
            this.controller.close();
          })
        Button('确定')
          .fontSize(13)
          .layoutWeight(1)
          .backgroundColor('#FFB347')
          .margin({ left: 12 })
          .onClick(() => {
            gImportCallback(this.inputText);
            this.controller.close();
          })
      }
      .width('90%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#1a1a1a')
    .borderRadius(12)
  }
}