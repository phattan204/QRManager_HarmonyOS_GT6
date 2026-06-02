/**
 * Search Bar Component - Lite ArkTS compatible
 * Replaces @Link with @Prop + onChange callback pattern
 */
@Component
export struct SearchBar {
  @Prop placeholder: string = 'Search...';
  @Prop searchText: string = '';
  onSearch?: (query: string) => void;
  onCancel?: () => void;
  onChange?: (query: string) => void;

  @State private isFocused: boolean = false;

  build() {
    Row() {
      // Search icon
      Image($r('app.media.icon_search'))
        .width(18)
        .height(18)
        .fillColor($r('app.color.text_hint'))

      // Input field
      TextInput({ text: this.searchText, placeholder: this.placeholder })
        .layoutWeight(1)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .placeholderColor($r('app.color.text_hint'))
        .backgroundColor(Color.Transparent)
        .margin({ left: 8 })
        .onChange((value: string) => {
          this.searchText = value;
          if (this.onChange) this.onChange(value);
        })
        .onSubmit(() => {
          if (this.onSearch) this.onSearch(this.searchText);
        })

      // Clear button
      if (this.searchText) {
        Button() {
          Image($r('app.media.icon_close'))
            .width(16)
            .height(16)
            .fillColor($r('app.color.text_hint'))
        }
        .width(24)
        .height(24)
        .borderRadius(12)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.searchText = '';
          if (this.onSearch) this.onSearch('');
        })
      }
    }
    .width('100%')
    .height(44)
    .padding({ left: 12, right: 12 })
    .backgroundColor($r('app.color.background_secondary'))
    .borderRadius(22)
    .alignItems(VerticalAlign.Center)
  }
}
