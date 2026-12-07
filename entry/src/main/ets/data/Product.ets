export enum ProductCategory {
  FOOD = 0,
  TREATS = 1,
  TOYS = 2,
  SUPPLIES = 3,
  MEDICINE = 4,
  HEALTH = 5,
  GROOMING = 6
}

export class Product {
  id: string = '';
  name: string = '';
  description: string = '';
  price: number = 0;
  originalPrice: number = 0;
  category: ProductCategory = ProductCategory.FOOD;
  images: string[] = [];
  rating: number = 0;
  reviewCount: number = 0;
  stock: number = 0;
  tags: string[] = [];
  isOnSale: boolean = false;

  constructor() {
  }
}
