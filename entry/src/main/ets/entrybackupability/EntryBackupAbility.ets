import hilog from '@ohos.hilog';
import BackupExtensionAbility from '@ohos.app.ability.BackupExtensionAbility';

const DOMAIN = 0x0000;

export default class EntryBackupAbility extends BackupExtensionAbility {
  onBackup(): void {
    hilog.info(DOMAIN, 'EntryBackup', 'onBackup ok');
  }

  onRestore(): void {
    hilog.info(DOMAIN, 'EntryBackup', 'onRestore ok');
  }
}
