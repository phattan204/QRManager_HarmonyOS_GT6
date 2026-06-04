import { QRType, ContentType } from '../models/QRCodeItem';
import { QRCodeGenerator } from '../services/QRCodeGenerator';

/**
 * Live QR Code Preview Component - Lite ArkTS compatible (v1)
 * Renders QR code using Canvas (Web/SVG not available on Lite)
 * Content types: Text, URL, WiFi, Payment
 * Uses @Watch on props to trigger Canvas redraw on input changes
 */
@Component
export struct QRCodePreview {
  @Prop @Watch('onContentChanged') selectedType: string = QRType.QR_CODE;
  @Prop @Watch('onContentChanged') selectedContentType: string = ContentType.TEXT;
  @Prop @Watch('onContentChanged') content: string = '';
  @Prop @Watch('onContentChanged') wifiSsid: string = '';
  @Prop @Watch('onContentChanged') wifiPassword: string = '';
  @Prop @Watch('onContentChanged') wifiEncryption: string = 'WPA';
  @Prop @Watch('onContentChanged') wifiHidden: boolean = false;
  @Prop @Watch('onContentChanged') bankBin: string = '';
  @Prop @Watch('onContentChanged') accountNo: string = '';
  @Prop @Watch('onContentChanged') accountName: string = '';
  @Prop @Watch('onContentChanged') amount: string = '';
  @Prop qrSize: number = 160;

  @State isValid: boolean = false;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private isCanvasReady: boolean = false;

  onContentChanged() {
    if (this.isCanvasReady) {
      this.drawPreview();
    }
  }

  build() {
    Column() {
      Text('Preview')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 8 })

      Stack() {
        // Background circle
        Circle()
          .width(this.qrSize + 20)
          .height(this.qrSize + 20)
          .fill($r('app.color.background_secondary'))

        // QR Code Canvas or empty state
        if (this.isValid) {
          Canvas(this.context)
            .width(this.qrSize - 20)
            .height(this.qrSize - 20)
            .backgroundColor($r('app.color.qr_background'))
            .borderRadius((this.qrSize - 20) / 2)
            .onReady(() => {
              this.isCanvasReady = true;
              this.drawPreview();
            })
        } else {
          // Empty state
          Column() {
            Image($r('app.media.icon_qr'))
              .width(32)
              .height(32)
              .fillColor($r('app.color.text_hint'))
            Text('Enter content')
              .fontSize(10)
              .fontColor($r('app.color.text_hint'))
              .margin({ top: 4 })
          }
          .justifyContent(FlexAlign.Center)
        }

        // Type badge
        Text('QR')
          .fontSize(10)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.background_primary'))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor($r('app.color.accent_primary'))
          .borderRadius(8)
          .position({ x: this.qrSize / 2 - 30, y: 10 })
      }
      .width(this.qrSize)
      .height(this.qrSize)
    }
    .alignItems(HorizontalAlign.Center)
  }

  private drawPreview() {
    try {
      let formattedContent = '';

      if (this.selectedContentType === ContentType.WIFI && this.wifiSsid) {
        formattedContent = QRCodeGenerator.formatContent(this.selectedContentType, {
          wifiData: {
            ssid: this.wifiSsid,
            password: this.wifiPassword,
            encryption: this.wifiEncryption,
            hidden: this.wifiHidden
          }
        });
      } else if (this.selectedContentType === ContentType.PAYMENT && this.bankBin) {
        formattedContent = QRCodeGenerator.formatContent(this.selectedContentType, {
          paymentData: {
            bankBin: this.bankBin,
            accountNo: this.accountNo,
            accountName: this.accountName,
            amount: this.amount
          }
        });
      } else {
        formattedContent = QRCodeGenerator.formatContent(this.selectedContentType, {
          content: this.content
        });
      }

      // Check if content is valid
      this.isValid = formattedContent.length > 0;

      if (this.isValid && this.isCanvasReady) {
        const canvasSize = this.qrSize - 20;
        const matrix = QRCodeGenerator.generateMatrix(formattedContent);
        const moduleSize = canvasSize / (matrix.length + 8);
        const offset = moduleSize * 4;

        // Clear canvas
        this.context.clearRect(0, 0, canvasSize, canvasSize);

        // White background
        this.context.fillStyle = '#FFFFFF';
        this.context.fillRect(0, 0, canvasSize, canvasSize);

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
    } catch (error) {
      this.isValid = false;
    }
  }
}
