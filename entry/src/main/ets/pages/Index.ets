import { QRCodeItem } from '../models/QRCodeItem';
import { DatabaseService } from '../services/DatabaseService';
import { QRCodeCard, SearchBar } from '../components';
import router from '@ohos.router';

/**
 * Home Page - Main screen showing saved QR codes (v1)
 * Lite ArkTS compatible - scanner removed for v1
 */
@Entry
@Component
struct Index {
  @State items: QRCodeItem[] = [];
  @State filteredItems: QRCodeItem[] = [];
  @State searchText: string = '';
  @State selectedId: string = '';
  @State isLoading: boolean = true;
  @State showFavoritesOnly: boolean = false;

  private database: DatabaseService = DatabaseService.getInstance();

  aboutToAppear() {
    this.loadItems();
  }

  loadItems() {
    try {
      const allItems = this.database.getAll();
      this.items = allItems;
      this.filterItems();
    } catch (error) {
      console.error('[Index] Load failed:', error);
    } finally {
      this.isLoading = false;
    }
  }

  filterItems() {
    let result = this.items;

    if (this.showFavoritesOnly) {
      result = result.filter(item => item.favorite);
    }

    if (this.searchText) {
      const query = this.searchText.toLowerCase();
      result = result.filter(item =>
        (item.label && item.label.toLowerCase().includes(query)) ||
        item.content.toLowerCase().includes(query)
      );
    }

    this.filteredItems = result;
  }

  build() {
    Stack() {
      Column() {
        // Header
        Row() {
          Text('QR Manager')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))

          Blank()

          // Favorites filter
          Button() {
            Image(this.showFavoritesOnly ? $r('app.media.icon_favorite_filled') : $r('app.media.icon_favorite_outline'))
              .width(20)
              .height(20)
              .fillColor(this.showFavoritesOnly ? $r('app.color.accent_primary') : $r('app.color.text_secondary'))
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor($r('app.color.background_secondary'))
          .onClick(() => {
            this.showFavoritesOnly = !this.showFavoritesOnly;
            this.filterItems();
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 8 })

        // Search bar
        SearchBar({ searchText: this.searchText })
          .onChange((query: string) => {
            this.searchText = query;
            this.filterItems();
          })
          .onSearch((query: string) => {
            this.searchText = query;
            this.filterItems();
          })
          .margin({ top: 8, left: 16, right: 16 })

        // Content list
        if (this.isLoading) {
          Column() {
            LoadingProgress()
              .width(40)
              .height(40)
              .color($r('app.color.accent_primary'))
            Text('Loading...')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.filteredItems.length === 0) {
          Column() {
            Image(this.searchText || this.showFavoritesOnly ? $r('app.media.icon_empty_search') : $r('app.media.icon_empty'))
              .width(64)
              .height(64)
              .fillColor($r('app.color.text_hint'))
            Text(this.searchText || this.showFavoritesOnly ? 'No matches' : $r('app.string.msg_no_items'))
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List() {
            ForEach(this.filteredItems, (item: QRCodeItem) => {
              ListItem() {
                QRCodeCard({
                  itemId: item.id,
                  itemType: item.type,
                  itemContentType: item.contentType,
                  itemContent: item.content,
                  itemLabel: item.label || '',
                  itemScanCount: item.scanCount,
                  itemFavorite: item.favorite,
                  isSelected: this.selectedId === item.id,
                  onSelect: () => {
                    this.selectedId = item.id;
                    router.pushUrl({
                      url: 'pages/DetailPage',
                      params: { itemId: item.id }
                    });
                  },
                  onFavorite: () => {
                    this.database.toggleFavorite(item.id);
                    this.loadItems();
                  }
                })
              }
              .margin({ bottom: 8 })
            }, (item: QRCodeItem) => item.id)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: 16, right: 16, top: 16, bottom: 16 })
          .scrollBar(BarState.Off)
        }

        // Bottom navigation (Home + Create + Settings only, no Scan)
        Row() {
          // Home button
          Column() {
            Image($r('app.media.icon_home_filled'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.accent_primary'))
            Text('Home')
              .fontSize(10)
              .fontColor($r('app.color.accent_primary'))
              .margin({ top: 4 })
          }
          .onClick(() => {})

          // Create button
          Column() {
            Image($r('app.media.icon_add'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.text_secondary'))
            Text('Create')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .onClick(() => {
            router.pushUrl({ url: 'pages/CreatePage' });
          })

          // Settings button
          Column() {
            Image($r('app.media.icon_settings'))
              .width(24)
              .height(24)
              .fillColor($r('app.color.text_secondary'))
            Text('Settings')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .margin({ top: 4 })
          }
          .onClick(() => {
            router.pushUrl({ url: 'pages/SettingsPage' });
          })
        }
        .width('100%')
        .height(72)
        .backgroundColor($r('app.color.background_secondary'))
        .justifyContent(FlexAlign.SpaceAround)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .backgroundColor($r('app.color.background_primary'))
    }
  }
}
