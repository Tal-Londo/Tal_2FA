import { router } from '@kit.ArkUI';
import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { DatabaseManager } from '../model/DatabaseManager';
import { ConfigManager } from '../model/ConfigManager';
import { TotpAccount, TotpAccountManager } from '../model/TotpModel';

@Component
export struct SettingsPage {
  private dbManager: DatabaseManager = DatabaseManager.getInstance();
  private configManager: ConfigManager = ConfigManager.getInstance();
  private accountManager: TotpAccountManager = TotpAccountManager.getInstance();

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
}
