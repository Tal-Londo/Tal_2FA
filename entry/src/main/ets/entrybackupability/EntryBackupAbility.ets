import { hilog } from '@kit.PerformanceAnalysisKit';
import { BackupExtensionAbility, BundleVersion } from '@kit.CoreFileKit';

const DOMAIN = 0x0000;

export default class EntryBackupAbility extends BackupExtensionAbility {
  /**
   * 备份回调
   */
  async onBackup() {
    hilog.info(DOMAIN, 'EntryBackupAbility', 'onBackup ok');
    await Promise.resolve();
  }

  /**
   * 恢复回调
   */
  async onRestore(bundleVersion: BundleVersion) {
    hilog.info(DOMAIN, 'EntryBackupAbility', 'onRestore ok %{public}s', JSON.stringify(bundleVersion));
    await Promise.resolve();
  }
}
