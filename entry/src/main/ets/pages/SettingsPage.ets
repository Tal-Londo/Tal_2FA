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
        Row() {
          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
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
