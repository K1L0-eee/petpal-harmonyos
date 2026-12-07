import { AppColors } from '../ui/theme/Color';
import { Order, OrderStatus, getOrderStatusDisplayName } from '../data/Order';
import { MockDataRepository } from '../data/MockDataRepository';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager } from '../common/Router';

@Entry
@Component
struct MyOrders {
  @State orders: Order[] = [];
  @State currentTab: number = 0;
  tabs: string[] = ['全部', '待付款', '待发货', '待收货', '已完成'];

  aboutToAppear() {
    const ordersData = MockDataRepository.getOrders();
    this.orders = ordersData || [];
  }

  get filteredOrders(): Order[] {
    if (!this.orders || this.orders.length === 0) {
      return [];
    }
    if (this.currentTab === 0) {
      return this.orders;
    }
    return this.orders.filter(order => order !== undefined && order.status === this.currentTab - 1);
  }

  build() {
    Column() {
      this.Header()
      this.TabBar()

      if (this.filteredOrders.length === 0) {
        this.EmptyState()
      } else {
        this.OrdersList()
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

      Text('我的订单')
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
  TabBar() {
    Row() {
      ForEach(this.tabs, (tab: string, index: number) => {
        Column() {
          Text(tab)
            .fontSize(13)
            .fontColor(this.currentTab === index ? AppColors.PRIMARY_COLOR : AppColors.TEXT_SECONDARY)
            .fontWeight(this.currentTab === index ? FontWeight.Medium : FontWeight.Normal)
          if (this.currentTab === index) {
            Column()
              .width(20)
              .height(3)
              .backgroundColor(AppColors.PRIMARY_COLOR)
              .borderRadius(2)
              .margin({ top: 6 })
          }
        }
        .layoutWeight(1)
        .height(48)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.currentTab = index;
        })
      })
    }
    .width('100%')
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  EmptyState() {
    Column() {
      Column() {
        Text('📦')
          .fontSize(72)
      }
      .width(130)
      .height(130)
      .borderRadius(65)
      .backgroundColor(AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Text('暂无订单')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  OrdersList() {
    Scroll() {
      Column({ space: 16 }) {
        ForEach(this.filteredOrders, (order: Order) => {
          this.OrderCard(order)
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 100 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  OrderCard(order: Order) {
    Column() {
      Row() {
        Text(`订单号: ${order.orderId}`)
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
        Blank()
        Text(this.getStatusText(order.status))
          .fontSize(14)
          .fontColor(this.getStatusColor(order.status))
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ top: 14, bottom: 14 })

      Row() {
        Column() {
          Text('🐾')
            .fontSize(28)
        }
        .width(56)
        .height(56)
        .borderRadius(14)
        .backgroundColor('#FEF3C7')
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('宠物商品')
            .fontSize(14)
            .fontColor(AppColors.TEXT_PRIMARY)
            .width('100%')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text('共1件商品')
            .fontSize(12)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 14 })

        Text(`¥${order.totalAmount.toFixed(1)}`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.PRIMARY_COLOR)
      }
      .width('100%')

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ top: 14, bottom: 14 })

      Row() {
        Blank()
        this.OrderActions(order)
      }
      .width('100%')
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      ToastUtil.show(`查看订单 ${order.orderId} 详情`);
    })
  }

  @Builder
  OrderActions(order: Order) {
    Row({ space: 10 }) {
      if (order.status === OrderStatus.PENDING) {
        Button() {
          Text('取消订单')
            .fontSize(13)
            .fontColor(AppColors.TEXT_SECONDARY)
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .borderRadius(18)
        .backgroundColor(AppColors.BG_SECONDARY)
        .onClick(() => {
          ToastUtil.show('订单已取消');
        })

        Button() {
          Text('立即付款')
            .fontSize(13)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .borderRadius(18)
        .backgroundColor(AppColors.PRIMARY_COLOR)
        .onClick(() => {
          ToastUtil.show('支付成功！');
        })
      } else if (order.status === OrderStatus.SHIPPED) {
        Button() {
          Text('确认收货')
            .fontSize(13)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .borderRadius(18)
        .backgroundColor(AppColors.PRIMARY_COLOR)
        .onClick(() => {
          ToastUtil.show('确认收货成功！');
        })
      } else if (order.status === OrderStatus.COMPLETED) {
        Button() {
          Text('再次购买')
            .fontSize(13)
            .fontColor(AppColors.PRIMARY_COLOR)
        }
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .borderRadius(18)
        .border({ width: 1, color: AppColors.PRIMARY_COLOR })
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          ToastUtil.show('已添加到购物车');
        })
      }
    }
  }

  getStatusText(status: OrderStatus): string {
    return getOrderStatusDisplayName(status);
  }

  getStatusColor(status: OrderStatus): ResourceColor {
    switch (status) {
      case OrderStatus.PENDING: return AppColors.WARNING_COLOR;
      case OrderStatus.PAID: return AppColors.PRIMARY_COLOR;
      case OrderStatus.SHIPPED: return AppColors.PRIMARY_COLOR;
      case OrderStatus.COMPLETED: return AppColors.SUCCESS_COLOR;
      case OrderStatus.CANCELLED: return AppColors.TEXT_TERTIARY;
      default: return AppColors.TEXT_SECONDARY;
    }
  }
}
