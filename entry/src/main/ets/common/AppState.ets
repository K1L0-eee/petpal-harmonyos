import { AuthManager } from '../data/AuthManager';
import { User } from '../data/User';

export class AppState {
  static isLoggedIn: boolean = false;
  static currentUserId: string | null = null;
  static currentUser: User | null = null;
  static isDarkMode: boolean = false;

  static async init(): Promise<void> {
    const authManager = AuthManager.getInstance();
    AppState.currentUserId = await authManager.getCurrentUserId();
    AppState.isLoggedIn = AppState.currentUserId !== null;
    AppState.isDarkMode = await authManager.isDarkMode();
    if (AppState.isLoggedIn) {
      AppState.currentUser = await authManager.getCurrentUser();
    }
  }

  static async refreshUser(): Promise<void> {
    const authManager = AuthManager.getInstance();
    if (AppState.currentUserId) {
      AppState.currentUser = await authManager.getCurrentUser();
    }
  }

  static async logout(): Promise<void> {
    const authManager = AuthManager.getInstance();
    await authManager.logout();
    AppState.isLoggedIn = false;
    AppState.currentUserId = null;
    AppState.currentUser = null;
  }
}
