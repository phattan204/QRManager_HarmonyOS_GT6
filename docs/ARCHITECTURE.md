# QR Manager for HarmonyOS — Architecture Specification

**Version:** 1.0.0  
**Target Platform:** HarmonyOS 5.0+ (API 21, Lite ArkTS)  
**Device:** HUAWEI Watch GT 6 (Wearable)  
**Display:** 466×466 Circular AMOLED  

---

## 1. System Overview

### 1.1 Application Purpose

QR Manager is a native HarmonyOS Lite wearable application for storing, managing, and creating QR codes. The application is optimized for circular watch displays with a modern, glanceable UI.

### 1.2 Core Features

| Feature | Description | Priority | Status |
|---------|-------------|----------|--------|
| Storage | Local persistence of QR code data | P0 | ✅ Done |
| Management | Browse, search, favorite, delete | P0 | ✅ Done |
| Create | Generate QR from multiple content types | P0 | ✅ Done |
| Preview | Real-time QR preview during creation | P1 | ✅ Done |
| Scan | Camera-based QR/barcode detection | P1 | ❌ Planned |
| Share | Export/share QR codes | P2 | ❌ Planned |

### 1.3 Supported Content Types

```typescript
const ContentType = {
  TEXT: 'text',      // Plain text content
  URL: 'url',        // Web URLs (auto-prefixes https://)
  WIFI: 'wifi',      // WiFi credentials (WPA/WEP/none)
  PAYMENT: 'payment' // VietQR/EMVCo banking QR
} as const;
```

> **Note:** Lite ArkTS does not support `enum`. All enum-like values use `as const` objects.

### 1.4 Lite ArkTS Constraints

The Watch GT 6 runs Lite ArkTS with significant restrictions:

| Constraint | Impact |
|------------|--------|
| No `enum` | Use `as const` objects |
| No `Record`, `Omit`, `Partial` | Use explicit interfaces |
| No `$$` two-way binding | Use `@Prop` + callback pattern |
| No `@kit.*` imports | Use `@ohos.*` imports only |
| No Web/SVG rendering | Use Canvas for QR rendering |
| No `Toggle` component | Use `Switch` instead |
| No `Map` type | Use plain objects or arrays |
| No `FlexWrap` | Use `Scroll` + `Row`/`Column` |

---

## 2. Architecture Overview

### 2.1 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │   Index     │   Create    │   Detail    │  Settings   │  │
│  │   Page      │    Page     │    Page     │    Page     │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
│  ┌─────────────┬─────────────┬─────────────┬─────────────┐  │
│  │  QRCodeCard │ QRCodeDisplay│CircularBtn  │  SearchBar  │  │
│  │  Component  │  Component  │  Component  │  Component  │  │
│  └─────────────┴─────────────┴─────────────┴─────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                    Business Logic Layer                      │
│  ┌─────────────────┬─────────────────┐                      │
│  │  DatabaseService│ QRCodeGenerator │                      │
│  │   (Storage)     │   (Encoding)    │                      │
│  └─────────────────┴─────────────────┘                      │
├─────────────────────────────────────────────────────────────┤
│                      Data Layer                              │
│  ┌─────────────────┐                                       │
│  │  @ohos.file.fs  │  JSON file persistence                │
│  │  (qr_codes.json)│                                       │
│  └─────────────────┘                                       │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 Design Patterns

| Pattern | Usage | Location |
|---------|-------|----------|
| Singleton | Service instances | `DatabaseService` |
| Repository | Data access abstraction | `DatabaseService` |
| Factory | QR code generation | `QRCodeGenerator.formatContent()` |
| Strategy | Content type formatting | `QRCodeGenerator` per-type methods |
| Observer | State updates | ArkUI `@State`, `@Prop`, `@Watch` |

---

## 3. Module Structure

### 3.1 Project Directory Tree

