# QR Manager for HarmonyOS - Architecture Specification

**Version:** 1.0.0  
**Target Platform:** HarmonyOS 5.0+ (API 12)  
**Device:** HUAWEI Watch GT 6 (Wearable)  
**Display:** 466×466 Circular AMOLED  

---

## 1. System Overview

### 1.1 Application Purpose

QR Manager is a native HarmonyOS wearable application for storing, managing, creating, and scanning QR codes and barcodes. The application is optimized for circular watch displays with a modern, glanceable UI.

### 1.2 Core Features

| Feature | Description | Priority |
|---------|-------------|----------|
| Storage | Local persistence of QR/barcode data | P0 |
| Management | Browse, search, favorite, delete | P0 |
| Create | Generate QR from multiple content types | P0 |
| Scan | Camera-based QR/barcode detection | P1 |
| Preview | Real-time QR preview during creation | P1 |
| Share | Export/share QR codes | P2 |

### 1.3 Supported Content Types

```typescript
enum ContentType {
  TEXT = 'text',      // Plain text content
  URL = 'url',        // Web URLs (auto-prefixes https://)
  CONTACT = 'contact',// vCard 3.0 format
  WIFI = 'wifi',      // WiFi credentials (WPA/WEP/none)
  EMAIL = 'email',    // Email addresses (mailto:)
  PHONE = 'phone',    // Phone numbers (tel:)
  SMS = 'sms'         // SMS numbers (smsto:)
}
```

---

## 2. Architecture Overview

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │   Index     │   Create    │    Scan     │   Detail    │  │
│  │   Page      │    Page     │    Page     │    Page     │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │  QRCodeCard │ QRCodeDisplay│CircularBtn  │  SearchBar  │  │
│  │  Component  │  Component  │  Component  │  Component  │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                    Business Logic Layer                      │
│  ┌─────────────────┬─────────────────┬─────────────────┐    │
│  │  DatabaseService│ QRCodeGenerator │ BarcodeScanner  │    │
│  │   (Storage)     │   (Encoding)    │   (Detection)   │    │
│  └─────────────────┴─────────────────┴─────────────────┘    │
├─────────────────────────────────────────────────────────────┤
│                      Data Layer                              │
│  ┌─────────────────┬─────────────────┐                       │
│  │  @ohos.data.    │   Local Cache   │                       │
│  │  preferences    │   (Map)         │                       │
│  └─────────────────┴─────────────────┘                       │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 Design Patterns

| Pattern | Usage | Location |
|---------|-------|----------|
| Singleton | Service instances | `DatabaseService`, `BarcodeScanner` |
| Repository | Data access abstraction | `DatabaseService` |
| Factory | QR code generation | `QRCodeGenerator` |
| Observer | State updates | ArkUI `@State`, `@Prop`, `@Link` |
| Strategy | Content type formatting | `QRCodeGenerator.formatContent()` |

---

## 3. Module Structure

### 3.1 Project Directory Tree

```
wearos-harmony-qr/
├── AppScope/                          # Application-level config
│   ├── app.json5                      # Bundle name, version, icons
│   └── resources/base/element/
│       └── string.json                # Global strings
│
├── entry/                             # Main module
│   ├── src/main/
│   │   ├── module.json5               # Module config, permissions
│   │   │
│   │   ├── ets/                       # TypeScript source code
│   │   │   ├── entryability/
│   │   │   │   └── EntryAbility.ets   # App lifecycle, window setup
│   │   │   │
│   │   │   ├── pages/                 # UI Screens (5 pages)
│   │   │   │   ├── Index.ets          # Home: list + search
│   │   │   │   ├── CreatePage.ets     # Create: form + preview
│   │   │   │   ├── ScanPage.ets       # Scanner: camera view
│   │   │   │   ├── DetailPage.ets     # Detail: QR display
│   │   │   │   └── SettingsPage.ets   # Settings: config
│   │   │   │
│   │   │   ├── components/            # Reusable UI (5 components)
│   │   │   │   ├── QRCodeCard.ts      # List item card
│   │   │   │   ├── QRCodeDisplay.ts   # Full QR renderer
│   │   │   │   ├── QRCodePreview.ts   # Live preview
│   │   │   │   ├── CircularButton.ts  # Round action button
│   │   │   │   ├── SearchBar.ts       # Search input
│   │   │   │   └── index.ts           # Exports
│   │   │   │
│   │   │   ├── services/              # Business logic (3 services)
│   │   │   │   ├── DatabaseService.ts # Local storage
│   │   │   │   ├── QRCodeGenerator.ts # QR encoding
│   │   │   │   ├── BarcodeScanner.ts  # Camera scanning
│   │   │   │
│   │   │   ├── models/                # Data types
│   │   │   │   ├── QRCodeItem.ts      # Main data model
│   │   │   │   └── index.ts           # Exports
│   │   │   │
│   │   │   └── utils/                 # Utilities
│   │   │       └── Logger.ts          # Logging wrapper
│   │   │
│   │   └── resources/base/            # Resources
│   │       ├── element/
│   │       │   ├── color.json         # Color palette
│   │       │   └── string.json        # Localized strings
│   │       ├── media/                 # Icons, images (SVG/PNG)
│   │       └── profile/
│   │           └── main_pages.json    # Page routes
│   │
│   ├── build-profile.json5            # Build config
│   └── oh-package.json5               # Dependencies
│
├── build-profile.json5                # App build config
├── oh-package.json5                   # App dependencies
├── README.md                          # User documentation
└── SETUP.md                           # Setup guide
```

