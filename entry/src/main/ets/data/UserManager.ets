import { preferences } from '@kit.ArkData';
import { User, LoginType, UserUpdate } from './User';
import { common } from '@kit.AbilityKit';

const PREFS_NAME = 'PetPalPrefs';
const KEY_USERS = 'users';
const KEY_CURRENT_USER_ID = 'currentUserId';

export class UserManager {
  private static instance: UserManager | null = null;
  private prefs: preferences.Preferences | null = null;

  static init(context: common.Context): void {
    if (UserManager.instance === null) {
      UserManager.instance = new UserManager();
      UserManager.instance.initPrefs(context);
    }
  }

  static getInstance(): UserManager {
    if (UserManager.instance === null) {
      throw new Error('UserManager not initialized');
    }
    return UserManager.instance;
  }

  private async initPrefs(context: common.Context): Promise<void> {
    try {
      const prefsResult = await preferences.getPreferences(context, PREFS_NAME);
      this.prefs = prefsResult as preferences.Preferences;
      console.info('UserManager: Preferences initialized');
    } catch (err) {
      console.error('UserManager: Failed to init preferences');
    }
  }

  private userToData(user: User): Record<string, string | number> {
    const data: Record<string, string | number> = {};
    if (user.id) data.id = user.id;
    if (user.phone) data.phone = user.phone;
    if (user.password) data.password = user.password;
    if (user.name) data.name = user.name;
    if (user.avatar) data.avatar = user.avatar;
    if (user.bio) data.bio = user.bio;
    data.loginType = user.loginType;
    data.createdAt = user.createdAt;
    return data;
  }

  private dataToUser(data: Record<string, string | number>): User {
    const user = new User();
    if (data.id) user.id = data.id as string;
    if (data.phone) user.phone = data.phone as string;
    if (data.password) user.password = data.password as string;
    if (data.name) user.name = data.name as string;
    if (data.avatar) user.avatar = data.avatar as string;
    if (data.bio) user.bio = data.bio as string;
    user.loginType = data.loginType as LoginType;
    user.createdAt = data.createdAt as number;
    return user;
  }

  async getUsers(): Promise<User[]> {
    if (!this.prefs) return [];
    try {
      const usersData = await this.prefs.get(KEY_USERS, '[]');
      if (typeof usersData === 'string') {
        const parsed = JSON.parse(usersData) as Object;
        if (Array.isArray(parsed)) {
          const userArray: User[] = [];
          for (let i = 0; i < parsed.length; i++) {
            const item = parsed[i] as Record<string, string | number>;
            userArray.push(this.dataToUser(item));
          }
          return userArray;
        }
      }
      return [];
    } catch (err) {
      console.error('UserManager: Failed to get users', JSON.stringify(err));
      return [];
    }
  }

  async saveUsers(users: User[]): Promise<void> {
    if (!this.prefs) return;
    try {
      const usersData = users.map(user => this.userToData(user));
      await this.prefs.put(KEY_USERS, JSON.stringify(usersData));
      await this.prefs.flush();
      console.info('UserManager: Users saved');
    } catch (err) {
      console.error('UserManager: Failed to save users', JSON.stringify(err));
    }
  }

  async findUserByPhone(phone: string): Promise<User | null> {
    const users = await this.getUsers();
    for (let i = 0; i < users.length; i++) {
      if (users[i].phone === phone) {
        return users[i];
      }
    }
    return null;
  }

  async findUserById(id: string): Promise<User | null> {
    const users = await this.getUsers();
    for (let i = 0; i < users.length; i++) {
      if (users[i].id === id) {
        return users[i];
      }
    }
    return null;
  }

  async registerUser(phone: string, password: string, name: string = ''): Promise<User> {
    // 检查手机号是否已注册
    const existingUser = await this.findUserByPhone(phone);
    if (existingUser) {
      throw new Error('该手机号已注册');
    }

    const user = new User();
    user.id = 'user_' + Date.now();
    user.phone = phone;
    user.password = password;
    user.name = name || '用户' + phone.slice(-4);
    user.loginType = LoginType.PASSWORD;
    user.createdAt = Date.now();

    // 保存新用户
    const users = await this.getUsers();
    users.push(user);
    await this.saveUsers(users);

    await this.setCurrentUserId(user.id);
    return user;
  }

  async loginUser(phone: string, password: string): Promise<User> {
    // 查找用户
    const user = await this.findUserByPhone(phone);
    if (!user) {
      throw new Error('该手机号未注册');
    }

    // 验证密码
    if (user.password !== password) {
      throw new Error('密码错误');
    }

    await this.setCurrentUserId(user.id);
    return user;
  }

  async resetPassword(phone: string, newPassword: string): Promise<void> {
    // 简单实现
  }

  async updateUser(userId: string, updates: UserUpdate): Promise<User> {
    const users = await this.getUsers();
    const userIndex = users.findIndex(u => u.id === userId);
    if (userIndex === -1) {
      throw new Error('用户不存在');
    }

    const user = users[userIndex];
    if (updates.name) user.name = updates.name;
    if (updates.avatar) user.avatar = updates.avatar;
    if (updates.bio) user.bio = updates.bio;

    users[userIndex] = user;
    await this.saveUsers(users);
    return user;
  }

  async getCurrentUser(): Promise<User | null> {
    const userId = await this.getCurrentUserId();
    if (!userId) return null;
    return await this.findUserById(userId);
  }

  async getCurrentUserId(): Promise<string | null> {
    if (!this.prefs) return null;
    try {
      const value = await this.prefs.get(KEY_CURRENT_USER_ID, null);
      if (typeof value === 'string') {
        return value;
      }
      return null;
    } catch (err) {
      console.error('UserManager: Failed to get current user ID');
      return null;
    }
  }

  async setCurrentUserId(userId: string | null): Promise<void> {
    if (!this.prefs) return;
    try {
      if (userId) {
        await this.prefs.put(KEY_CURRENT_USER_ID, userId);
      } else {
        await this.prefs.delete(KEY_CURRENT_USER_ID);
      }
      await this.prefs.flush();
    } catch (err) {
      console.error('UserManager: Failed to set current user ID');
    }
  }

  async logout(): Promise<void> {
    await this.setCurrentUserId(null);
  }
}