```
wearos-harmony-qr/
├── AppScope/                          # Application-level config
│   ├── app.json5                      # Bundle name, version, icons, API version
│   └── resources/base/
│       ├── element/string.json        # Global strings
│       └── media/app_icon.svg         # App icon
│
├── entry/                             # Main module
│   ├── src/main/
│   │   ├── module.json5               # Module config, permissions, abilities
│   │   │
│   │   ├── ets/                        # ArkTS source code
│   │   │   ├── entryability/
│   │   │   │   └── EntryAbility.ets    # App lifecycle, window setup, DB init
│   │   │   ├── entrybackupability/
│   │   │   │   └── EntryBackupAbility.ets  # Backup/restore stub
│   │   │   │
│   │   │   ├── pages/                 # UI Screens (4 pages)
│   │   │   │   ├── Index.ets          # Home: list + search + favorites
│   │   │   │   ├── CreatePage.ets     # Create: form + live preview
│   │   │   │   ├── DetailPage.ets     # Detail: QR display + actions
│   │   │   │   └── SettingsPage.ets   # Settings: storage info + clear
│   │   │   │
│   │   │   ├── components/            # Reusable UI (4 components)
│   │   │   │   ├── QRCodeCard.ets     # List item card
│   │   │   │   ├── QRCodeDisplay.ets  # Full QR renderer (Canvas)
│   │   │   │   ├── QRCodePreview.ets  # Live preview (Canvas)
│   │   │   │   ├── CircularButton.ets  # Round action button
│   │   │   │   ├── SearchBar.ets      # Search input
│   │   │   │   └── index.ets          # Barrel exports
│   │   │   │
│   │   │   ├── services/              # Business logic (2 services)
│   │   │   │   ├── DatabaseService.ts # File-based JSON storage
│   │   │   │   └── QRCodeGenerator.ts # QR content encoding + matrix
│   │   │   │
│   │   │   ├── models/                # Data types
│   │   │   │   ├── QRCodeItem.ts      # Main data model + content types
│   │   │   │   └── index.ts           # Barrel exports
│   │   │   │
│   │   │   └── utils/                 # Utilities
│   │   │       └── Logger.ts          # Logging wrapper
│   │   │
│   │   └── resources/base/            # Resources
│   │       ├── element/
│   │       │   ├── color.json         # Color palette
│   │       │   ├── string.json        # Localized strings
│   │       │   └── float.json         # Float dimensions
│   │       ├── media/                 # Icons (SVG)
│   │       └── profile/
│   │           └── main_pages.json    # Page routes
│   │
│   ├── build-profile.json5            # Build config
│   └── oh-package.json5               # Dependencies
│
├── scripts/                           # Utility scripts
│   ├── import-qr.js                   # HDC import tool
│   └── qr-data-example.json           # Import format example
│
├── build-profile.json5                # App build config
├── oh-package.json5                   # App dependencies
├── README.md                          # User documentation
└── SETUP.md                           # Setup guide
```

### 3.2 File Responsibilities

| File | Lines | Responsibility |
|------|-------|----------------|
| `EntryAbility.ets` | ~67 | App lifecycle, window config, DB init, import check |
| `EntryBackupAbility.ets` | ~16 | Backup/restore stub |
| `Index.ets` | ~219 | Home screen, list, search, favorites filter |
| `CreatePage.ets` | ~530 | Form handling, live preview, validation, templates |
| `DetailPage.ets` | ~280 | QR display, content preview, delete, favorite |
| `SettingsPage.ets` | ~211 | Storage stats, clear data, about info |
| `DatabaseService.ts` | ~240 | CRUD, search, favorites, file I/O, import |
| `QRCodeGenerator.ts` | ~170 | Content formatting, QR matrix generation |
| `Logger.ts` | ~49 | Level-filtered console logging |

---

## 4. Data Models

### 4.1 Core Entities

```typescript
const QRType = {
  QR_CODE: 'qr'
} as const;

const ContentType = {
  TEXT: 'text',
  URL: 'url',
  WIFI: 'wifi',
  PAYMENT: 'payment'
} as const;

interface WifiData {
  ssid: string;
  password: string;
  encryption: string;  // 'WPA' | 'WEP' | 'none' — string for Lite
  hidden?: boolean;
}

interface PaymentData {
  bankBin: string;       // Bank ID (BIN), e.g. 970415
  accountNo: string;     // Account number
  accountName: string;   // Account holder name
  amount: string;        // Amount (optional, can be empty)
}

interface QRCodeItem {
  id: string;
  type: string;           // QRType values
  contentType: string;     // ContentType values
  content: string;
  label?: string;
  createdAt: number;
  updatedAt: number;
  favorite: boolean;
  scanCount: number;
  wifiData?: WifiData;
  paymentData?: PaymentData;
}

interface QRCodeCreateParams {
  type: string;
  contentType: string;
  content: string;
  label?: string;
  wifiData?: WifiData;
  paymentData?: PaymentData;
}

interface QRCodeUpdateParams {
  type?: string;
  contentType?: string;
  content?: string;
  label?: string;
  favorite?: boolean;
  scanCount?: number;
  wifiData?: WifiData;
  paymentData?: PaymentData;
}
```

### 4.2 Data Flow

```
User Input → Form State → Validation → DatabaseService → JSON File
                                              ↓
UI Update ← @State Change ← Service Response ← Event
```

### 4.3 Storage Schema

