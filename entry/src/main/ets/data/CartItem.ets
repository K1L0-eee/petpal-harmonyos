export class CartItem {
  id: number = 0;
  productId: string = '';
  productName: string = '';
  productPrice: number = 0;
  productImage: string | null = null;
  quantity: number = 1;
  userId: string | null = null;

  constructor() {
  }
}