### 3.2 File Responsibilities

| File | Lines | Responsibility |
|------|-------|----------------|
| `EntryAbility.ets` | ~80 | App lifecycle, window configuration, DB init |
| `Index.ets` | ~180 | Home screen, list rendering, navigation |
| `CreatePage.ets` | ~350 | Form handling, live preview, validation |
| `ScanPage.ets` | ~220 | Camera control, scan result handling |
| `DetailPage.ets` | ~200 | QR display, actions (copy, share, delete) |
| `SettingsPage.ets` | ~180 | App settings, data management |
| `DatabaseService.ts` | ~150 | CRUD operations, preferences API |
| `QRCodeGenerator.ts` | ~180 | Content formatting, SVG generation |
| `BarcodeScanner.ts` | ~180 | Camera API, scan result parsing |

---

## 4. Data Models

### 4.1 Core Entities

```typescript
// Primary data model
interface QRCodeItem {
  id: string;           // Unique identifier (timestamp + random)
  type: QRType;         // 'qr' | 'barcode'
  contentType: ContentType;
  content: string;      // Raw or JSON-stringified content
  label?: string;       // User-defined label
  createdAt: number;    // Unix timestamp
  updatedAt: number;    // Unix timestamp
  favorite: boolean;    // Favorite flag
  scanCount: number;    // Usage tracking
  contactData?: ContactData;  // Structured contact info
  wifiData?: WifiData;        // Structured WiFi info
}

// vCard data structure
interface ContactData {
  name: string;
  phone?: string;
  email?: string;
  organization?: string;
  title?: string;
}

// WiFi credential structure
interface WifiData {
  ssid: string;
  password: string;
  encryption: 'WPA' | 'WEP' | 'none';
  hidden?: boolean;
}
```

### 4.2 Data Flow

```
User Input → Form State → Validation → Service → Storage
                                           ↓
UI Update ← State Change ← Notification ← Event
```

### 4.3 Storage Schema

```
Preferences File: qr_code_storage
Key: qr_codes
Value: JSON array of QRCodeItem

Cache: Map<string, QRCodeItem>
  - Key: item.id
  - Value: QRCodeItem object
```

---

## 5. Component Architecture

### 5.1 UI Component Hierarchy

```
Index (Page)
├── Header Row
│   ├── Title Text
│   └── Favorite Filter Button
├── SearchBar (Component)
├── Content Area
│   ├── Empty State
│   └── List
│       └── QRCodeCard (Component) [ForEach]
└── Bottom Navigation Row
    └── CircularButton (Component) × 4

CreatePage (Page)
├── Header Row
├── Scroll
│   ├── Type Toggle Row
│   ├── Content Type Flex
│   ├── Input Forms
│   ├── QRCodePreview (Component)
│   ├── Label Input
│   └── Create Button
└── (Live State Updates)

DetailPage (Page)
├── Header Row
├── Scroll
│   ├── QRCodeDisplay (Component)
│   ├── Content Text
│   ├── Metadata Row
│   └── Action Buttons Row
└── (Item Data from Params)
```

### 5.2 Component Props & State

| Component | Props | State | Events |
|-----------|-------|-------|--------|
| `QRCodeCard` | item, isSelected | isHovered | onSelect, onFavorite |
| `QRCodeDisplay` | item, size | svgContent | - |
| `QRCodePreview` | type, contentType, content, size | svgContent, isValid | - |
| `CircularButton` | label, icon, size, disabled | isPressed | onClick |
| `SearchBar` | placeholder, searchText (Link) | isFocused | onSearch, onCancel |

### 5.3 ArkUI State Management