```
File: {filesDir}/qr_code_storage/qr_codes.json
Content: JSON array of QRCodeItem[]

In-memory: items[] (loaded on initialize, synced on every write)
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
    ├── Home Button
    ├── Create Button
    └── Settings Button

CreatePage (Page)
├── Header Row (Back + Title)
├── Scroll
│   ├── Template Picker (collapsible)
│   ├── Content Type Selector
│   ├── Input Forms (Text/URL/WiFi/Payment)
│   ├── QRCodePreview (Component, Canvas)
│   ├── Label Input
│   └── CircularButton (Create)
└── (Live State Updates via @Watch)

DetailPage (Page)
├── Header Row (Back + Title + Favorite)
├── Scroll
│   ├── QRCodeDisplay (Component, Canvas)
│   ├── Content Preview
│   ├── Metadata Row
│   └── CircularButton (Delete)
└── (Item Data from Router Params)

SettingsPage (Page)
├── Header Row (Back + Title)
├── Scroll
│   ├── Storage Section (item count + clear)
│   └── About Section
└── Confirmation Dialog (inline)
```

### 5.2 Component Props & State

| Component | Props | State | Events |
|-----------|-------|-------|--------|
| `QRCodeCard` | itemId, itemType, itemContentType, itemContent, itemLabel, itemScanCount, itemFavorite, isSelected | — | onSelect, onFavorite |
| `QRCodeDisplay` | itemId, itemType, itemContentType, itemContent, itemLabel, itemWifi*, itemBank*, qrSize | isCanvasReady | — |
| `QRCodePreview` | selectedType, selectedContentType, content, wifi*, bank*, qrSize | isValid, isCanvasReady | — |
| `CircularButton` | label, icon, bgColor, textColor, buttonSize, disabled | isPressed | — (parent uses .onClick()) |
| `SearchBar` | placeholder, searchText | — | onSearch, onChange |

> **Note:** Props `size`, `backgroundColor`, `onClick` are renamed to `qrSize`, `bgColor`, `buttonSize` to avoid collision with `CustomComponent` built-in attributes.

### 5.3 ArkUI State Management

```typescript
// State decorators used:
@State   - Local component state (mutable)
@Prop    - One-way parent→child data flow (immutable in child)
@Watch   - Observe state/prop changes, trigger Canvas redraw
```

> **Note:** `@Link` is not used. Two-way binding is replaced with `@Prop` + callback pattern for Lite compatibility.

---

## 6. Service Layer

### 6.1 DatabaseService

**Purpose:** Local data persistence using file-based JSON storage

**Implementation:** Singleton service using `@ohos.file.fs` for read/write of `qr_codes.json`.

**Methods:**
```typescript
class DatabaseService {
  // Lifecycle
  initialize(context: Context): void

  // CRUD
  getAll(): QRCodeItem[]
  getById(id: string): QRCodeItem | undefined
  create(params: QRCodeCreateParams): QRCodeItem
  update(id: string, updates: QRCodeUpdateParams): QRCodeItem | undefined
  delete(id: string): boolean

  // Specialized
  incrementScanCount(id: string): void
  toggleFavorite(id: string): QRCodeItem | undefined
  search(query: string): QRCodeItem[]
  getFavorites(): QRCodeItem[]
  getCount(): number
  clear(): void

  // Import
  importFromFile(context: Context): number
}
```

**Storage Details:**
- File path: `{context.filesDir}/qr_code_storage/qr_codes.json`
- Directory auto-created on initialize
- Full read on load, full write on every mutation
- In-memory `items[]` array for fast reads

### 6.2 QRCodeGenerator

**Purpose:** Format content and generate QR code matrix for Canvas rendering

**Methods:**
```typescript
class QRCodeGenerator {
  // Content formatting
  static formatContent(contentType: string, data): string

  // Matrix generation (for Canvas)
  static generateMatrix(content: string): boolean[][]
}
```

**Content Formatters:**
| Type | Format Standard | Example |
|------|-----------------|---------|
| Text | Plain text | `Hello World` |
| URL | RFC 3986 | `https://example.com` |
| WiFi | EPC/QR Code | `WIFI:T:WPA;S:ssid;P:pass;H:false;;` |
| Payment | EMVCo MPQR | `00020101021226...6304XXXX` |

