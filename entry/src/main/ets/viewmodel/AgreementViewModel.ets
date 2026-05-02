import { util } from '@kit.ArkTS';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AgreementItem } from '../model/AgreementModel';

const TAG = 'AgreementViewModel';
const DOMAIN = 0x0001;

const PRIVACY_CONTENT: string =
  '本应用（Tal·2FA）尊重并保护您的个人隐私。\n\n' +
  '一、信息收集\n' +
  '本应用仅在您主动操作时收集必要数据，包括：您添加的账户信息和生成的认证令牌。所有数据均存储于本地设备，不会上传至任何远程服务器。\n\n' +
  '二、信息使用\n' +
  '收集的数据仅用于提供双因素认证服务，包括生成和刷新一次性验证码。我们不会将您的数据用于任何其他目的。\n\n' +
  '三、信息存储与安全\n' +
  '所有认证数据均以加密方式存储于设备本地。您可以通过应用内的管理功能随时删除数据。\n\n' +
  '四、第三方服务\n' +
  '本应用不集成任何第三方分析、广告或数据收集服务。\n\n' +
  '五、权限说明\n' +
  '本应用在导出账户配置时可能需要访问系统剪切板，用于复制导出的配置数据。' +
  '此权限仅在您主动执行导出操作时使用，不会在后台读取或写入剪切板内容。\n\n' +
  '六、您的权利\n' +
  '您有权随时查看、修改或删除存储在应用中的所有数据。\n\n' +
  '如有任何隐私相关问题，请联系开发者。';

const USER_AGREEMENT_CONTENT: string =
  '欢迎使用 Tal·2FA（以下简称"本应用"）。\n\n' +
  '一、服务说明\n' +
  '本应用是一款开源的双因素认证工具，用于生成基于时间的一次性密码（TOTP），帮助用户提升账户安全性。\n\n' +
  '二、使用规范\n' +
  '1. 您应妥善保管设备，防止他人未经授权访问您的认证令牌。\n' +
  '2. 建议您为重要账户同时保存备用恢复码。\n' +
  '3. 本应用按"现状"提供，开发者不对因使用本应用而产生的任何损失承担责任。\n\n' +
  '三、免责声明\n' +
  '1. 本应用仅提供认证令牌生成功能，不对账户安全性做出任何明示或暗示的保证。\n' +
  '2. 因设备丢失、系统故障或操作不当导致的认证令牌泄露，开发者不承担任何责任。\n' +
  '3. 您理解并同意自行承担使用本应用的所有风险。\n\n' +
  '四、协议修改\n' +
  '开发者保留随时修改本协议的权利，修改后的协议将在应用更新时生效。';

export class AgreementViewModel {
  items: AgreementItem[] = [];

  constructor() {
    this.items = [
      new AgreementItem('隐私政策', PRIVACY_CONTENT),
      new AgreementItem('用户协议', USER_AGREEMENT_CONTENT),
      new AgreementItem('开源协议', '')
    ];
  }

  async loadLicenseText(context: Context): Promise<void> {
    try {
      let rawFileData: Uint8Array = await context.resourceManager.getRawFileContent('LICENSE.txt');
      let decoder = new util.TextDecoder('utf-8');
      let text: string = decoder.decodeWithStream(rawFileData, { stream: false });
      this.items[2].content = text;
      hilog.info(DOMAIN, TAG, 'LICENSE.txt loaded successfully');
    } catch (err) {
      let e: BusinessError = err as BusinessError;
      hilog.error(DOMAIN, TAG, `Failed to load LICENSE.txt. Code:${e.code}, message:${e.message}`);
      this.items[2].content = '开源协议文本加载失败。本应用基于 GNU AGPL-3.0 许可证发布。';
    }
  }

  toggleExpand(index: number): void {
    if (index >= 0 && index < this.items.length) {
      this.items[index].expanded = !this.items[index].expanded;
    }
  }
}
