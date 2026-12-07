import { AppColors } from '../ui/theme/Color';
import { CartItem } from '../data/CartItem';
import { MockDataRepository } from '../data/MockDataRepository';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager, PageUrls } from '../common/Router';

@Entry
@Component
struct Cart {
  @State cartItems: CartItem[] = [];
  @State selectedItems: Set<number> = new Set();

  aboutToAppear() {
    const cartData = MockDataRepository.getCartItems();
    this.cartItems = cartData || [];
  }

  get totalPrice(): number {
    let total = 0;
    if (!this.cartItems || this.cartItems.length === 0) {
      return total;
    }
    for (let item of this.cartItems) {
      if (item && this.selectedItems.has(item.id)) {
        const price = item.productPrice || 0;
        const quantity = item.quantity || 0;
        total += price * quantity;
      }
    }
    return total;
  }

  get isAllSelected(): boolean {
    return this.cartItems.length > 0 && this.selectedItems.size === this.cartItems.length;
  }

  build() {
    Column() {
      this.Header()

      if (this.cartItems.length === 0) {
        this.EmptyState()
      } else {
        this.CartList()
        this.CheckoutBar()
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

      Text('购物车')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Button() {
        Text('编辑')
          .fontSize(14)
          .fontColor(AppColors.PRIMARY_COLOR)
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        ToastUtil.show('编辑功能开发中');
      })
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
        Text('🛒')
          .fontSize(80)
      }
      .width(140)
      .height(140)
      .borderRadius(70)
      .backgroundColor(AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Text('购物车是空的')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24 })

      Button() {
        Text('去逛逛')
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .margin({ top: 32 })
      .padding({ left: 32, right: 32, top: 12, bottom: 12 })
      .borderRadius(24)
      .backgroundColor(AppColors.PRIMARY_COLOR)
      .onClick(() => {
        RouterManager.back();
      })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  CartList() {
    Scroll() {
      Column({ space: 12 }) {
        ForEach(this.cartItems, (item: CartItem) => {
          this.CartItemCard(item)
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 100 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  CartItemCard(item: CartItem) {
    Row() {
      this.SelectButton(item)

      Column() {
        Text('🐾')
          .fontSize(28)
      }
      .width(64)
      .height(64)
      .borderRadius(16)
      .backgroundColor('#FEF3C7')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(item.productName || '')
          .fontSize(14)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(`¥${(item.productPrice || 0).toFixed(1)}`)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.PRIMARY_COLOR)
          .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 14 })

      this.QuantityControl(item)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(18)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
  }

  @Builder
  SelectButton(item: CartItem) {
    Column() {
      if (this.selectedItems.has(item.id)) {
        Text('✓')
          .fontSize(14)
          .fontColor(Color.White)
      }
    }
    .width(24)
    .height(24)
    .borderRadius(12)
    .backgroundColor(this.selectedItems.has(item.id) ? AppColors.PRIMARY_COLOR : '#E2E8F0')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (this.selectedItems.has(item.id)) {
        this.selectedItems.delete(item.id);
      } else {
        this.selectedItems.add(item.id);
      }
    })
  }

  @Builder
  QuantityControl(item: CartItem) {
    Row() {
      Button() {
        Text('-')
          .fontSize(18)
          .fontColor(AppColors.TEXT_PRIMARY)
      }
      .width(32)
      .height(32)
      .borderRadius(10)
      .backgroundColor(AppColors.BG_SECONDARY)
      .onClick(() => {
        if (item.quantity > 1) {
          item.quantity--;
        }
      })

      Text(`${item.quantity}`)
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ left: 12, right: 12 })
        .textAlign(TextAlign.Center)

      Button() {
        Text('+')
          .fontSize(18)
          .fontColor(AppColors.TEXT_PRIMARY)
      }
      .width(32)
      .height(32)
      .borderRadius(10)
      .backgroundColor(AppColors.BG_SECONDARY)
      .onClick(() => {
        item.quantity++;
      })
    }
  }

  @Builder
  CheckoutBar() {
    Row() {
      this.SelectAllButton()

      Column() {
        Text('合计:')
          .fontSize(13)
          .fontColor(AppColors.TEXT_SECONDARY)
        Text(`¥${(this.totalPrice || 0).toFixed(1)}`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.PRIMARY_COLOR)
      }
      .alignItems(HorizontalAlign.End)
      .margin({ right: 16 })

      Button() {
        Text('结算')
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .padding({ left: 28, right: 28, top: 12, bottom: 12 })
      .borderRadius(24)
      .backgroundColor(this.selectedItems.size > 0 ? AppColors.PRIMARY_COLOR : '#E2E8F0')
      .onClick(() => {
        if (this.selectedItems.size === 0) {
          ToastUtil.show('请选择商品');
        } else {
          ToastUtil.show('订单提交成功！');
          RouterManager.push(PageUrls.MY_ORDERS);
        }
      })
    }
    .width('100%')
    .height(72)
    .padding({ left: 20, right: 20 })
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  SelectAllButton() {
    Row() {
      Column() {
        if (this.isAllSelected) {
          Text('✓')
            .fontSize(14)
            .fontColor(Color.White)
        }
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .backgroundColor(this.isAllSelected ? AppColors.PRIMARY_COLOR : '#E2E8F0')
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        if (this.isAllSelected) {
          this.selectedItems.clear();
        } else {
          this.selectedItems.clear();
          for (let item of this.cartItems) {
            this.selectedItems.add(item.id);
          }
        }
      })

      Text('全选')
        .fontSize(14)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ left: 10 })
    }
  }
}