> **⚠️ Known Issue:** `generateMatrix()` uses a simplified hash-based pattern, NOT real QR encoding. The output is visually QR-like but **not scannable**. This must be replaced with a proper QR encoding library for production use.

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
  },
  "qr": {
    "foreground": "#000000",
    "background": "#FFFFFF"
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
| Long Press | (Future: context menu) |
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
| Local storage | App sandbox (filesDir) |
| Sensitive data (WiFi passwords) | Stored in app sandbox only |
| WiFi info access | `ohos.permission.GET_WIFI_INFO` |
| Data export | User-initiated only (HDC import) |

### 8.2 Permission Model

```json
{
  "name": "ohos.permission.GET_WIFI_INFO",
  "reason": "Required for WiFi QR code creation"
}
```

---

## 9. Performance Considerations

### 9.1 Optimization Strategies

| Area | Strategy |
|------|----------|
| Storage | In-memory array + lazy file persistence |
| Rendering | Canvas-based QR (no DOM/SVG overhead) |
| QR Generation | Matrix cached per render cycle |
| Search | In-memory filter (no I/O) |

### 9.2 Resource Limits

| Resource | Limit | Notes |
|----------|-------|-------|
| Storage | ~1MB (JSON file) | Estimated 100-200 QR codes |
| Memory | 64MB | Wearable constraint |
| QR Code Size | 220px max | Display fitting |
| List Items | 100+ | ForEach (consider LazyForEach for scale) |

### 9.3 Battery Optimization

- Dark theme for AMOLED efficiency
- Minimal background processing
- No persistent network connections
- Canvas redraw only on content change (@Watch)

---

## 10. Error Handling

### 10.1 Error Categories

| Category | Handling |
|----------|----------|
| Storage errors | Log + fallback to empty state |
| Invalid content | Form validation before save |
| File I/O errors | Try-catch with Logger |
| Import errors | Skip invalid items, log warning |

### 10.2 Error Pattern

```typescript
try {
  service.operation();
} catch (error) {
  Logger.error(TAG, 'Operation failed: ' + error);
  // Graceful degradation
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
2. Search and filter functionality
3. Favorite toggle persistence
4. Delete confirmation flow
5. Empty state handling
6. Import from HDC file
7. Data persistence across app restart

---

## 12. Future Enhancements

### 12.1 Planned Features (v1.1+)

- [ ] Real QR encoding (replace hash-based stub)
- [ ] QR code scanning (ScanPage + BarcodeScanner)
- [ ] More content types (Contact, Email, Phone, SMS)
- [ ] Share/export functionality
- [ ] Custom QR styling (colors, logo)
- [ ] Batch import/export (JSON)
- [ ] Cloud sync (Huawei Cloud)
- [ ] Complications/watch face integration

### 12.2 Technical Debt

- [ ] Replace placeholder QR encoding with native library
- [ ] Add comprehensive unit tests
- [ ] Replace `globalThis.abilityContext` with proper context passing
- [ ] Replace hardcoded strings with `$r()` resource references
- [ ] Add data corruption recovery
- [ ] Implement accessibility features
- [ ] Migrate to SQLite for larger datasets

---

## 13. Dependencies

### 13.1 System APIs

| API | Module | Usage |
|-----|--------|-------|
| `@ohos.file.fs` | File I/O | JSON file read/write |
| `@ohos.router` | Navigation | Page routing |
| `@ohos.hilog` | Logging | System logging |
| `@ohos.window` | Window | Window management |
| `@ohos.app.ability.UIAbility` | Lifecycle | App lifecycle |
| `@ohos.base` | Types | BusinessError type |

### 13.2 Dev Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `@ohos/hypium` | 1.0.24 | Unit testing |
| `@ohos/hamock` | 1.0.0 | Mocking |

---

## 14. Glossary

| Term | Definition |
|------|------------|
| Lite ArkTS | Restricted ArkTS subset for wearable devices |
| ArkUI | Declarative UI framework |
| Ability | App component (similar to Activity) |
| HDC | HarmonyOS Device Connector (CLI tool) |
| HAP | HarmonyOS Ability Package (installable) |
| Canvas | 2D drawing API for QR rendering |

---

## Appendix A: File Change Log

| Date | File | Change |
|------|------|--------|
| 2026-01-06 | All | Initial project creation |
| 2026-06-02 | All | Lite ArkTS migration: API 21, @ohos.* imports, Canvas QR, file storage |
| 2026-06-02 | Components | Renamed props to avoid CustomComponent collision |
| 2026-06-02 | DatabaseService | Migrated from @ohos.data.storage to @ohos.file.fs |
| 2026-06-03 | Components | Removed dead props (onButtonClick, onCancel, isFocused) |
| 2026-06-03 | QRCodeGenerator | Removed unused methods, Logger import |
| 2026-06-03 | EntryBackupAbility | Replaced @kit.* with @ohos.* imports |
| 2026-06-03 | ARCHITECTURE.md | Full rewrite to match v1 scope |

---

*Document Version: 1.1.0*  
*Last Updated: 2026-06-03*
