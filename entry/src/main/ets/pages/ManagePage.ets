import { router } from '@kit.ArkUI';
import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { TotpAccount, TotpAccountManager } from '../model/TotpModel';
import { getIssuerIcon } from '../model/IconHelper';

@Component
export struct ManagePage {
  private accountManager: TotpAccountManager = TotpAccountManager.getInstance();
  @State accounts: TotpAccount[] = [];
  @State version: number = 0;
  private checkId: number = -1;

  async aboutToAppear(): Promise<void> {
    await this.initAndLoad();
    this.checkId = setInterval(() => {
      this.loadAccounts();
    }, 3000);
  }

  aboutToDisappear(): void {
    if (this.checkId !== -1) {
      clearInterval(this.checkId);
      this.checkId = -1;
    }
  }

  async initAndLoad(): Promise<void> {
    await this.accountManager.initDb(this.getUIContext().getHostContext() as Context);
    await this.loadAccounts();
  }

  async loadAccounts(): Promise<void> {
    let list: TotpAccount[] = await this.accountManager.getAllAccounts();
    list.sort((a: TotpAccount, b: TotpAccount) => {
      return a.name.localeCompare(b.name);
    });
    this.accounts = list;
    this.version = this.version + 1;
  }

  build() {
    ArcList() {
      ArcListItem() {
        Row() {
          Text('管理')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .width('82%')

      ArcListItem() {
        this.addButtonBuilder()
      }
      .width('82%')
      .autoScale(false)

      ForEach(this.accounts, (account: TotpAccount, index: number) => {
        ArcListItem() {
          this.buildAccountItem(account)
        }
        .width('82%')
        .swipeAction({
          end: {
            builder: () => {
              this.buildDeleteAction(account)
            },
            actionAreaDistance: 64
          }
        })
      }, (account: TotpAccount, index: number) => this.version.toString() + '_' + index.toString())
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

  @Builder
  addButtonBuilder() {
    Row() {
      Button('+')
        .fontSize(18)
        .fontColor(Color.White)
      .type(ButtonType.Circle)
      .backgroundColor('#C0B8E0')
      .width(36)
      .height(36)
      .onClick(() => {
        router.pushUrl({ url: 'pages/EditAccountPage' });
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 12, bottom: 8 })
  }

  @Builder
  buildAccountItem(account: TotpAccount) {
    Row() {
      if (getIssuerIcon(account.issuer) !== null) {
        Image(getIssuerIcon(account.issuer))
          .width(36)
          .height(36)
          .objectFit(ImageFit.Contain)
          .borderRadius(6)
          .margin({ right: 12 })
      } else {
        Text(account.name.charAt(0).toUpperCase())
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#C0B8E0')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .backgroundColor('#2A2A3E')
          .borderRadius(18)
          .margin({ right: 12 })
      }

      Column() {
        Text(account.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.White)
        if (account.issuer !== '') {
          Text(account.issuer)
            .fontSize(10)
            .fontColor('#888888')
            .margin({ top: 2 })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .onClick(() => {
      router.pushUrl({ url: 'pages/EditAccountPage', params: { 'id': account.id } });
    })
  }

  @Builder
  buildDeleteAction(account: TotpAccount) {
    Button('删除')
      .fontSize(12)
      .fontColor(Color.White)
      .backgroundColor('#FF6666')
      .width(64)
      .height('100%')
      .borderRadius(0)
      .onClick(() => {
        this.showDeleteConfirm(account);
      })
  }

  showDeleteConfirm(account: TotpAccount): void {
    AlertDialog.show({
      title: '确认删除',
      message: '确定删除"' + account.name + '"？',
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
          this.doDeleteAccount(account);
        }
      }
    });
  }

  async doDeleteAccount(account: TotpAccount): Promise<void> {
    await this.accountManager.deleteAccount(account.id);
    let currentVal: number | undefined = AppStorage.get<number>('refreshCounter');
    AppStorage.set('refreshCounter', (currentVal !== undefined ? currentVal : 0) + 1);
    await this.loadAccounts();
  }
}
