import { QRCodeItem } from '../models/QRCodeItem';
import { DatabaseService } from '../services/DatabaseService';
import { QRCodeDisplay, CircularButton } from '../components';
import router from '@ohos.router';
import { Logger } from '../utils/Logger';

const TAG = 'DetailPage';

/**
 * Detail Page - QR code detail view - Lite ArkTS compatible (v1)
 * Content types: Text, URL, WiFi, Payment
 */
@Entry
@Component
struct DetailPage {
  @State itemId: string = '';
  @State itemType: string = 'qr';
  @State itemContentType: string = 'text';
  @State itemContent: string = '';
  @State itemLabel: string = '';
  @State itemFavorite: boolean = false;
  @State itemScanCount: number = 0;
  @State itemCreatedAt: number = 0;
  @State itemWifiSsid: string = '';
  @State itemWifiPassword: string = '';
  @State itemWifiEncryption: string = 'WPA';
  @State itemWifiHidden: boolean = false;
  @State itemBankBin: string = '';
  @State itemAccountNo: string = '';
  @State itemAccountName: string = '';
  @State itemAmount: string = '';
  @State isLoading: boolean = true;
  @State showFullContent: boolean = false;
  @State itemNotFound: boolean = false;

  private database: DatabaseService = DatabaseService.getInstance();

  aboutToAppear() {
    const params = router.getParams();
    this.itemId = (params && params.itemId) || '';
    this.loadItem();
  }

  loadItem() {
    if (!this.itemId) {
      router.back();
      return;
    }

    try {
      const item = this.database.getById(this.itemId);
      if (item) {
        this.itemType = item.type;
        this.itemContentType = item.contentType;
        this.itemContent = item.content;
        this.itemLabel = item.label || '';
        this.itemFavorite = item.favorite;
        this.itemScanCount = item.scanCount;
        this.itemCreatedAt = item.createdAt;
        if (item.wifiData) {
          this.itemWifiSsid = item.wifiData.ssid || '';
          this.itemWifiPassword = item.wifiData.password || '';
          this.itemWifiEncryption = item.wifiData.encryption || 'WPA';
          this.itemWifiHidden = item.wifiData.hidden || false;
        }
        if (item.paymentData) {
          this.itemBankBin = item.paymentData.bankBin || '';
          this.itemAccountNo = item.paymentData.accountNo || '';
          this.itemAccountName = item.paymentData.accountName || '';
          this.itemAmount = item.paymentData.amount || '';
        }
      } else {
        this.itemNotFound = true;
      }
    } catch (error) {
      Logger.error(TAG, 'Load failed: ' + error);
      this.itemNotFound = true;
    } finally {
      this.isLoading = false;
    }
  }

  handleDelete() {
    this.database.delete(this.itemId);
    Logger.info(TAG, 'Item deleted');
    router.back();
  }

  handleFavorite() {
    this.database.toggleFavorite(this.itemId);
    this.loadItem();
  }

  build() {
    if (this.isLoading) {
      Column() {
        LoadingProgress()
          .width(40)
          .height(40)
          .color($r('app.color.accent_primary'))
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.background_primary'))
    } else if (this.itemNotFound) {
      Column() {
        Image($r('app.media.icon_error'))
          .width(48)
          .height(48)
          .fillColor($r('app.color.accent_error'))
        Text('Item not found')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ top: 12 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .backgroundColor($r('app.color.background_primary'))
    } else {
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

          Text(this.itemLabel || this.getContentTypeLabel())
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Button() {
            Image(this.itemFavorite ? $r('app.media.icon_favorite_filled') : $r('app.media.icon_favorite_outline'))
              .width(20)
              .height(20)
              .fillColor(this.itemFavorite ? $r('app.color.accent_primary') : $r('app.color.text_secondary'))
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor($r('app.color.background_secondary'))
          .onClick(() => {
            this.handleFavorite();
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })

        // QR Code display
        Scroll() {
          Column() {
            QRCodeDisplay({
              itemId: this.itemId,
              itemType: this.itemType,
              itemContentType: this.itemContentType,
              itemContent: this.itemContent,
              itemLabel: this.itemLabel,
              itemWifiSsid: this.itemWifiSsid,
              itemWifiPassword: this.itemWifiPassword,
              itemWifiEncryption: this.itemWifiEncryption,
              itemWifiHidden: this.itemWifiHidden,
              itemBankBin: this.itemBankBin,
              itemAccountNo: this.itemAccountNo,
              itemAccountName: this.itemAccountName,
              itemAmount: this.itemAmount,
              size: 220
            })
            .margin({ top: 16 })

            // Content preview
            Column() {
              Text('Content:')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
                .margin({ bottom: 8, top: 24 })

              Text(this.itemContent)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .maxLines(this.showFullContent ? 100 : 3)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .onClick(() => {
                  this.showFullContent = !this.showFullContent;
                })

              if (this.itemContent.length > 100) {
                Text(this.showFullContent ? 'Show Less' : 'Show More')
                  .fontSize(12)
                  .fontColor($r('app.color.accent_primary'))
                  .margin({ top: 8 })
                  .onClick(() => {
                    this.showFullContent = !this.showFullContent;
                  })
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16 })

            // Metadata
            Row() {
              Column() {
                Text('Created')
                  .fontSize(10)
                  .fontColor($r('app.color.text_hint'))
                Text(this.formatDate(this.itemCreatedAt))
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
              }

              Column() {
                Text('Type')
                  .fontSize(10)
                  .fontColor($r('app.color.text_hint'))
                Text(this.getContentTypeLabel())
                  .fontSize(12)
                  .fontColor($r('app.color.text_secondary'))
              }
              .margin({ left: 24 })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 16 })
            .justifyContent(FlexAlign.Start)

            // Action buttons
            Row() {
              CircularButton({
                label: 'Delete',
                icon: $r('app.media.icon_delete'),
                size: 'medium',
                backgroundColor: $r('app.color.accent_error')
              })
              .onClick(() => {
                this.handleDelete();
              })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 24, bottom: 24 })
            .justifyContent(FlexAlign.Center)
          }
        }
        .layoutWeight(1)
        .width('100%')
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background_primary'))
    }
  }

  private getContentTypeLabel(): string {
    switch (this.itemContentType) {
      case 'text': return 'Text';
      case 'url': return 'URL';
      case 'wifi': return 'WiFi';
      case 'payment': return 'Payment';
      default: return 'QR Code';
    }
  }

  private formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[date.getMonth()] + ' ' + date.getDate() + ', ' + date.getFullYear();
  }
}
