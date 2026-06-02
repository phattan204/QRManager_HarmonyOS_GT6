import { DatabaseService } from '../services/DatabaseService';
import { CircularButton } from '../components';
import router from '@ohos.router';
import { Logger } from '../utils/Logger';

const TAG = 'SettingsPage';

/**
 * Settings Page - Lite ArkTS compatible (v1)
 * Simplified: Storage info + About + Clear data
 */
@Entry
@Component
struct SettingsPage {
  @State itemCount: number = 0;
  @State showConfirmClear: boolean = false;

  private database: DatabaseService = DatabaseService.getInstance();

  aboutToAppear() {
    this.loadStats();
  }

  loadStats() {
    try {
      this.itemCount = this.database.getCount();
    } catch (error) {
      Logger.error(TAG, 'Load stats failed: ' + error);
    }
  }

  handleClearAll() {
    try {
      this.database.clear();
      this.loadStats();
      this.showConfirmClear = false;
      Logger.info(TAG, 'All data cleared');
    } catch (error) {
      Logger.error(TAG, 'Clear failed: ' + error);
    }
  }

  build() {
    Column() {
      // Header
      Row() {
        Button() {
          Image($r('app.media.icon_back'))
            .width(20)
            .height(20)
            .fillColor($r('app.color.text_primary'))
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor($r('app.color.background_secondary'))
        .onClick(() => {
          router.back();
        })

        Text('Settings')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Column()
          .width(36)
          .height(36)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })

      // Settings content
      Scroll() {
        Column() {
          // Storage section
          Column() {
            Text('Storage')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 12 })

            Row() {
              Column() {
                Text('Saved Items')
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                Text(this.itemCount.toString())
                  .fontSize(24)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.accent_primary'))
                  .margin({ top: 4 })
              }

              Blank()

              CircularButton({
                label: 'Clear All',
                size: 'small',
                backgroundColor: $r('app.color.accent_error')
              })
              .onClick(() => {
                this.showConfirmClear = true;
              })
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.background_card'))
            .borderRadius(16)
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 16 })

          // About section
          Column() {
            Text('About')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 12 })

            Column() {
              Row() {
                Text('Version')
                  .fontSize(14)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text('1.0.0')
                  .fontSize(14)
                  .fontColor($r('app.color.text_secondary'))
              }
              .width('100%')

              Text('QR Manager for HUAWEI Watch G6')
                .fontSize(12)
                .fontColor($r('app.color.text_hint'))
                .margin({ top: 8 })

              Text('Built with HarmonyOS Lite ArkTS')
                .fontSize(12)
                .fontColor($r('app.color.text_hint'))
                .margin({ top: 4 })
            }
            .width('100%')
            .padding(16)
            .backgroundColor($r('app.color.background_card'))
            .borderRadius(16)
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 16 })
        }
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)

      // Confirmation dialog
      if (this.showConfirmClear) {
        Column() {
          Column() {
            Text('Clear All Data?')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.text_primary'))
              .margin({ bottom: 8 })

            Text('This will delete all saved QR codes. This action cannot be undone.')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .textAlign(TextAlign.Center)
              .margin({ bottom: 24 })

            Row() {
              CircularButton({
                label: 'Cancel',
                size: 'medium',
                backgroundColor: $r('app.color.background_secondary')
              })
              .onClick(() => {
                this.showConfirmClear = false;
              })

              CircularButton({
                label: 'Delete All',
                size: 'medium',
                backgroundColor: $r('app.color.accent_error')
              })
              .onClick(() => {
                this.handleClearAll();
              })
              .margin({ left: 16 })
            }
          }
          .padding(24)
          .backgroundColor($r('app.color.background_card'))
          .borderRadius(16)
          .width('80%')
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#80000000')
        .position({ x: 0, y: 0 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_primary'))
  }
}
