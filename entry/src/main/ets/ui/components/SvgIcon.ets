import { AppColors } from '../theme/Color';

@Component
export struct SvgIcon {
  @Prop icon: string = '';
  @Prop size: number = 24;
  @Prop color: ResourceColor = AppColors.TEXT_PRIMARY;

  build() {
    Text(this.icon)
      .fontSize(this.size)
      .fontColor(this.color)
  }
}

@Component
export struct TabIcon {
  @Prop icon: string = '';
  @Prop isActive: boolean = false;
  @Prop activeColor: ResourceColor = AppColors.PRIMARY_COLOR;
  @Prop inactiveColor: ResourceColor = AppColors.TEXT_TERTIARY;

  build() {
    Text(this.icon)
      .fontSize(24)
      .fontColor(this.isActive ? this.activeColor : this.inactiveColor)
  }
}

@Component
export struct FeatureIcon {
  @Prop icon: string = '';
  @Prop bgColor: ResourceColor = AppColors.PRIMARY_LIGHT;
  @Prop iconColor: ResourceColor = AppColors.PRIMARY_COLOR;
  @Prop size: number = 28;

  build() {
    Column() {
      Text(this.icon)
        .fontSize(this.size)
        .fontColor(this.iconColor)
    }
    .width(56)
    .height(56)
    .borderRadius(16)
    .backgroundColor(this.bgColor)
    .justifyContent(FlexAlign.Center)
  }
}
