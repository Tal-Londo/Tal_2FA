class FaqItem {
  title: string;
  content: string;

  constructor(title: string, content: string) {
    this.title = title;
    this.content = content;
  }
}

function buildFaqItems(): FaqItem[] {
  let items: FaqItem[] = [];
  items.push(new FaqItem(
    '什么是 TOTP',
    'TOTP（Time-based One-Time Password）是一种基于时间的一次性密码算法，用于双因素认证（2FA）。' +
    '它通过共享密钥和当前时间生成一个短期有效的验证码（通常30秒刷新一次），用于验证用户身份。' +
    '相比短信验证码，TOTP 不依赖网络，更加安全便捷。'
  ));
  items.push(new FaqItem(
    'TOTP 参数说明',
    'secret（密钥）：Base32 编码的共享密钥，是生成验证码的核心机密。\n' +
    'algorithm（算法）：哈希算法，支持 SHA1（默认）、SHA256、SHA512。\n' +
    'digits（位数）：验证码长度，通常为 6 位（默认）或 8 位。\n' +
    'period（周期）：时间步长（秒），通常为 30 秒，部分服务使用 15 秒或 60 秒。'
  ));
  items.push(new FaqItem(
    '快捷导入原理',
    '快捷导入通过解析标准的 otpauth:// URI 链接，自动提取所有 TOTP 参数填入表单。' +
    'URI 格式由 Google Authenticator 定义，已成为行业标准，所有主流 2FA 应用均支持。' +
    '解析过程：识别前缀 → 提取标签和发行方 → 解析查询参数（密钥、算法、位数、周期）。'
  ));
  items.push(new FaqItem(
    '常见 URI 格式',
    '标准格式：otpauth://totp/发行方:账户名?secret=XXX&issuer=发行方&algorithm=SHA1&digits=6&period=30\n' +
    '最小格式：otpauth://totp/账户名?secret=XXX\n' +
    '完整示例：otpauth://totp/GitHub:alice?secret=JBSWY3DPEHPK3PXP&issuer=GitHub'
  ));
  items.push(new FaqItem(
    '导入失败可能原因',
    '1. 格式错误：链接需以 otpauth://totp/ 开头\n' +
    '2. 密钥缺失：URI 中缺少 secret 参数\n' +
    '3. 密钥格式无效：secret 包含非 Base32 字符（如 0、1、8、9）\n' +
    '4. 编码问题：特殊字符未正确进行 URL 编码/解码\n' +
    '5. 链接不完整：从二维码复制时遗漏了部分内容'
  ));
  items.push(new FaqItem(
    '如何获取 URI 链接',
    '1. 在需要开启两步验证的平台（如 GitHub、Google、Microsoft）找到"设置→安全→两步验证"\n' +
    '2. 平台会显示一个二维码，使用手机或其他设备上的扫码工具扫描\n' +
    '3. 扫描后即可获取 otpauth:// 开头的完整链接\n' +
    '4. 将该链接通过短信、即时通讯等方式传输到手表，粘贴至快捷导入框\n' +
    '5. 如无条件传输，也可手动填写各参数（密钥为必填项）'
  ));
  return items;
}

@Entry
@Component
struct TroubleshootingPage {
  private faqItems: FaqItem[] = buildFaqItems();

  build() {
    Scroll() {
      Column() {
        Text('疑难解答')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .width('80%')
          .textAlign(TextAlign.Center)
          .margin({ top: 20, bottom: 16 })

        ForEach(this.faqItems, (item: FaqItem, index: number) => {
          Column() {
            Text(item.title)
              .fontSize(13)
              .fontColor('#C0B8E0')
              .width('80%')
              .margin({ bottom: 4 })
            Text(item.content)
              .fontSize(12)
              .fontColor('#AAAAAA')
              .width('80%')
              .lineHeight(18)
              .margin({ bottom: 16 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
        }, (item: FaqItem, index: number) => index.toString())

        Column()
          .width('100%')
          .height(40)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.Black)
    .scrollBar(BarState.Off)
  }
}
