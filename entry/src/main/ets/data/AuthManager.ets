import { preferences } from '@kit.ArkData';
import { UserManager } from './UserManager';
import { PetManager } from './PetManager';
import { ChatHistoryManager } from './ChatHistory';
import { User, UserUpdate } from './User';
import { common } from '@kit.AbilityKit';

const PREFS_NAME = 'PetPalPrefs';
const KEY_DARK_MODE = 'darkMode';

export class AuthManager {
  private static instance: AuthManager | null = null;
  private prefs: preferences.Preferences | null = null;

  static init(context: common.Context): void {
    if (AuthManager.instance === null) {
      AuthManager.instance = new AuthManager();
      AuthManager.instance.initPrefs(context);
      UserManager.init(context);
      PetManager.init(context);
      ChatHistoryManager.init(context);
    }
  }

  static getInstance(): AuthManager {
    if (AuthManager.instance === null) {
      throw new Error('AuthManager not initialized');
    }
    return AuthManager.instance;
  }

  private async initPrefs(context: common.Context): Promise<void> {
    try {
      const prefsResult = await preferences.getPreferences(context, PREFS_NAME);
      this.prefs = prefsResult as preferences.Preferences;
      console.info('AuthManager: Preferences initialized');
    } catch (err) {
      console.error('AuthManager: Failed to init preferences:', JSON.stringify(err));
    }
  }

  async isDarkMode(): Promise<boolean> {
    if (!this.prefs) return false;
    try {
      return await this.prefs.get(KEY_DARK_MODE, false) as boolean;
    } catch (err) {
      console.error('AuthManager: Failed to get dark mode:', JSON.stringify(err));
      return false;
    }
  }

  async setDarkMode(isDark: boolean): Promise<void> {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_DARK_MODE, isDark);
      await this.prefs.flush();
    } catch (err) {
      console.error('AuthManager: Failed to set dark mode:', JSON.stringify(err));
    }
  }

  async getCurrentUserId(): Promise<string | null> {
    const userManager = UserManager.getInstance();
    return await userManager.getCurrentUserId();
  }

  async setCurrentUserId(userId: string | null): Promise<void> {
    const userManager = UserManager.getInstance();
    await userManager.setCurrentUserId(userId);
  }

  async getCurrentUser(): Promise<User | null> {
    const userManager = UserManager.getInstance();
    return await userManager.getCurrentUser();
  }

  async login(phone: string, password: string): Promise<User> {
    const userManager = UserManager.getInstance();
    return await userManager.loginUser(phone, password);
  }

  async register(phone: string, password: string, name: string = ''): Promise<User> {
    const userManager = UserManager.getInstance();
    return await userManager.registerUser(phone, password, name);
  }

  async resetPassword(phone: string, newPassword: string): Promise<void> {
    const userManager = UserManager.getInstance();
    await userManager.resetPassword(phone, newPassword);
  }

  async updateUser(updates: UserUpdate): Promise<User> {
    const userManager = UserManager.getInstance();
    const userId = await this.getCurrentUserId();
    if (!userId) {
      throw new Error('用户未登录');
    }
    return await userManager.updateUser(userId, updates);
  }

  async logout(): Promise<void> {
    const userManager = UserManager.getInstance();
    await userManager.logout();
  }

  async findUserByPhone(phone: string): Promise<User | null> {
    const userManager = UserManager.getInstance();
    return await userManager.findUserByPhone(phone);
  }
}
