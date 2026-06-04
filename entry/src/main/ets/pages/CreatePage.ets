import { QRType, ContentType, WifiData, PaymentData } from '../models/QRCodeItem';
import { DatabaseService } from '../services/DatabaseService';
import { CircularButton, QRCodePreview } from '../components';
import router from '@ohos.router';
import { Logger } from '../utils/Logger';

const TAG = 'CreatePage';

interface QRTemplate {
  name: string;
  contentType: string;
  content: string;
  wifiSsid: string;
  wifiPassword: string;
  wifiEncryption: string;
  wifiHidden: boolean;
  bankBin: string;
  accountNo: string;
  accountName: string;
  amount: string;
}

/**
 * Create QR Code Page - Lite ArkTS compatible (v1)
 * Content types: Text, URL, WiFi only
 * Replaces $$ bindings with @State + onChange
 * Replaces Toggle with Switch
 * Template picker for quick QR creation
 */
@Entry
@Component
struct CreatePage {
  @State selectedType: string = QRType.QR_CODE;
  @State selectedContentType: string = ContentType.TEXT;
  @State content: string = '';
  @State label: string = '';
  @State wifiSsid: string = '';
  @State wifiPassword: string = '';
  @State wifiEncryption: string = 'WPA';
  @State wifiHidden: boolean = false;
  @State isSaving: boolean = false;
  @State showTemplates: boolean = true;
  @State templates: QRTemplate[] = [];
  @State bankBin: string = '';
  @State accountNo: string = '';
  @State accountName: string = '';
  @State amount: string = '';

  private database: DatabaseService = DatabaseService.getInstance();

