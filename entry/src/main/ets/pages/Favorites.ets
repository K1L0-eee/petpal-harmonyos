import { AppColors } from '../ui/theme/Color';
import { Product } from '../data/Product';
import { MockDataRepository } from '../data/MockDataRepository';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager } from '../common/Router';

@Entry
@Component
struct Favorites {
  @State products: Product[] = [];

  aboutToAppear() {
    this.products = MockDataRepository.getProducts().slice(0, 4);
  }

  build() {
    Column() {
      this.Header()

      if (this.products.length === 0) {
        this.EmptyState()
      } else {
        this.ProductList()
      }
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

      Text('我的收藏')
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
  EmptyState() {
    Column() {
      Column() {
        Text('❤')
          .fontSize(72)
      }
      .width(130)
      .height(130)
      .borderRadius(65)
      .backgroundColor(AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Text('还没有收藏')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24 })

      Text('去逛逛商城发现喜欢的商品吧！')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
        .padding({ left: 40, right: 40 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  ProductList() {
    Scroll() {
      Grid() {
        ForEach(this.products, (product: Product) => {
          GridItem() {
            this.FavoriteItem(product)
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 100 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  FavoriteItem(product: Product) {
    Column() {
      Column() {
        Text('🐾')
          .fontSize(40)
        Row() {
          Text('❤')
            .fontSize(18)
            .fontColor(AppColors.PRIMARY_COLOR)
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .padding({ right: 10, top: 10 })
      }
      .width('100%')
      .height(130)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .backgroundColor('#FEF3C7')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(product.name)
          .fontSize(13)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text('¥' + product.price.toFixed(1))
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.PRIMARY_COLOR)
          Blank()
          Button() {
            Text('+')
              .fontSize(18)
              .fontColor(Color.White)
          }
          .width(28)
          .height(28)
          .borderRadius(14)
          .backgroundColor(AppColors.PRIMARY_COLOR)
          .onClick(() => {
            ToastUtil.show('已添加到购物车');
          })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('100%')
      .padding(12)
    }
    .width('100%')
    .borderRadius(16)
    .backgroundColor(AppColors.CARD_BG)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      ToastUtil.show('查看商品详情');
    })
  }
}
