import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { TotpAccount, TotpAccountManager, generateTotp, getRemainingSeconds } from '../model/TotpModel';
import { getIssuerIcon } from '../model/IconHelper';

class AccountDisplay {
  account: TotpAccount;
  code: string = '------';
  remaining: number = 0;

  constructor(account: TotpAccount) {
    this.account = account;
  }
}

@Component
export struct ViewPage {
  private accountManager: TotpAccountManager = TotpAccountManager.getInstance();
  @State displays: AccountDisplay[] = [];
  @State version: number = 0;
  private tickCount: number = 0;
  private updateId: number = -1;

  async aboutToAppear(): Promise<void> {
    await this.accountManager.initDb(this.getUIContext().getHostContext() as Context);
    await this.reload();
    this.updateId = setInterval(() => {
      this.tickCodes();
    }, 1000);
  }

  aboutToDisappear(): void {
    if (this.updateId !== -1) {
      clearInterval(this.updateId);
      this.updateId = -1;
    }
  }

  async reload(): Promise<void> {
    let list: TotpAccount[] = await this.accountManager.getAllAccounts();
    list.sort((a: TotpAccount, b: TotpAccount) => {
      return a.name.localeCompare(b.name);
    });
    let items: AccountDisplay[] = [];
    for (let i = 0; i < list.length; i++) {
      let d: AccountDisplay = new AccountDisplay(list[i]);
      let sec: TotpAccount = list[i];
      try {
        d.code = generateTotp(sec.secret, sec.algorithm, sec.digits, sec.period);
      } catch (_err) {
        d.code = 'ERROR';
      }
      d.remaining = getRemainingSeconds(sec.period);
      items.push(d);
    }
    this.displays = items;
    this.version = this.version + 1;
  }

  tickCodes(): void {
    this.tickCount = this.tickCount + 1;
    if (this.tickCount >= 5) {
      this.tickCount = 0;
      this.reload();
      return;
    }
    let changed: boolean = false;
    for (let i = 0; i < this.displays.length; i++) {
      let acc: TotpAccount = this.displays[i].account;
      let newRemaining: number = getRemainingSeconds(acc.period);
      if (this.displays[i].remaining !== newRemaining) {
        this.displays[i].remaining = newRemaining;
        try {
          this.displays[i].code = generateTotp(acc.secret, acc.algorithm, acc.digits, acc.period);
        } catch (_err) {
        }
        changed = true;
      }
    }
    if (changed) {
      this.displays = this.displays.slice();
      this.version = this.version + 1;
    }
  }

  build() {
    Column() {
      ArcList() {
        ArcListItem() {
          Row() {
            Text('查看')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
        .width('82%')

        ForEach(this.displays, (item: AccountDisplay, index: number) => {
          ArcListItem() {
            Column() {
              Text(item.code)
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#00CC66')

              Row() {
                if (getIssuerIcon(item.account.issuer) !== null) {
                  Image(getIssuerIcon(item.account.issuer))
                    .width(22)
                    .height(22)
                    .objectFit(ImageFit.Contain)
                    .borderRadius(4)
                    .margin({ right: 6 })
                } else {
                  Text(item.account.name.charAt(0).toUpperCase())
                    .fontSize(11)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#C0B8E0')
                    .width(22)
                    .height(22)
                    .textAlign(TextAlign.Center)
                    .backgroundColor('#2A2A3E')
                    .borderRadius(11)
                    .margin({ right: 6 })
                }
                Text(item.account.name)
                  .fontSize(12)
                  .fontColor(Color.White)
                  .layoutWeight(1)

                Text(item.remaining.toString() + 's')
                  .fontSize(11)
                  .fontColor(item.remaining <= 5 ? '#FF6666' : '#888888')
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .margin({ top: 4 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .padding({ left: 8, right: 8, top: 12, bottom: 12 })
          }
          .width('86%')
          .borderRadius(12)
          .backgroundColor('#1A1A1A')
        }, (item: AccountDisplay, index: number) => this.version.toString() + '_' + index.toString())

        if (this.displays.length === 0) {
          ArcListItem() {
            Text('请前往 管理 界面编辑账户')
              .fontSize(11)
              .fontColor('#666666')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding({ top: 12, bottom: 12 })
          }
          .width('82%')
        }
      }
      .width('100%')
      .height(0)
      .layoutWeight(1)
      .space(LengthMetrics.vp(4))
      .focusable(true)
      .focusOnTouch(true)
      .defaultFocus(true)
      .scrollBar(BarState.Auto)
      .scrollBarWidth(LengthMetrics.px(8))
      .padding({ left: 12, right: 12 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
  }
}
