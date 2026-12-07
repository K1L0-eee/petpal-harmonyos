export enum OrderStatus {
  PENDING = 0,
  PAID = 1,
  SHIPPED = 2,
  COMPLETED = 3,
  CANCELLED = 4
}

export function getOrderStatusDisplayName(status: OrderStatus): string {
  switch (status) {
    case OrderStatus.PENDING:
      return '待支付';
    case OrderStatus.PAID:
      return '已支付';
    case OrderStatus.SHIPPED:
      return '已发货';
    case OrderStatus.COMPLETED:
      return '已完成';
    case OrderStatus.CANCELLED:
      return '已取消';
    default:
      return '未知';
  }
}

export class Order {
  id: number = 0;
  orderId: string = '';
  userId: string = '';
  totalAmount: number = 0;
  status: OrderStatus = OrderStatus.PENDING;
  createAt: number = Date.now();
  payAt: number | null = null;
  shipAt: number | null = null;
  completeAt: number | null = null;

  constructor() {
  }
}

export class OrderItem {
  id: number = 0;
  orderId: string = '';
  productId: string = '';
  productName: string = '';
  productPrice: number = 0;
  productImage: string | null = null;
  quantity: number = 0;

  constructor() {
  }
}
