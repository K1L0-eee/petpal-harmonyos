export enum ServiceType {
  HOSPITAL = 0,
  GROOMING = 1,
  BOARDING = 2,
  SHOP = 3,
  TRAINING = 4
}

export class PetService {
  id: string = '';
  name: string = '';
  type: ServiceType = ServiceType.HOSPITAL;
  address: string = '';
  distance: number = 0;
  rating: number = 0;
  reviewCount: number = 0;
  priceRange: string = '';
  imageUrl: string = '';
  phone: string = '';
  openingHours: string = '';
  services: string[] = [];
  latitude: number = 0;
  longitude: number = 0;

  constructor() {
  }
}
