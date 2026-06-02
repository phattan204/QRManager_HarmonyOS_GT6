import { ContentType } from '../models/QRCodeItem';

/**
 * QRCode Card Component - Lite ArkTS compatible (v1)
 * Content types: Text, URL, WiFi, Payment
 */
@Component
export struct QRCodeCard {
  @Prop itemId: string = '';
  @Prop itemType: string = 'qr';
  @Prop itemContentType: string = 'text';
  @Prop itemContent: string = '';
  @Prop itemLabel: string = '';
  @Prop itemScanCount: number = 0;
  @Prop itemFavorite: boolean = false;
  @Prop isSelected: boolean = false;
  onSelect?: () => void;
  onFavorite?: () => void;

  build() {
    Column() {
      // Main card content
      Row() {
        // Type indicator
        Column() {
          Image(this.getTypeIcon())
            .width(24)
            .height(24)
            .fillColor(this.getAccentColor())
        }
        .width(40)
        .height(40)
        .borderRadius(20)
        .backgroundColor($r('app.color.background_secondary'))
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)

        // Content info
        Column() {
          Text(this.itemLabel || this.getContentTypeLabel())
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(this.getPreviewText())
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 4 })

          // Metadata row
          Row() {
            Text(this.itemScanCount.toString() + ' scans')
              .fontSize(10)
              .fontColor($r('app.color.text_hint'))

            if (this.itemFavorite) {
              Image($r('app.media.icon_favorite'))
                .width(12)
                .height(12)
                .margin({ left: 8 })
                .fillColor($r('app.color.accent_primary'))
            }
          }
          .margin({ top: 6 })
        }
        .layoutWeight(1)
        .margin({ left: 12 })

        // Favorite button
        Button() {
          Image(this.itemFavorite ? $r('app.media.icon_favorite_filled') : $r('app.media.icon_favorite_outline'))
            .width(20)
            .height(20)
            .fillColor(this.itemFavorite ? $r('app.color.accent_primary') : $r('app.color.text_hint'))
        }
        .width(32)
        .height(32)
        .borderRadius(16)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          if (this.onFavorite) this.onFavorite();
        })
      }
      .width('100%')
      .padding(12)
    }
    .width('100%')
    .backgroundColor(this.isSelected ? $r('app.color.background_card') : Color.Transparent)
    .borderRadius(16)
    .onClick(() => {
      if (this.onSelect) this.onSelect();
    })
  }

  private getTypeIcon(): Resource {
    switch (this.itemContentType) {
      case ContentType.URL:
        return $r('app.media.icon_link');
      case ContentType.WIFI:
        return $r('app.media.icon_wifi');
      case ContentType.PAYMENT:
        return $r('app.media.icon_qr');
      default:
        return $r('app.media.icon_qr');
    }
  }

  private getAccentColor(): Resource {
    switch (this.itemContentType) {
      case ContentType.URL:
        return $r('app.color.accent_primary');
      case ContentType.WIFI:
        return $r('app.color.accent_success');
      case ContentType.PAYMENT:
        return $r('app.color.accent_primary');
      default:
        return $r('app.color.text_secondary');
    }
  }

  private getContentTypeLabel(): string {
    switch (this.itemContentType) {
      case ContentType.TEXT: return 'Text';
      case ContentType.URL: return 'URL';
      case ContentType.WIFI: return 'WiFi';
      case ContentType.PAYMENT: return 'Payment';
      default: return 'QR Code';
    }
  }

  private getPreviewText(): string {
    const preview = this.itemContent.substring(0, 30);
    return preview.length < this.itemContent.length ? preview + '...' : preview;
  }
}