  aboutToAppear(): void {
    this.loadTemplates();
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

        Text('Create QR Code')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // Spacer for balance
        Column()
          .width(36)
          .height(36)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })

      // Content
      Scroll() {
        Column() {
          // Template picker (collapsible)
          if (this.showTemplates && this.templates.length > 0) {
            Column() {
              Row() {
                Text('Quick Templates')
                  .fontSize(14)
                  .fontColor($r('app.color.text_secondary'))

                Blank()

                Text('Hide')
                  .fontSize(12)
                  .fontColor($r('app.color.accent_primary'))
                  .onClick(() => {
                    this.showTemplates = false;
                  })
              }
              .width('100%')
              .margin({ bottom: 8 })

              // Template chips - scroll horizontally
              Scroll() {
                Row() {
                  ForEach(this.templates, (template: QRTemplate, index: number) => {
                    this.TemplateChip(template)
                  }, (template: QRTemplate, index: number) => index.toString())
                }
              }
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .width('100%')
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 16 })
          } else if (!this.showTemplates) {
            Row() {
              Text('Templates')
                .fontSize(12)
                .fontColor($r('app.color.accent_primary'))
                .onClick(() => {
                  this.showTemplates = true;
                })
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 8 })
          }

          // Content type selector
          Column() {
            Text('Content Type:')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 8 })

            Row() {
              this.ContentTypeChip(ContentType.TEXT, 'Text')
              this.ContentTypeChip(ContentType.URL, 'URL')
              this.ContentTypeChip(ContentType.WIFI, 'WiFi')
              this.ContentTypeChip(ContentType.PAYMENT, 'Pay')
            }
            .width('100%')
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })

          // Input fields based on content type
          Column() {
            if (this.selectedContentType === ContentType.WIFI) {
              this.WifiForm()
            } else if (this.selectedContentType === ContentType.PAYMENT) {
              this.PaymentForm()
            } else {
              this.TextInputForm()
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })

          // Live QR Preview
          Column() {
            QRCodePreview({
              selectedType: this.selectedType,
              selectedContentType: this.selectedContentType,
              content: this.content,
              wifiSsid: this.wifiSsid,
              wifiPassword: this.wifiPassword,
              wifiEncryption: this.wifiEncryption,
              wifiHidden: this.wifiHidden,
              bankBin: this.bankBin,
              accountNo: this.accountNo,
              accountName: this.accountName,
              amount: this.amount,
              qrSize: 180
            })
            .margin({ top: 16 })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })
          .alignItems(HorizontalAlign.Center)

          // Label field
          Column() {
            Text('Label (optional):')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ bottom: 8 })

            TextInput({ text: this.label, placeholder: 'Enter label' })
              .width('100%')
              .height(44)
              .padding({ left: 12, right: 12 })
              .backgroundColor($r('app.color.background_secondary'))
              .borderRadius(12)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .placeholderColor($r('app.color.text_hint'))
              .onChange((value: string) => {
                this.label = value;
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 })

          // Create button
          CircularButton({
            label: this.isSaving ? 'Creating...' : 'Create QR Code',
            buttonSize: 'large',
            disabled: this.isSaving || !this.isValid()
          })
          .onClick(() => {
            this.saveQRCode();
          })
          .margin({ top: 24, bottom: 24 })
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

  // Template chip builder
  @Builder TemplateChip(template: QRTemplate) {
    Column() {
      Text(template.name)
        .fontSize(11)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
      Text(template.contentType.toUpperCase())
        .fontSize(9)
        .fontColor($r('app.color.text_secondary'))
        .margin({ top: 2 })
    }
    .padding({ left: 10, right: 10, top: 8, bottom: 8 })
    .backgroundColor($r('app.color.background_secondary'))
    .borderRadius(10)
    .margin({ right: 8 })
    .onClick(() => {
      this.applyTemplate(template);
    })
  }

  // Content type chip builder
  @Builder ContentTypeChip(type: string, label: string) {
    Text(label)
      .fontSize(12)
      .fontColor(this.selectedContentType === type ? $r('app.color.background_primary') : $r('app.color.text_secondary'))
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor(this.selectedContentType === type ? $r('app.color.accent_primary') : $r('app.color.background_secondary'))
      .borderRadius(12)
      .margin({ right: 8 })
      .onClick(() => {
        this.selectedContentType = type;
        this.content = '';
      })
  }

  // Text input form builder
  @Builder TextInputForm() {
    Column() {
      Text('Content:')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 8 })

      TextArea({ text: this.content, placeholder: this.getPlaceholder() })
        .width('100%')
        .height(120)
        .padding(12)
        .backgroundColor($r('app.color.background_secondary'))
        .borderRadius(12)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_hint'))
        .onChange((value: string) => {
          this.content = value;
        })
    }
  }

  // WiFi form builder
  @Builder WifiForm() {
    Column() {
      this.InputField('Network Name (SSID)', this.wifiSsid, 'Enter network name', 0)
      this.InputField('Password', this.wifiPassword, 'Enter password', 12)

      // Encryption selector
      Column() {
        Text('Encryption:')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .margin({ bottom: 8 })

        Row() {
          Text('WPA')
            .fontSize(12)
            .fontColor(this.wifiEncryption === 'WPA' ? $r('app.color.background_primary') : $r('app.color.text_secondary'))
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.wifiEncryption === 'WPA' ? $r('app.color.accent_primary') : $r('app.color.background_secondary'))
            .borderRadius(12)
            .margin({ right: 8 })
            .onClick(() => {
              this.wifiEncryption = 'WPA';
            })

          Text('WEP')
            .fontSize(12)
            .fontColor(this.wifiEncryption === 'WEP' ? $r('app.color.background_primary') : $r('app.color.text_secondary'))
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.wifiEncryption === 'WEP' ? $r('app.color.accent_primary') : $r('app.color.background_secondary'))
            .borderRadius(12)
            .margin({ right: 8 })
            .onClick(() => {
              this.wifiEncryption = 'WEP';
            })

          Text('None')
            .fontSize(12)
            .fontColor(this.wifiEncryption === 'none' ? $r('app.color.background_primary') : $r('app.color.text_secondary'))
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.wifiEncryption === 'none' ? $r('app.color.accent_primary') : $r('app.color.background_secondary'))
            .borderRadius(12)
            .onClick(() => {
              this.wifiEncryption = 'none';
            })
        }
      }
      .width('100%')
      .margin({ top: 12 })

      // Hidden network toggle
      Row() {
        Text('Hidden Network')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Switch({ isOn: this.wifiHidden })
          .selectedColor($r('app.color.accent_primary'))
          .onChange((isOn: boolean) => {
            this.wifiHidden = isOn;
          })
      }
      .width('100%')
      .margin({ top: 12 })
    }
  }

  // Payment form builder (VietQR/EMVCo banking QR)
  @Builder PaymentForm() {
    Column() {
      this.InputField('Bank ID (BIN)', this.bankBin, 'e.g. 970415', 0)
      this.InputField('Account Number', this.accountNo, 'Enter account number', 12)
      this.InputField('Account Name', this.accountName, 'Enter account holder name', 12)
      this.InputField('Amount (optional)', this.amount, 'Leave empty for any amount', 12)
    }
  }

  // Generic input field builder
  @Builder InputField(labelText: string, currentValue: string, placeholder: string, marginTop: number) {
    Column() {
      Text(labelText)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .margin({ bottom: 8 })

      TextInput({ text: currentValue, placeholder: placeholder })
        .width('100%')
        .height(44)
        .padding({ left: 12, right: 12 })
        .backgroundColor($r('app.color.background_secondary'))
        .borderRadius(12)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_hint'))
        .onChange((value: string) => {
          if (labelText === 'Network Name (SSID)') { this.wifiSsid = value; }
          else if (labelText === 'Password') { this.wifiPassword = value; }
          else if (labelText === 'Bank ID (BIN)') { this.bankBin = value; }
          else if (labelText === 'Account Number') { this.accountNo = value; }
          else if (labelText === 'Account Name') { this.accountName = value; }
          else if (labelText === 'Amount (optional)') { this.amount = value; }
        })
    }
    .width('100%')
    .margin({ top: marginTop })
  }

  private getPlaceholder(): string {
    switch (this.selectedContentType) {
      case ContentType.URL:
        return 'Enter URL (e.g., example.com)';
      default:
        return 'Enter text';
    }
  }

  private isValid(): boolean {
    if (this.selectedContentType === ContentType.WIFI) {
      return !!this.wifiSsid && !!this.wifiPassword;
    }
    if (this.selectedContentType === ContentType.PAYMENT) {
      return !!this.bankBin && !!this.accountNo;
    }
    return !!this.content.trim();
  }

  private loadTemplates(): void {
    try {
      const ctx = globalThis.abilityContext;
      if (!ctx) {
        Logger.warn(TAG, 'No context for templates');
        this.loadFallbackTemplates();
        return;
      }

      const mgr = ctx.resourceManager;
      if (!mgr) {
        Logger.warn(TAG, 'No resourceManager for templates');
        this.loadFallbackTemplates();
        return;
      }

      const raw = mgr.getRawFile('templates.json');
      if (!raw) {
        Logger.warn(TAG, 'templates.json not found');
        this.loadFallbackTemplates();
        return;
      }

      const text = String.fromCharCode.apply(null, new Uint8Array(raw));
      const parsed = JSON.parse(text);
      if (parsed && Array.isArray(parsed)) {
        this.templates = parsed;
        Logger.info(TAG, 'Loaded ' + this.templates.length + ' templates');
      } else {
        this.loadFallbackTemplates();
      }
    } catch (error) {
      Logger.warn(TAG, 'Template load failed: ' + error);
      this.loadFallbackTemplates();
    }
  }

  private loadFallbackTemplates(): void {
    this.templates = [
      { name: 'Home WiFi', contentType: 'wifi', content: '', wifiSsid: '', wifiPassword: '', wifiEncryption: 'WPA', wifiHidden: false, bankBin: '', accountNo: '', accountName: '', amount: '' },
      { name: 'Office WiFi', contentType: 'wifi', content: '', wifiSsid: '', wifiPassword: '', wifiEncryption: 'WPA', wifiHidden: false, bankBin: '', accountNo: '', accountName: '', amount: '' },
      { name: 'My Website', contentType: 'url', content: '', wifiSsid: '', wifiPassword: '', wifiEncryption: 'WPA', wifiHidden: false, bankBin: '', accountNo: '', accountName: '', amount: '' },
      { name: 'Quick Note', contentType: 'text', content: '', wifiSsid: '', wifiPassword: '', wifiEncryption: 'WPA', wifiHidden: false, bankBin: '', accountNo: '', accountName: '', amount: '' },
      { name: 'Banking QR', contentType: 'payment', content: '', wifiSsid: '', wifiPassword: '', wifiEncryption: 'WPA', wifiHidden: false, bankBin: '', accountNo: '', accountName: '', amount: '' }
    ];
    Logger.info(TAG, 'Using fallback templates');
  }

  private applyTemplate(template: QRTemplate): void {
    this.selectedContentType = template.contentType;
    this.content = template.content;
    this.wifiSsid = template.wifiSsid;
    this.wifiPassword = template.wifiPassword;
    this.wifiEncryption = template.wifiEncryption || 'WPA';
    this.wifiHidden = template.wifiHidden || false;
    this.bankBin = template.bankBin || '';
    this.accountNo = template.accountNo || '';
    this.accountName = template.accountName || '';
    this.amount = template.amount || '';
    this.label = template.name;
    Logger.info(TAG, 'Applied template: ' + template.name);
  }

  private saveQRCode() {
    if (!this.isValid()) return;

    this.isSaving = true;

    try {
      let content = this.content;
      let wifiData: WifiData | undefined = undefined;
      let paymentData: PaymentData | undefined = undefined;

      if (this.selectedContentType === ContentType.WIFI) {
        wifiData = {
          ssid: this.wifiSsid,
          password: this.wifiPassword,
          encryption: this.wifiEncryption,
          hidden: this.wifiHidden
        };
        content = JSON.stringify(wifiData);
      } else if (this.selectedContentType === ContentType.PAYMENT) {
        paymentData = {
          bankBin: this.bankBin,
          accountNo: this.accountNo,
          accountName: this.accountName,
          amount: this.amount
        };
        content = JSON.stringify(paymentData);
      }

      this.database.create({
        type: this.selectedType,
        contentType: this.selectedContentType,
        content: content,
        label: this.label || undefined,
        wifiData: wifiData,
        paymentData: paymentData
      });

      Logger.info(TAG, 'QR Code created successfully');
      router.back();
    } catch (error) {
      Logger.error(TAG, 'Create failed: ' + error);
    } finally {
      this.isSaving = false;
    }
  }
}
