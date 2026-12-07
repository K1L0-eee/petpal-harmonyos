export class LoginStatus {
  id: number = 0;
  userId: string = '';
  isLoggedIn: boolean = false;
  lastLoginTime: number = Date.now();

  constructor() {
  }
}