```typescript
// State decorators used:
@State   - Local component state
@Prop    - One-way parent→child data flow
@Link    - Two-way data binding
@Watch   - Observe state changes (if needed)
```

---

## 6. Service Layer

### 6.1 DatabaseService

**Purpose:** Local data persistence using Preferences API

**Methods:**
```typescript
class DatabaseService {
  // Lifecycle
  initialize(): Promise<void>
  
  // CRUD
  getAll(): Promise<QRCodeItem[]>
  getById(id: string): Promise<QRCodeItem | undefined>
  create(item): Promise<QRCodeItem>
  update(id: string, updates): Promise<QRCodeItem | undefined>
  delete(id: string): Promise<boolean>
  
  // Specialized
  incrementScanCount(id: string): Promise<void>
  toggleFavorite(id: string): Promise<QRCodeItem | undefined>
  search(query: string): Promise<QRCodeItem[]>
  getFavorites(): Promise<QRCodeItem[]>
  getCount(): Promise<number>
  clear(): Promise<void>
}
```

**Storage Limits:**
- Preferences API: ~1MB total
- Estimated capacity: 100-200 QR codes
- For larger datasets: migrate to SQLite

### 6.2 QRCodeGenerator

**Purpose:** Format content and generate QR code representations

**Methods:**
```typescript
class QRCodeGenerator {
  // Content formatting
  static formatContent(contentType, data): string
  
  // QR generation
  static generateSVG(content, size): string
  
  // Utilities
  static getErrorCorrectionLevel(contentType): 'L'|'M'|'Q'|'H'
  static estimateVersion(contentLength): number
}
```

**Content Formatters:**
| Type | Format Standard | Example |
|------|-----------------|---------|
| URL | RFC 3986 | `https://example.com` |
| vCard | vCard 3.0 | `BEGIN:VCARD...END:VCARD` |
| WiFi | EPC/QR Code | `WIFI:T:WPA;S:ssid;P:pass;;` |
| Email | RFC 2368 | `mailto:user@example.com` |
| Phone | RFC 3966 | `tel:+1234567890` |
| SMS | URI Scheme | `smsto:+1234567890` |

### 6.3 BarcodeScanner

**Purpose:** Camera control and QR/barcode detection

**Methods:**
```typescript
class BarcodeScanner {
  // Lifecycle
  initialize(): Promise<void>
  startScan(config): Promise<void>
  stopScan(): Promise<void>
  
  // Processing
  processScanResult(rawContent, format): ScanResult
  parseWifiData(content): WifiData | null
  parseVCardData(content): ContactData | null
  
  // State
  isCurrentlyScanning(): boolean
}
```

**Camera Pipeline:**
```
Camera Manager → Capture Session → Image Analysis → QR Detection → Result
```

---

## 7. UI/UX Specifications

### 7.1 Display Specifications

| Attribute | Value |
|-----------|-------|
| Screen Shape | Circular |
| Resolution | 466 × 466 pixels |
| Pixel Density | ~326 PPI |
| Display Type | AMOLED |
| Color Depth | 16.7M colors |

### 7.2 Design System

**Color Palette:**
```json
{
  "background": {
    "primary": "#000000",
    "secondary": "#1A1A1A",
    "card": "#242424"
  },
  "text": {
    "primary": "#FFFFFF",
    "secondary": "#A0A0A0",
    "hint": "#666666"
  },
  "accent": {
    "primary": "#00C896",
    "secondary": "#009688",
    "error": "#CF6679",
    "success": "#4CAF50"
  }
}
```

**Typography:**
| Element | Size | Weight | Color |
|---------|------|--------|-------|
| Page Title | 20px | Bold | Primary |
| Section Header | 18px | Bold | Primary |
| Card Title | 14px | Medium | Primary |
| Card Subtitle | 12px | Regular | Secondary |
| Metadata | 10px | Regular | Hint |
| Button Label | 14px | Medium | Primary |

**Spacing System:**
- Base unit: 4px
- Common: 8, 12, 16, 24, 32, 48px
- Card padding: 12-16px
- Section margin: 16-24px

### 7.3 Interaction Patterns

| Gesture | Action |
|---------|--------|
| Tap | Select/activate |
| Long Press | Context menu (future) |
| Swipe (horizontal) | Navigate between tabs |
| Swipe (vertical) | Scroll content |
| Crown Rotation | Scroll (if supported) |

### 7.4 Animation Guidelines

| Animation | Duration | Easing |
|-----------|----------|--------|
| Page Transition | 300ms | Ease-out |
| Button Press | 100ms | Linear |
| List Item Reveal | 200ms | Ease-out |
| Loading Indicator | Continuous | Linear |

