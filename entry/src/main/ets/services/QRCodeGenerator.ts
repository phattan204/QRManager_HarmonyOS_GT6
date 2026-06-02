import { ContentType, WifiData, PaymentData } from '../models/QRCodeItem';
import { Logger } from '../utils/Logger';

const TAG = 'QRCodeGenerator';

/**
 * QR Code content encoder - Lite ArkTS compatible (v1)
 * Content types: Text, URL, WiFi, Payment
 * Generates QR matrix for Canvas rendering (SVG/Web not available on Lite)
 *
 * NOTE: generateMatrix() uses a simplified hash-based pattern, NOT real QR encoding.
 * For production, replace with a proper QR encoding library (e.g. qrcodegen port).
 * The current implementation produces QR-like patterns that are NOT scannable.
 */
export class QRCodeGenerator {

  /**
   * Format content based on type for QR encoding
   */
  static formatContent(contentType: string, data: {
    content?: string;
    wifiData?: WifiData;
    paymentData?: PaymentData;
  }): string {
    switch (contentType) {
      case ContentType.URL:
        return this.formatUrl(data.content || '');

      case ContentType.WIFI:
        return this.formatWifi(data.wifiData!);

      case ContentType.PAYMENT:
        return this.formatPayment(data.paymentData!);

      default:
        return data.content || '';
    }
  }

  private static formatUrl(content: string): string {
    let url = content.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://' + url;
    }
    return url;
  }

  private static formatWifi(wifi: WifiData): string {
    const encryption = wifi.encryption === 'none' ? 'nopass' : wifi.encryption;
    return 'WIFI:T:' + encryption + ';S:' + wifi.ssid + ';P:' + wifi.password + ';H:' + (wifi.hidden ? 'true' : 'false') + ';;';
  }

  /**
   * Format payment data as VietQR/EMVCo QR string
   * Follows EMVCo Merchant Presented QR standard (same as VietQR/PromptPay)
   */
  private static formatPayment(payment: PaymentData): string {
    // EMVCo Merchant Presented QR format
    // ID 00 = Payload Format Indicator (01 = MPQR)
    // ID 01 = Point of Initiation (11 = static, 12 = dynamic)
    // ID 26 = Merchant Account Info (contains sub-tags)
    //   ID 00 = GUID (com.vietqr)
    //   ID 01 = Bank BIN
    //   ID 02 = Account Number
    // ID 30 = Additional Data (contains sub-tags)
    //   ID 01 = Account Name
    // ID 54 = Transaction Amount
    // ID 58 = Country Code
    // ID 63 = CRC

    const isDynamic = payment.amount && payment.amount.length > 0;

    // Build Merchant Account Info (ID 26)
    const guid = '00' + '06' + 'A000000727';  // VietQR GUID
    const bin = '01' + this.padLength(payment.bankBin) + payment.bankBin;
    const account = '02' + this.padLength(payment.accountNo) + payment.accountNo;
    const merchantInfo = guid + bin + account;
    const tag26 = '26' + this.padLength(merchantInfo) + merchantInfo;

    // Build payload
    let payload = '000201';  // ID 00 + 01 (MPQR)
    payload += isDynamic ? '010212' : '010211';  // ID 01 (dynamic/static)
    payload += tag26;

    // Amount (ID 54) - only for dynamic
    if (isDynamic) {
      payload += '54' + this.padLength(payment.amount) + payment.amount;
    }

    // Country code (ID 58)
    payload += '5802VN';

    // Account name in additional data (ID 30, sub-ID 01)
    if (payment.accountName) {
      const nameInfo = '01' + this.padLength(payment.accountName) + payment.accountName;
      payload += '30' + this.padLength(nameInfo) + nameInfo;
    }

    // CRC placeholder (ID 63) - will be calculated
    payload += '6304';

    // Calculate CRC16-CCITT
    const crc = this.crc16(payload);
    payload += crc;

    return payload;
  }

  private static padLength(value: string): string {
    const len = value.length;
    return (len < 10 ? '0' : '') + len.toString();
  }

  private static crc16(str: string): string {
    let crc = 0xFFFF;
    for (let i = 0; i < str.length; i++) {
      crc ^= str.charCodeAt(i) << 8;
      for (let j = 0; j < 8; j++) {
        if ((crc & 0x8000) !== 0) {
          crc = (crc << 1) ^ 0x1021;
        } else {
          crc = crc << 1;
        }
      }
      crc &= 0xFFFF;
    }
    return crc.toString(16).toUpperCase().padStart(4, '0');
  }

  /**
   * Generate QR code matrix for Canvas rendering
   * Returns boolean[][] where true = dark module, false = light module
   */
  static generateMatrix(content: string): boolean[][] {
    const size = 21; // Version 1 QR code
    const matrix: boolean[][] = [];
    for (let i = 0; i < size; i++) {
      const row: boolean[] = [];
      for (let j = 0; j < size; j++) {
        row.push(false);
      }
      matrix.push(row);
    }

    // Add finder patterns
    this.addFinderPattern(matrix, 0, 0);
    this.addFinderPattern(matrix, 0, size - 7);
    this.addFinderPattern(matrix, size - 7, 0);

    // Add timing patterns
    for (let i = 8; i < size - 8; i++) {
      matrix[6][i] = i % 2 === 0;
      matrix[i][6] = i % 2 === 0;
    }

    // Add data pattern (hash-based)
    const hash = this.simpleHash(content);
    for (let row = 8; row < size - 1; row++) {
      for (let col = 8; col < size - 1; col++) {
        if (row > 6 && col > 6) {
          const index = (row * size + col) % hash.length;
          matrix[row][col] = hash[index] === 1;
        }
      }
    }

    return matrix;
  }

  private static addFinderPattern(matrix: boolean[][], startX: number, startY: number): void {
    for (let i = 0; i < 7; i++) {
      for (let j = 0; j < 7; j++) {
        if (i === 0 || i === 6 || j === 0 || j === 6 ||
          (i >= 2 && i <= 4 && j >= 2 && j <= 4)) {
          matrix[startY + i][startX + j] = true;
        }
      }
    }
  }

  private static simpleHash(content: string): number[] {
    const result: number[] = [];
    for (let i = 0; i < content.length; i++) {
      result.push(content.charCodeAt(i) % 2);
    }
    // Pad if needed
    while (result.length < 100) {
      result.push(result[result.length - 1] ^ 1);
    }
    return result;
  }

  /**
   * Get recommended error correction level
   */
  static getErrorCorrectionLevel(contentType: string): string {
    switch (contentType) {
      case ContentType.URL:
        return 'M';
      case ContentType.WIFI:
        return 'M';
      default:
        return 'L';
    }
  }

  /**
   * Estimate QR code version needed
   */
  static estimateVersion(contentLength: number): number {
    if (contentLength <= 25) return 1;
    if (contentLength <= 47) return 2;
    if (contentLength <= 77) return 3;
    if (contentLength <= 114) return 4;
    if (contentLength <= 154) return 5;
    return Math.min(10, Math.ceil(contentLength / 50));
  }
}
