import UIAbility from '@ohos.app.ability.UIAbility';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import Want from '@ohos.app.ability.Want';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import { DatabaseService } from '../services/DatabaseService';
import { BusinessError } from '@ohos.base';

const TAG = 'EntryAbility';

/**
 * Entry Ability - Lite ArkTS compatible
 * Uses @ohos.* imports instead of @kit.* (Lite device compatibility)
 * Passes context to DatabaseService for Lite storage initialization
 */
export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(0, TAG, 'onCreate');

    // Store context for page access (resourceManager, filesDir)
    globalThis.abilityContext = this.context;

    // Initialize database with context for Lite storage
    const db: DatabaseService = DatabaseService.getInstance();
    db.initialize(this.context);

    // Check for pending import file (pushed via HDC)
    const imported: number = db.importFromFile(this.context);
    if (imported > 0) {
      hilog.info(0, TAG, 'Imported ' + imported + ' QR code(s) from file');
    }
  }

  onDestroy(): void {
    hilog.info(0, TAG, 'onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0, TAG, 'onWindowStageCreate');

    // Set main window for wearable
    try {
      windowStage.loadContent('pages/Index', (err: BusinessError, data: void) => {
        if (err.code) {
          hilog.error(0, TAG, 'Load content failed: ' + err.message);
          return;
        }
        hilog.info(0, TAG, 'Load content success');
      });
    } catch (error) {
      const errMsg = error as BusinessError;
      hilog.error(0, TAG, 'Window stage error: ' + errMsg.message);
    }
  }

  onWindowStageDestroy(): void {
    hilog.info(0, TAG, 'onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0, TAG, 'onForeground');
  }

  onBackground(): void {
    hilog.info(0, TAG, 'onBackground');
  }
}