---

## 8. Security Considerations

### 8.1 Data Protection

| Concern | Mitigation |
|---------|------------|
| Local storage encryption | Preferences API (sandboxed) |
| Sensitive data (WiFi passwords) | Stored in app sandbox only |
| Camera permission | Runtime permission request |
| Data export | User-initiated only |

### 8.2 Permission Model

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

**Permission Flow:**
1. User taps Scan button
2. System shows permission dialog
3. On grant: camera starts
4. On deny: show error with retry option

---

## 9. Performance Considerations

### 9.1 Optimization Strategies

| Area | Strategy |
|------|----------|
| Storage | In-memory cache (Map) + lazy persistence |
| Rendering | Virtualized lists, clipped QR rendering |
| QR Generation | SVG-based, sized appropriately |
| Camera | Background scan loop with throttling |

### 9.2 Resource Limits

| Resource | Limit | Notes |
|----------|-------|-------|
| Storage | ~1MB | Preferences API |
| Memory | 64MB | Wearable constraint |
| QR Code Size | 220px max | Display fitting |
| List Items | 100+ | With virtualization |

### 9.3 Battery Optimization

- Camera auto-stops after 30s inactivity
- Dark theme for AMOLED efficiency
- Minimal background processing
- Debounced search input

---

## 10. Error Handling

### 10.1 Error Categories

| Category | Handling |
|----------|----------|
| Storage errors | Log + user notification |
| Camera errors | Graceful fallback + retry |
| Invalid content | Form validation |
| Network (none) | N/A - offline first |

### 10.2 Error Boundaries

```typescript
try {
  await service.operation();
} catch (error) {
  Logger.error(TAG, `Operation failed: ${error}`);
  // Show user-friendly message
  // Optionally retry
}
```

---

## 11. Testing Strategy

### 11.1 Test Categories

| Type | Coverage | Tools |
|------|----------|-------|
| Unit | Services, utilities | Hypium |
| Component | UI components | DevEco Preview |
| Integration | Page flows | Manual testing |
| E2E | Full user journeys | Device testing |

### 11.2 Critical Test Scenarios

1. Create QR code with all content types
2. Scan and save QR/barcode
3. Search and filter functionality
4. Favorite toggle persistence
5. Delete confirmation flow
6. Empty state handling
7. Storage limit behavior

---

## 12. Future Enhancements

### 12.1 Planned Features (v1.1+)

- [ ] QR code history/audit log
- [ ] Batch import/export (JSON)
- [ ] Custom QR styling (colors, logo)
- [ ] Barcode format expansion (Code 128, EAN-13)
- [ ] Cloud sync (Huawei Cloud)
- [ ] Complications/watch face integration

### 12.2 Technical Debt

- [ ] Replace placeholder QR encoding with native library
- [ ] Implement proper QR detection (ZXing or similar)
- [ ] Migrate to SQLite for larger datasets
- [ ] Add comprehensive unit tests
- [ ] Implement accessibility features

---

## 13. Dependencies

### 13.1 System APIs

| API | Module | Usage |
|-----|--------|-------|
| `@ohos.data.preferences` | Storage | Local data persistence |
| `@ohos.multimedia.camera` | Camera | QR scanning |
| `@kit.ArkUI` | UI | Declarative UI framework |
| `@kit.AbilityKit` | Lifecycle | App lifecycle management |
| `@kit.PerformanceAnalysisKit` | Logging | Debug logging |

### 13.2 External Libraries

| Package | Version | Purpose |
|---------|---------|---------|
| `@ohos/hypium` | 1.0.18 | Unit testing |
| `@ohos/lite-xlsx` | ^1.0.0 | Data export (optional) |

---

## 14. Glossary

| Term | Definition |
|------|------------|
| ArkTS | TypeScript superset for HarmonyOS |
| ArkUI | Declarative UI framework |
| Ability | App component (similar to Activity) |
| Preferences | Key-value storage API |
| HDC | HarmonyOS Device Connector (CLI tool) |
| HAP | HarmonyOS Ability Package (installable) |

---

## Appendix A: File Change Log

| Date | File | Change |
|------|------|--------|
| 2026-01-06 | All | Initial project creation |
| 2026-01-06 | QRCodePreview.ts | Added live preview component |
| 2026-01-06 | SETUP.md | Added setup guide |
| 2026-01-06 | ARCHITECTURE.md | This document |

---

*Document Version: 1.0.0*  
*Last Updated: 2026-01-06*
