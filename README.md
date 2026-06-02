# QR Manager for HUAWEI Watch GT 6

A HarmonyOS ArkTS application for storing, managing, and creating QR/Barcodes on wearable devices.

## Features

- **Storage**: Save QR codes and barcodes locally on your watch
- **Management**: Browse, search, favorite, and delete saved codes
- **Create**: Generate QR codes from:
  - Plain text
  - URLs
  - Contact cards (vCard)
  - WiFi credentials
  - Email addresses
  - Phone numbers
- **Scan**: Camera-based QR/Barcode scanner (requires camera permission)
- **Circular UI**: Modern interface optimized for 466×466 circular AMOLED display

## Project Structure

```
wearos-harmony-qr/
├── AppScope/                      # Application scope configuration
│   ├── app.json5                  # App bundle info
│   └── resources/                 # Global resources
├── entry/                         # Main module
│   ├── src/main/
│   │   ├── ets/
│   │   │   ├── entryability/      # Ability lifecycle
│   │   │   │   └── EntryAbility.ets
│   │   │   ├── pages/             # UI pages
│   │   │   │   ├── Index.ets      # Home screen
│   │   │   │   ├── CreatePage.ets # Create QR code
│   │   │   │   ├── ScanPage.ets   # Scanner
│   │   │   │   ├── DetailPage.ets # QR detail view
│   │   │   │   └── SettingsPage.ets
│   │   │   ├── components/        # Reusable components
│   │   │   │   ├── QRCodeCard.ts
│   │   │   │   ├── QRCodeDisplay.ts
│   │   │   │   ├── CircularButton.ts
│   │   │   │   └── SearchBar.ts
│   │   │   ├── services/          # Business logic
│   │   │   │   ├── DatabaseService.ts
│   │   │   │   ├── QRCodeGenerator.ts
│   │   │   │   └── BarcodeScanner.ts
│   │   │   ├── models/            # Data models
│   │   │   │   └── QRCodeItem.ts
│   │   │   └── utils/             # Utilities
│   │   │       └── Logger.ts
│   │   ├── resources/             # UI resources
│   │   │   ├── base/
│   │   │   │   ├── element/       # Colors, strings
│   │   │   │   ├── media/         # Icons, images
│   │   │   │   └── profile/       # Page config
│   │   │   └── rawfile/           # Raw assets
│   │   └── module.json5           # Module config
│   └── oh-package.json5
├── build-profile.json5
└── oh-package.json5
```

## Tech Stack

- **Language**: ArkTS (TypeScript for HarmonyOS)
- **UI Framework**: ArkUI (Declarative UI)
- **Storage**: @ohos.data.preferences
- **Camera**: @ohos.multimedia.camera
- **Target**: HarmonyOS 5.0+ (API 12)
- **Device**: Wearable (HUAWEI Watch GT 6)

## Prerequisites

1. **DevEco Studio** 5.0+ installed
2. **HarmonyOS SDK** API 12+
3. **HUAWEI Watch GT 6** or compatible wearable device
4. **Device connected** via USB or wireless debugging

## Getting Started

### 1. Open Project

```bash
# Open in DevEco Studio
# File > Open > Select wearos-harmony-qr folder
```

### 2. Configure Signing

1. Go to `File > Project Structure > Signing Configs`
2. Create a new signing config or use automatic signing
3. Configure your HarmonyOS certificate

### 3. Build & Run

1. Connect your HUAWEI Watch GT 6 via USB
2. Enable developer mode on the watch
3. Click **Run** (Shift+F10) in DevEco Studio
4. Select the connected device

## Usage

### Creating QR Codes

1. Tap **Create** from the bottom navigation
2. Select content type (Text, URL, Contact, WiFi, etc.)
3. Enter the content
4. Optionally add a label
5. Tap **Create QR Code**

### Scanning QR Codes

1. Tap **Scan** from the bottom navigation
2. Grant camera permission if prompted
3. Point watch camera at QR/Barcode
4. Tap **Save** when detected

### Managing Saved Codes

- **Browse**: Scroll through saved items on home screen
- **Search**: Use search bar to filter items
- **Favorite**: Tap star icon to mark important items
- **View**: Tap item to see full QR code
- **Delete**: Swipe or use delete button in detail view

## Permissions

The app requires the following permission:

```json
{
  "name": "ohos.permission.CAMERA",
  "reason": "Required for scanning QR/Barcodes",
  "usedScene": {
    "abilities": ["EntryAbility"],
    "when": "inuse"
  }
}
```

## Display Specifications

Optimized for HUAWEI Watch GT 6:
- **Resolution**: 466 × 466 pixels
- **Display Type**: Circular AMOLED
- **Pixel Density**: ~326 PPI
- **UI Radius**: All elements designed for circular viewport

## Development Notes

### QR Code Generation

The current implementation includes a basic QR encoding algorithm. For production use, integrate a proper QR encoding library or use HarmonyOS native APIs.

### Camera Integration

The scanner uses `@ohos.multimedia.camera` for camera access. QR detection logic should be enhanced with a proper computer vision library for production.

### Storage Limits

Using Preferences API for local storage. Suitable for ~100-200 QR codes. For larger datasets, consider migrating to SQLite.

## License

MIT License

## Contributing

Contributions welcome! Please follow these guidelines:
- Use ArkTS best practices
- Maintain circular display optimization
- Test on actual hardware
- Follow existing code structure
