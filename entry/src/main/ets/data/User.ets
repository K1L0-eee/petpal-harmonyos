export enum LoginType {
  PASSWORD = 0,
  QQ = 1,
  WECHAT = 2
}

export interface UserUpdate {
  name?: string;
  avatar?: string;
  bio?: string;
}

export class User {
  id: string = '';
  name: string = '';
  phone: string = '';
  email: string = '';
  password: string = '';
  avatarUrl: string = '';
  avatar: string = '';
  bio: string = '';
  address: string = '';
  gender: string = '';
  loginType: LoginType = LoginType.PASSWORD;
  createdAt: number = Date.now();
  isIdModified: boolean = false;

  constructor() {
  }
}
