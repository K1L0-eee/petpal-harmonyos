import { AppColors } from '../theme/Color';

@Component
export struct RippleGradientButton {
  @Prop text: string = '';
  @Prop isLoading: boolean = false;
  @Prop isEnabled: boolean = true;
  onTap?: () => void = () => {};

  build() {
    Row() {
      if (this.isLoading) {
        LoadingProgress()
          .color(Color.White)
          .width(24)
          .height(24)
        Blank()
        Text(this.text)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
      } else {
        Text(this.text)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
      }
    }
    .width('100%')
    .height(52)
    .borderRadius(26)
    .justifyContent(FlexAlign.Center)
    .linearGradient({
      angle: 135,
      colors: [[AppColors.PRIMARY_COLOR, 0.0], [AppColors.SECONDARY_COLOR, 1.0]]
    })
    .opacity(this.isEnabled ? 1 : 0.5)
    .onClick(() => {
      if (this.isEnabled && !this.isLoading) {
        this.onTap?.();
      }
    })
  }
}

@Component
export struct PrimaryButton {
  @Prop text: string = '';
  @Prop isLoading: boolean = false;
  @Prop isEnabled: boolean = true;
  onTap?: () => void = () => {};

  build() {
    Row() {
      if (this.isLoading) {
        LoadingProgress()
          .color(Color.White)
          .width(20)
          .height(20)
        Blank()
        Text(this.text)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
      } else {
        Text(this.text)
          .fontColor(Color.White)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
      }
    }
    .width('100%')
    .height(48)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(AppColors.PRIMARY_COLOR)
    .opacity(this.isEnabled ? 1 : 0.5)
    .onClick(() => {
      if (this.isEnabled && !this.isLoading) {
        this.onTap?.();
      }
    })
  }
}
