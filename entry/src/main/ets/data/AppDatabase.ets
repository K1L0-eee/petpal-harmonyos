const DB_NAME = 'PetPal.db';
const DB_VERSION = 1;

export class AppDatabase {
  private static instance: AppDatabase | null = null;
  private rdbStore: object | null = null;

  static async init(context: object): Promise<void> {
    if (AppDatabase.instance === null) {
      AppDatabase.instance = new AppDatabase();
      await AppDatabase.instance.initStore(context);
    }
  }

  static getInstance(): AppDatabase {
    if (AppDatabase.instance === null) {
      throw new Error('Database not initialized');
    }
    return AppDatabase.instance;
  }

  private async initStore(context: object): Promise<void> {
    try {
      // 简化版，不实际初始化RDB，避免依赖问题
      console.info('Database initialized (simplified)');
    } catch (err) {
      console.error('Failed to init database:', JSON.stringify(err));
    }
  }

  private async createTables(): Promise<void> {
    // 简化版，不实际创建表
  }

  getStore(): object {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }
    return this.rdbStore;
  }
}
