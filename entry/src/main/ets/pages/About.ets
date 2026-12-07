import { AppColors } from '../ui/theme/Color';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager } from '../common/Router';

@Entry
@Component
struct About {
  build() {
    Column() {
      this.Header()

      Scroll() {
        Column() {
          this.AppInfoSection()
          this.AboutContentSection()
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 20, bottom: 100 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
  }

  @Builder
  Header() {
    Row() {
      Button() {
        Text('‹')
          .fontSize(28)
          .fontColor(AppColors.TEXT_PRIMARY)
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        RouterManager.back();
      })

      Text('关于我们')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Blank()
        .width(48)
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 12 })
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  AppInfoSection() {
    Column() {
      Column() {
        Text('🐾')
          .fontSize(48)
      }
      .width(96)
      .height(96)
      .borderRadius(28)
      .backgroundColor(AppColors.PRIMARY_COLOR)
      .justifyContent(FlexAlign.Center)
      .shadow({ radius: 12, color: AppColors.SHADOW, offsetY: 4 })

      Text('宠小伴')
        .fontSize(22)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 18 })

      Text('版本 1.0.0')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: 6 })
    }
    .width('100%')
    .padding({ top: 40, bottom: 40 })
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
  }

  @Builder
  AboutContentSection() {
    Column({ space: 16 }) {
      Column() {
        Text('应用介绍')
          .fontSize(16)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .margin({ bottom: 12 })

        Text('宠小伴是一款专为宠物主人打造的应用，帮助您更好地照顾和陪伴您的毛孩子。您可以在这里记录宠物信息、管理健康档案、购买宠物用品、咨询宠物医生。')
          .fontSize(14)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .lineHeight(22)
      }
      .width('100%')
      .padding(18)
      .backgroundColor(AppColors.CARD_BG)
      .borderRadius(20)

      Column() {
        this.InfoItem('📧', '联系我们', 'contact@petpal.com')
        Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
        this.InfoItem('🌐', '官方网站', 'www.petpal.com')
        Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
        this.InfoItem('⭐', '给我们评分', '去应用商店评分')
      }
      .width('100%')
      .padding(18)
      .backgroundColor(AppColors.CARD_BG)
      .borderRadius(20)
    }
    .width('100%')
    .margin({ top: 16 })
  }

  @Builder
  InfoItem(icon: string, label: string, value: string) {
    Row() {
      Text(icon)
        .fontSize(20)
      Text(label)
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ left: 14 })
      Blank()
      Text(value)
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
    }
    .width('100%')
    .height(56)
    .onClick(() => {
      ToastUtil.show(label);
    })
  }
}
