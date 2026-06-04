/**
 * Circular Button Component - Lite ArkTS compatible
 * Simplified gesture handling for Lite runtime
 * Props renamed to avoid collision with CustomComponent built-in attributes
 */
@Component
export struct CircularButton {
  @Prop label: string = '';
  @Prop icon?: Resource;
  @Prop bgColor: Resource = $r('app.color.accent_primary');
  @Prop textColor: Resource = $r('app.color.background_primary');
  @Prop buttonSize: string = 'medium'; // 'small' | 'medium' | 'large'
  @Prop disabled: boolean = false;

  @State private isPressed: boolean = false;

  private getSizeValue(): number {
    if (this.buttonSize === 'small') return 40;
    if (this.buttonSize === 'large') return 64;
    return 48; // medium
  }

  private getFontSize(): number {
    if (this.buttonSize === 'small') return 12;
    if (this.buttonSize === 'large') return 16;
    return 14; // medium
  }

  build() {
    Column() {
      if (this.icon) {
        Image(this.icon)
          .width(20)
          .height(20)
          .fillColor(this.isPressed ? $r('app.color.text_hint') : this.textColor)
      }

      if (this.label) {
        Text(this.label)
          .fontSize(this.getFontSize())
          .fontWeight(FontWeight.Medium)
          .fontColor(this.isPressed ? $r('app.color.text_hint') : this.textColor)
          .margin({ top: this.icon ? 4 : 0 })
      }
    }
    .width(this.getSizeValue())
      .height(this.getSizeValue())
      .borderRadius(this.getSizeValue() / 2)
      .backgroundColor(this.disabled ? $r('app.color.background_secondary') : this.bgColor)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .opacity(this.disabled ? 0.5 : 1)
      .onClick(() => {
        if (!this.disabled) {
          // Click handled by parent via .onClick() on component instance
        }
      })
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Down && !this.disabled) {
          this.isPressed = true;
        } else if (event.type === TouchType.Up && !this.disabled) {
          this.isPressed = false;
        }
      })
  }
}
