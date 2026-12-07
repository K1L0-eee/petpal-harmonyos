import { router } from '@kit.ArkUI';

interface PageUrlConfig {
  SPLASH: string;
  HOME: string;
  MAIN: string;
  LOGIN: string;
  REGISTER: string;
  FORGOT_PASSWORD: string;
  PROFILE: string;
  SETTINGS: string;
  EDIT_PROFILE: string;
  CHANGE_PASSWORD: string;
  BIND_PHONE: string;
  MY_PETS: string;
  ADD_PET: string;
  PET_DETAIL: string;
  HEALTH_RECORDS: string;
  ADD_HEALTH_RECORD: string;
  PET_ALBUM: string;
  AI_CHAT: string;
  SHOP: string;
  PRODUCT_DETAIL: string;
  CART: string;
  ORDERS: string;
  FAVORITES: string;
  PET_PLAYGROUND: string;
  PET_3D: string;
  PET_RUN_GAME: string;
  WORLD: string;
  MAP_SERVICES: string;
  NOTIFICATIONS: string;
  HELP_CENTER: string;
  ABOUT_US: string;
  MY_ORDERS: string;
}

export const PageUrls: PageUrlConfig = {
  SPLASH: 'pages/Index',
  HOME: 'pages/Home',
  MAIN: 'pages/Main',
  LOGIN: 'pages/Login',
  REGISTER: 'pages/Register',
  FORGOT_PASSWORD: 'pages/ForgotPassword',
  PROFILE: 'pages/Profile',
  SETTINGS: 'pages/Settings',
  EDIT_PROFILE: 'pages/EditProfile',
  CHANGE_PASSWORD: 'pages/ChangePassword',
  BIND_PHONE: 'pages/BindPhone',
  MY_PETS: 'pages/MyPets',
  ADD_PET: 'pages/AddPet',
  PET_DETAIL: 'pages/PetDetail',
  HEALTH_RECORDS: 'pages/HealthRecords',
  ADD_HEALTH_RECORD: 'pages/AddHealthRecord',
  PET_ALBUM: 'pages/PetAlbum',
  AI_CHAT: 'pages/AIChat',
  SHOP: 'pages/Shop',
  PRODUCT_DETAIL: 'pages/ProductDetail',
  CART: 'pages/Cart',
  ORDERS: 'pages/Orders',
  FAVORITES: 'pages/Favorites',
  PET_PLAYGROUND: 'pages/PetPlayground',
  PET_3D: 'pages/Pet3D',
  PET_RUN_GAME: 'pages/PetRunGame',
  WORLD: 'pages/World',
  MAP_SERVICES: 'pages/MapServices',
  NOTIFICATIONS: 'pages/Notifications',
  HELP_CENTER: 'pages/HelpCenter',
  ABOUT_US: 'pages/About',
  MY_ORDERS: 'pages/MyOrders'
};

export interface PetEditParams {
  petId?: string;
}

export class RouterManager {
  static push(url: string, params?: PetEditParams): void {
    try {
      router.pushUrl({
        url: url,
        params: params
      });
    } catch (err) {
      console.error('Failed to push ' + url + '. Error: ' + JSON.stringify(err));
    }
  }

  static replace(url: string, params?: PetEditParams): void {
    try {
      router.replaceUrl({
        url: url,
        params: params
      });
    } catch (err) {
      console.error('Failed to replace ' + url + '. Error: ' + JSON.stringify(err));
    }
  }

  static back(): void {
    try {
      router.back();
    } catch (err) {
      console.error('Failed to back. Error: ' + JSON.stringify(err));
    }
  }

  static getParams(): PetEditParams | undefined {
    try {
      return router.getParams() as PetEditParams;
    } catch (err) {
      console.error('Failed to get params. Error: ' + JSON.stringify(err));
      return undefined;
    }
  }
}
