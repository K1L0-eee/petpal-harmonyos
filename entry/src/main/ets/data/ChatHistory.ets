import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

interface ChatMessageData {
  id: string;
  content: string;
  isUser: boolean;
  timestamp: number;
}

interface ChatSessionData {
  id: string;
  title: string;
  messages: ChatMessageData[];
  createdAt: number;
  updatedAt: number;
}

export class ChatMessage {
  id: string = '';
  content: string = '';
  isUser: boolean = false;
  timestamp: number = 0;

  constructor() {
    this.id = Date.now().toString();
    this.timestamp = Date.now();
  }
}

export class ChatSession {
  id: string = '';
  title: string = '';
  messages: ChatMessage[] = [];
  createdAt: number = 0;
  updatedAt: number = 0;

  constructor() {
    this.id = Date.now().toString();
    this.createdAt = Date.now();
    this.updatedAt = Date.now();
  }
}

const PREFS_NAME = 'ChatHistoryPrefs';
const KEY_SESSIONS = 'chatSessions';

export class ChatHistoryManager {
  private static instance: ChatHistoryManager | null = null;
  private prefs: preferences.Preferences | null = null;

  static init(context: common.Context): void {
    if (ChatHistoryManager.instance === null) {
      ChatHistoryManager.instance = new ChatHistoryManager();
      ChatHistoryManager.instance.initPrefs(context);
    }
  }

  static getInstance(): ChatHistoryManager {
    if (ChatHistoryManager.instance === null) {
      throw new Error('ChatHistoryManager not initialized');
    }
    return ChatHistoryManager.instance;
  }

  private async initPrefs(context: common.Context): Promise<void> {
    try {
      const prefsResult = await preferences.getPreferences(context, PREFS_NAME);
      this.prefs = prefsResult as preferences.Preferences;
      console.info('ChatHistoryManager: Preferences initialized');
    } catch (error) {
      console.error('ChatHistoryManager: Failed to init preferences');
    }
  }

  async createSession(title: string): Promise<ChatSession> {
    const sessions = await this.getSessions();
    const newSession = new ChatSession();
    newSession.title = title;
    sessions.unshift(newSession);
    await this.saveSessions(sessions);
    return newSession;
  }

  async getSessions(): Promise<ChatSession[]> {
    if (!this.prefs) return [];
    try {
      const data = await this.prefs.get(KEY_SESSIONS, '[]');
      const jsonData = JSON.parse(data as string) as Array<Object>;
      const sessions: ChatSession[] = [];
      for (const obj of jsonData) {
        const session = new ChatSession();
        const sessionObj = obj as Record<string, Object>;
        session.id = sessionObj['id'] as string;
        session.title = sessionObj['title'] as string;
        session.createdAt = sessionObj['createdAt'] as number;
        session.updatedAt = sessionObj['updatedAt'] as number;
        
        const messagesArray = sessionObj['messages'] as Array<Object>;
        for (const msgObj of messagesArray) {
          const msg = new ChatMessage();
          const msgRecord = msgObj as Record<string, Object>;
          msg.id = msgRecord['id'] as string;
          msg.content = msgRecord['content'] as string;
          msg.isUser = msgRecord['isUser'] as boolean;
          msg.timestamp = msgRecord['timestamp'] as number;
          session.messages.push(msg);
        }
        sessions.push(session);
      }
      return sessions;
    } catch (error) {
      console.error('ChatHistoryManager: Failed to get sessions');
      return [];
    }
  }

  async getSession(sessionId: string): Promise<ChatSession | null> {
    const sessions = await this.getSessions();
    return sessions.find(s => s.id === sessionId) || null;
  }

  async updateSession(sessionId: string, messages: ChatMessage[]): Promise<void> {
    const sessions = await this.getSessions();
    const index = sessions.findIndex(s => s.id === sessionId);
    if (index !== -1) {
      sessions[index].messages = messages;
      sessions[index].updatedAt = Date.now();
      if (messages.length > 0 && sessions[index].title === '新对话') {
        sessions[index].title = messages[0].content.substring(0, 20) + (messages[0].content.length > 20 ? '...' : '');
      }
      await this.saveSessions(sessions);
    }
  }

  async deleteSession(sessionId: string): Promise<void> {
    const sessions = await this.getSessions();
    const filteredSessions = sessions.filter(s => s.id !== sessionId);
    await this.saveSessions(filteredSessions);
  }

  private async saveSessions(sessions: ChatSession[]): Promise<void> {
    if (!this.prefs) return;
    try {
      const dataToSave: ChatSessionData[] = [];
      for (const session of sessions) {
        const sessionData: ChatSessionData = {
          id: session.id,
          title: session.title,
          messages: [],
          createdAt: session.createdAt,
          updatedAt: session.updatedAt
        };
        for (const msg of session.messages) {
          const msgData: ChatMessageData = {
            id: msg.id,
            content: msg.content,
            isUser: msg.isUser,
            timestamp: msg.timestamp
          };
          sessionData.messages.push(msgData);
        }
        dataToSave.push(sessionData);
      }
      await this.prefs.put(KEY_SESSIONS, JSON.stringify(dataToSave));
      await this.prefs.flush();
    } catch (error) {
      console.error('ChatHistoryManager: Failed to save sessions');
    }
  }
}
