import { QRCodeGenerator } from '../services/QRCodeGenerator';

/**
 * QR Code Display Component - Lite ArkTS compatible (v1)
 * Renders QR code using Canvas (Web/SVG not available on Lite)
 * Content types: Text, URL, WiFi, Payment
 * Uses @Watch on props to trigger Canvas redraw
 * Props renamed to avoid collision with CustomComponent built-in attributes
 */
@Component
export struct QRCodeDisplay {
  @Prop @Watch('onContentChanged') itemId: string = '';
  @Prop @Watch('onContentChanged') itemType: string = 'qr';
  @Prop @Watch('onContentChanged') itemContentType: string = 'text';
  @Prop @Watch('onContentChanged') itemContent: string = '';
  @Prop @Watch('onContentChanged') itemLabel: string = '';
  @Prop @Watch('onContentChanged') itemWifiSsid: string = '';
  @Prop @Watch('onContentChanged') itemWifiPassword: string = '';
  @Prop @Watch('onContentChanged') itemWifiEncryption: string = 'WPA';
  @Prop @Watch('onContentChanged') itemWifiHidden: boolean = false;
  @Prop @Watch('onContentChanged') itemBankBin: string = '';
  @Prop @Watch('onContentChanged') itemAccountNo: string = '';
  @Prop @Watch('onContentChanged') itemAccountName: string = '';
  @Prop @Watch('onContentChanged') itemAmount: string = '';
  @Prop qrSize: number = 200;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private isCanvasReady: boolean = false;

  onContentChanged() {
    if (this.isCanvasReady) {
      this.drawQRCode();
    }
  }

  build() {
    Column() {
      // QR Code in circular container
      Stack() {
        // Outer ring
        Circle()
          .width(this.qrSize + 40)
          .height(this.qrSize + 40)
          .fill(Color.Transparent)
          .stroke($r('app.color.accent_primary'))
          .strokeWidth(2)

        // Inner QR code background
        Circle()
          .width(this.qrSize + 8)
          .height(this.qrSize + 8)
          .fill($r('app.color.qr_background'))

        // QR Code Canvas
        Canvas(this.context)
          .width(this.qrSize)
          .height(this.qrSize)
          .onReady(() => {
            this.isCanvasReady = true;
            this.drawQRCode();
          })
      }
      .alignContent(Alignment.Center)

      // Label below
      if (this.itemLabel) {
        Text(this.itemLabel)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 16 })
      }

      // Content type badge
      Text(this.getContentTypeLabel())
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .padding({ left: 12, right: 12, top: 4, bottom: 4 })
        .backgroundColor($r('app.color.background_secondary'))
        .borderRadius(12)
        .margin({ top: 8 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  private drawQRCode() {
    const formattedContent = QRCodeGenerator.formatContent(this.itemContentType, {
      content: this.itemContent,
      wifiData: this.itemWifiSsid ? {
        ssid: this.itemWifiSsid,
        password: this.itemWifiPassword,
        encryption: this.itemWifiEncryption,
        hidden: this.itemWifiHidden
      } : undefined,
      paymentData: this.itemBankBin ? {
        bankBin: this.itemBankBin,
        accountNo: this.itemAccountNo,
        accountName: this.itemAccountName,
        amount: this.itemAmount
      } : undefined
    });

    const matrix = QRCodeGenerator.generateMatrix(formattedContent);
    const moduleSize = this.qrSize / (matrix.length + 8);
    const offset = moduleSize * 4;

    // Clear canvas
    this.context.clearRect(0, 0, this.qrSize, this.qrSize);

    // White background
    this.context.fillStyle = '#FFFFFF';
    this.context.fillRect(0, 0, this.qrSize, this.qrSize);

    // Draw QR modules
    this.context.fillStyle = '#000000';
    for (let row = 0; row < matrix.length; row++) {
      for (let col = 0; col < matrix[row].length; col++) {
        if (matrix[row][col]) {
          this.context.fillRect(
            offset + col * moduleSize,
            offset + row * moduleSize,
            moduleSize,
            moduleSize
          );
        }
      }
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
}
