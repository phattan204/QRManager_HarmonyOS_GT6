/**
 * QR Code data model - Lite ArkTS compatible (v1)
 * Content types: Text, URL, WiFi, Payment
 * No enum, no Omit, no Partial, no Record utility types
 */

// Replace enum with const objects (Lite ArkTS doesn't support enum)
export const QRType = {
  QR_CODE: 'qr'
} as const;

export const ContentType = {
  TEXT: 'text',
  URL: 'url',
  WIFI: 'wifi',
  PAYMENT: 'payment'
} as const;

export interface WifiData {
  ssid: string;
  password: string;
  encryption: string; // 'WPA' | 'WEP' | 'none' - use string for Lite
  hidden?: boolean;
}

export interface PaymentData {
  bankBin: string;       // Bank ID (BIN), e.g. 970415
  accountNo: string;     // Account number
  accountName: string;   // Account holder name
  amount: string;        // Amount (optional, can be empty)
}

export interface QRCodeItem {
  id: string;
  type: string; // QRType values
  contentType: string; // ContentType values
  content: string;
  label?: string;
  createdAt: number;
  updatedAt: number;
  favorite: boolean;
  scanCount: number;
  wifiData?: WifiData;
  paymentData?: PaymentData;
}

// Replace Omit<QRCodeItem, ...> with explicit create params interface
export interface QRCodeCreateParams {
  type: string;
  contentType: string;
  content: string;
  label?: string;
  wifiData?: WifiData;
  paymentData?: PaymentData;
}

// Replace Partial<QRCodeItem> with explicit update params interface (Lite ArkTS compatible)
export interface QRCodeUpdateParams {
  type?: string;
  contentType?: string;
  content?: string;
  label?: string;
  favorite?: boolean;
  scanCount?: number;
  wifiData?: WifiData;
  paymentData?: PaymentData;
}
