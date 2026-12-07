import { AppColors } from '../ui/theme/Color';
import { MockDataRepository } from '../data/MockDataRepository';
import { Product } from '../data/Product';
import { PetService } from '../data/PetService';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager, PageUrls } from '../common/Router';
import { PetManager } from '../data/PetManager';
import { ChatHistoryManager, ChatSession, ChatMessage } from '../data/ChatHistory';
import { DeepSeekClient, DeepSeekMessage } from '../data/DeepSeekClient';
import { AuthManager } from '../data/AuthManager';

@Entry
@Component
struct Main {
  @State currentIndex: number = 0;
  @State showProfile: boolean = true;

  build() {
    Tabs({ barPosition: BarPosition.End }) {
      TabContent() {
        HomeContent()
      }
      .tabBar(this.TabBuilder('首页', '🏠', 0))

      TabContent() {
        AIChatContent()
      }
      .tabBar(this.TabBuilder('AI', '💬', 1))

      TabContent() {
        ExploreContent()
      }
      .tabBar(this.TabBuilder('探索', '🐾', 2))

      TabContent() {
        ShopContent()
      }
      .tabBar(this.TabBuilder('商城', '🛒', 3))

      TabContent() {
        if (this.showProfile) {
          ProfileContent()
        }
      }
      .tabBar(this.TabBuilder('我的', '👤', 4))
    }
    .barHeight(64)
    .onChange((index: number) => {
      this.currentIndex = index;
      if (index === 4) {
        // 切换到"我的"标签时，先隐藏再显示，强制重建组件
        this.showProfile = false;
        setTimeout(() => {
          this.showProfile = true;
        }, 0);
      }
    })
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
  }

  @Builder
  TabBuilder(title: string, icon: string, index: number) {
    Column() {
      Text(icon)
        .fontSize(22)
        .fontColor(this.currentIndex === index ? AppColors.PRIMARY_COLOR : AppColors.TEXT_TERTIARY)
      Text(title)
        .fontSize(11)
        .fontColor(this.currentIndex === index ? AppColors.PRIMARY_COLOR : AppColors.TEXT_TERTIARY)
        .margin({ top: 4 })
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}

@Component
struct HomeContent {
  @State products: Product[] = [];
  @State services: PetService[] = [];
  @State greeting: string = '';
  @State userName: string = '';
  private authManager: AuthManager = AuthManager.getInstance();

  async aboutToAppear() {
    this.products = MockDataRepository.getProducts();
    this.services = MockDataRepository.getNearbyServices();
    this.greeting = this.getGreeting();
    await this.loadUser();
  }

  async loadUser() {
    try {
      const currentUser = await this.authManager.getCurrentUser();
      if (currentUser) {
        this.userName = currentUser.name || '铲屎官';
      }
    } catch (err) {
      console.error('HomeContent: Failed to load user', JSON.stringify(err));
    }
  }

  getGreeting(): string {
    const hour = new Date().getHours();
    if (hour < 12) return '早上好';
    if (hour < 18) return '下午好';
    return '晚上好';
  }

  build() {
    Scroll() {
      Column() {
        this.Header()
        this.FeatureSection()
        this.ProductSection()
        this.ServiceSection()
      }
      .width('100%')
      .padding({ bottom: 100 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
    .scrollBar(BarState.Off)
  }

  @Builder
  Header() {
    Column() {
      Row() {
        Column() {
          Text(this.greeting)
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
          Text((this.userName || '铲屎官') + ' 👋')
            .fontSize(22)
            .fontColor(AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)

        Blank()

        Row({ space: 12 }) {
          Column() {
            Text('🔔')
              .fontSize(20)
          }
          .width(44)
          .height(44)
          .borderRadius(12)
          .backgroundColor(AppColors.CARD_BG)
          .justifyContent(FlexAlign.Center)
          .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 4 })
          .onClick(() => {
            ToastUtil.show('暂无通知');
          })
        }
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 20 })

      Row() {
        Text('🔍 搜索宠物相关')
          .fontSize(14)
          .fontColor(AppColors.TEXT_TERTIARY)
        Blank()
      }
      .width('100%')
      .height(48)
      .padding({ left: 16, right: 16 })
      .margin({ left: 20, right: 20 })
      .borderRadius(14)
      .backgroundColor(AppColors.CARD_BG)
      .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 2 })
      .onClick(() => {
        ToastUtil.show('搜索功能');
      })
    }
    .width('100%')
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  FeatureSection() {
    Column() {
      Row() {
        Text('快捷功能')
          .fontSize(16)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 24, bottom: 16 })

      Grid() {
        GridItem() {
          FeatureItem({ icon: '🐕', label: '我的宠物', onTap: () => RouterManager.push(PageUrls.MY_PETS) })
        }
        GridItem() {
          FeatureItem({ icon: '💬', label: 'AI咨询', onTap: () => {} })
        }
        GridItem() {
          FeatureItem({ icon: '📋', label: '健康记录', onTap: () => RouterManager.push(PageUrls.HEALTH_RECORDS) })
        }
        GridItem() {
          FeatureItem({ icon: '🛒', label: '宠物商城', onTap: () => {} })
        }
        GridItem() {
          FeatureItem({ icon: '🏥', label: '附近医院', onTap: () => {} })
        }
        GridItem() {
          FeatureItem({ icon: '📷', label: '宠物日记', onTap: () => {} })
        }
        GridItem() {
          FeatureItem({ icon: '🎉', label: '活动', onTap: () => {} })
        }
        GridItem() {
          FeatureItem({ icon: '⚙️', label: '更多', onTap: () => {} })
        }
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .columnsGap(8)
      .rowsGap(20)
      .width('100%')
      .padding({ left: 20, right: 20 })
    }
    .width('100%')
  }

  @Builder
  ProductSection() {
    Column() {
      Row() {
        Text('热门推荐')
          .fontSize(16)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('查看全部')
          .fontSize(13)
          .fontColor(AppColors.PRIMARY_COLOR)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 28, bottom: 16 })

      Scroll() {
        Row({ space: 12 }) {
          ForEach(this.products, (product: Product) => {
            ProductCard({ product: product })
          })
        }
        .padding({ left: 20, right: 20 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
  }

  @Builder
  ServiceSection() {
    Column() {
      Row() {
        Text('附近服务')
          .fontSize(16)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
        Text('查看全部')
          .fontSize(13)
          .fontColor(AppColors.PRIMARY_COLOR)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 28, bottom: 16 })

      Column({ space: 12 }) {
        ForEach(this.services, (service: PetService) => {
          ServiceCard({ service: service })
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
    }
    .width('100%')
    .padding({ bottom: 20 })
  }
}

@Component
struct FeatureItem {
  @Prop icon: string = '';
  @Prop label: string = '';
  onTap?: () => void;

  build() {
    Column() {
      Column() {
        Text(this.icon)
          .fontSize(24)
      }
      .width(52)
      .height(52)
      .borderRadius(16)
      .backgroundColor(AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Text(this.label)
        .fontSize(12)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ top: 8 })
    }
    .onClick(() => {
      this.onTap?.();
    })
  }
}

@Component
struct ProductCard {
  @Prop product: Product = new Product();

  build() {
    Column() {
      Column() {
        Text('🐾')
          .fontSize(36)
      }
      .width('100%')
      .height(120)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .backgroundColor(this.product.isOnSale ? '#FEF3C7' : '#ECFDF5')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.product.name)
          .fontSize(13)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text('¥' + this.product.price.toFixed(1))
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.PRIMARY_COLOR)

          if (this.product.isOnSale) {
            Text('¥' + this.product.originalPrice.toFixed(1))
              .fontSize(11)
              .fontColor(AppColors.TEXT_TERTIARY)
              .decoration({ type: TextDecorationType.LineThrough })
              .margin({ left: 4 })
          }
        }
        .width('100%')
        .margin({ top: 6 })
      }
      .width('100%')
      .padding(12)
    }
    .width(150)
    .borderRadius(16)
    .backgroundColor(AppColors.CARD_BG)
    .shadow({ radius: 12, color: AppColors.SHADOW, offsetY: 4 })
    .onClick(() => {
      ToastUtil.show('查看 ' + this.product.name);
    })
  }
}

@Component
struct ServiceCard {
  @Prop service: PetService = new PetService();

  build() {
    Row() {
      Column() {
        Text('🏥')
          .fontSize(32)
      }
      .width(72)
      .height(72)
      .borderRadius(16)
      .backgroundColor('#D1FAE5')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.service.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppColors.TEXT_PRIMARY)

        Row() {
          Text(this.service.priceRange)
            .fontSize(12)
            .fontColor(AppColors.PRIMARY_COLOR)
            .backgroundColor('#ECFDF5')
            .borderRadius(6)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })

          Text('⭐ ' + this.service.rating.toFixed(1))
            .fontSize(12)
            .fontColor(AppColors.TEXT_SECONDARY)
            .margin({ left: 8 })
        }
        .margin({ top: 6 })

        Text(this.service.address)
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
          .width('100%')
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 14 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(16)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      ToastUtil.show('查看 ' + this.service.name);
    })
  }
}

@Component
struct AIChatContent {
  @State messages: ChatMessage[] = [];
  @State inputText: string = '';
  @State isTyping: boolean = false;
  @State showHistory: boolean = false;
  @State sessions: ChatSession[] = [];
  @State currentSessionId: string = '';
  @State streamingMessageId: string = '';
  @State streamingContent: string = '';
  private chatHistoryManager: ChatHistoryManager = ChatHistoryManager.getInstance();
  private deepSeekClient: DeepSeekClient = DeepSeekClient.getInstance();
  private isStreaming: boolean = false;

  async aboutToAppear() {
    await this.loadSessions();
    if (this.sessions.length === 0) {
      await this.createNewSession();
    } else {
      await this.loadSession(this.sessions[0].id);
    }
  }

  async loadSessions() {
    this.sessions = await this.chatHistoryManager.getSessions();
  }

  async createNewSession() {
    const session = await this.chatHistoryManager.createSession('新对话');
    this.currentSessionId = session.id;
    this.messages = [];
    const welcome = new ChatMessage();
    welcome.content = '你好！我是宠小伴的AI宠物医生 😊 有什么可以帮你的吗？';
    welcome.isUser = false;
    this.messages.push(welcome);
    await this.loadSessions();
  }

  async loadSession(sessionId: string) {
    const session = await this.chatHistoryManager.getSession(sessionId);
    if (session) {
      this.currentSessionId = sessionId;
      this.messages = session.messages.map(m => {
        const msg = new ChatMessage();
        msg.id = m.id;
        msg.content = m.content;
        msg.isUser = m.isUser;
        msg.timestamp = m.timestamp;
        return msg;
      });
      if (this.messages.length === 0) {
        const welcome = new ChatMessage();
        welcome.content = '你好！我是宠小伴的AI宠物医生 😊 有什么可以帮你的吗？';
        welcome.isUser = false;
        this.messages.push(welcome);
      }
    }
    this.showHistory = false;
  }

  async deleteSession(sessionId: string) {
    await this.chatHistoryManager.deleteSession(sessionId);
    await this.loadSessions();
    if (sessionId === this.currentSessionId) {
      if (this.sessions.length > 0) {
        await this.loadSession(this.sessions[0].id);
      } else {
        await this.createNewSession();
      }
    }
  }

  build() {
    Column() {
      Row() {
        Button() {
          Text('📋')
            .fontSize(20)
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showHistory = true;
        })

        Text('AI 宠物医生')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button() {
          Text('+')
            .fontSize(24)
            .fontColor(AppColors.PRIMARY_COLOR)
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.createNewSession();
        })
      }
      .width('100%')
      .height(56)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppColors.CARD_BG)

      if (this.showHistory) {
        this.HistoryPanel()
      } else {
        this.ChatPanel()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  HistoryPanel() {
    Column() {
      Row() {
        Button() {
          Text('‹')
            .fontSize(28)
            .fontColor(AppColors.TEXT_PRIMARY)
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showHistory = false;
        })

        Text('历史对话')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Blank()
          .width(48)
      }
      .width('100%')
      .height(56)
      .padding({ left: 12, right: 12 })
      .backgroundColor(AppColors.CARD_BG)

      Scroll() {
        Column() {
          if (this.sessions.length === 0) {
            Column() {
              Text('暂无历史对话')
                .fontSize(16)
                .fontColor(AppColors.TEXT_TERTIARY)
                .margin({ top: 40 })
            }
            .width('100%')
          } else {
            ForEach(this.sessions, (session: ChatSession) => {
              this.SessionItem(session)
            })
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 16, bottom: 100 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .backgroundColor(AppColors.BG_PRIMARY)
    }
    .width('100%')
    .layoutWeight(1)
  }

  @Builder
  SessionItem(session: ChatSession) {
    Row() {
      Column() {
        Text(session.title || '新对话')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(new Date(session.updatedAt).toLocaleDateString())
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button() {
        Text('删除')
          .fontSize(13)
          .fontColor('#F56C6C')
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        this.deleteSession(session.id);
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(16)
    .margin({ bottom: 12 })
    .onClick(() => {
      this.loadSession(session.id);
    })
  }

  @Builder
  ChatPanel() {
    Column() {
      Scroll() {
        Column() {
          ForEach(this.messages, (message: ChatMessage, index: number) => {
            this.MessageItem(message, index)
          })

          if (this.isStreaming && this.streamingContent) {
            this.StreamingMessageItem()
          } else if (this.isTyping && !this.isStreaming) {
            this.TypingIndicator()
          }
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ top: 16 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      Row() {
        ForEach(MockDataRepository.getQuickReplies().slice(0, 3), (reply: string) => {
          Text(reply)
            .fontSize(13)
            .fontColor(AppColors.PRIMARY_COLOR)
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .backgroundColor('#ECFDF5')
            .borderRadius(20)
            .margin({ right: 8 })
            .onClick(() => {
              this.sendMessage(reply);
            })
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 12 })

      Row() {
        TextInput({ text: this.inputText, placeholder: '输入你的问题...' })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.inputText = value;
          })
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(24)
          .height(48)
          .padding({ left: 18, right: 18 })
          .enabled(!this.isTyping && !this.isStreaming)

        Button() {
          Text('发送')
            .fontSize(14)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
        }
        .height(48)
        .width(80)
        .backgroundColor(AppColors.PRIMARY_COLOR)
        .borderRadius(24)
        .enabled(!this.isTyping && !this.isStreaming && this.inputText.trim().length > 0)
        .opacity((!this.isTyping && !this.isStreaming && this.inputText.trim().length > 0) ? 1 : 0.5)
        .onClick(() => {
          this.sendMessage(this.inputText);
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 12, bottom: 24 })
      .backgroundColor(AppColors.CARD_BG)
    }
    .width('100%')
    .layoutWeight(1)
  }



  @Builder
  MessageItem(message: ChatMessage, index: number) {
    if (message.isUser) {
      Row() {
        Blank()
        Column() {
          Text(message.content)
            .fontSize(14)
            .fontColor(Color.White)
            .lineHeight(22)
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor(AppColors.PRIMARY_COLOR)
        .borderRadius({ topLeft: 18, topRight: 18, bottomLeft: 18 })
        .margin({ right: 10 })
        .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 2 })

        Column() {
          Text('😊')
            .fontSize(16)
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor('#FEF3C7')
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 16 })
      .justifyContent(FlexAlign.End)
    } else {
      Row() {
        Column() {
          Column() {
            Text('🤖')
              .fontSize(16)
          }
          .width(36)
          .height(36)
          .borderRadius(18)
          .backgroundColor(AppColors.PRIMARY_LIGHT)
          .justifyContent(FlexAlign.Center)

          Column() {
            Text(message.content)
              .fontSize(14)
              .fontColor(AppColors.TEXT_PRIMARY)
              .lineHeight(22)
          }
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius({ topLeft: 18, topRight: 18, bottomRight: 18 })
          .margin({ left: 10 })
          .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 16 })
      .justifyContent(FlexAlign.Start)
    }
  }

  @Builder
  TypingIndicator() {
    Row() {
      Column() {
        Column() {
          Text('🤖')
            .fontSize(16)
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor(AppColors.PRIMARY_LIGHT)
        .justifyContent(FlexAlign.Center)

        Column() {
          Row() {
            Circle().width(6).height(6).fill(AppColors.TEXT_TERTIARY)
            Circle().width(6).height(6).fill(AppColors.TEXT_TERTIARY).margin({ left: 4 })
            Circle().width(6).height(6).fill(AppColors.TEXT_TERTIARY).margin({ left: 4 })
          }
        }
        .padding({ left: 14, right: 14, top: 10, bottom: 10 })
        .backgroundColor(AppColors.CARD_BG)
        .borderRadius({ topLeft: 16, topRight: 16, bottomRight: 16 })
        .margin({ left: 10 })
        .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 2 })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 20, right: 20, bottom: 16 })
    .justifyContent(FlexAlign.Start)
  }

  @Builder
  StreamingMessageItem() {
    Row() {
      Column() {
        Column() {
          Text('🤖')
            .fontSize(16)
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .backgroundColor(AppColors.PRIMARY_LIGHT)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(this.streamingContent)
            .fontSize(14)
            .fontColor(AppColors.TEXT_PRIMARY)
            .lineHeight(22)
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor(AppColors.CARD_BG)
        .borderRadius({ topLeft: 18, topRight: 18, bottomRight: 18 })
        .margin({ left: 10 })
        .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      Blank()
    }
    .width('100%')
    .padding({ left: 20, right: 20, bottom: 16 })
    .justifyContent(FlexAlign.Start)
  }

  async sendMessage(text: string) {
    if (text.length === 0) {
      ToastUtil.show('请输入内容');
      return;
    }

    const userMessage = new ChatMessage();
    userMessage.content = text;
    userMessage.isUser = true;
    this.messages.push(userMessage);
    this.inputText = '';
    this.isTyping = true;
    this.isStreaming = true;
    this.streamingContent = '';
    this.streamingMessageId = Date.now().toString();

    const chatHistoryMessages: DeepSeekMessage[] = [];
    for (let i = 0; i < this.messages.length; i++) {
      const m = this.messages[i];
      const msg = new DeepSeekMessage();
      msg.role = m.isUser ? 'user' : 'assistant';
      msg.content = m.content;
      chatHistoryMessages.push(msg);
    }

    await this.deepSeekClient.chatStream(
      chatHistoryMessages,
      (chunk: string) => {
        this.streamingContent += chunk;
      },
      async (fullText: string) => {
        this.isTyping = false;
        this.isStreaming = false;
        if (fullText) {
          const aiMessage = new ChatMessage();
          aiMessage.id = this.streamingMessageId;
          aiMessage.content = fullText;
          aiMessage.isUser = false;
          this.messages.push(aiMessage);
          this.streamingContent = '';

          const sessionMessages: ChatMessage[] = [];
          for (let i = 0; i < this.messages.length; i++) {
            const m = this.messages[i];
            const msg = new ChatMessage();
            msg.id = m.id || Math.random().toString(36).substr(2, 9);
            msg.content = m.content;
            msg.isUser = m.isUser;
            msg.timestamp = m.timestamp || Date.now();
            sessionMessages.push(msg);
          }
          await this.chatHistoryManager.updateSession(this.currentSessionId, sessionMessages);
          await this.loadSessions();
        }
      },
      (error: Error) => {
        console.error('AI error:', error);
        ToastUtil.show('AI 响应出错了，请重试');
        this.isTyping = false;
        this.isStreaming = false;
        this.streamingContent = '';
      }
    );
  }
}

@Component
struct ExploreContent {
  @State activeTab: number = 0;
  tabs: string[] = ['精选', '日记', '知识', '社区'];

  build() {
    Column() {
      Row() {
        Text('探索')
          .fontSize(24)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 12 })

      Row() {
        ForEach(this.tabs, (tab: string, index: number) => {
          Column() {
            Text(tab)
              .fontSize(14)
              .fontColor(this.activeTab === index ? AppColors.PRIMARY_COLOR : AppColors.TEXT_SECONDARY)
              .fontWeight(this.activeTab === index ? FontWeight.Medium : FontWeight.Normal)
            if (this.activeTab === index) {
              Column()
                .width(24)
                .height(3)
                .backgroundColor(AppColors.PRIMARY_COLOR)
                .borderRadius(2)
                .margin({ top: 6 })
            }
          }
          .layoutWeight(1)
          .height(44)
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.activeTab = index;
          })
        })
      }
      .width('100%')
      .backgroundColor(AppColors.CARD_BG)

      Scroll() {
        Column({ space: 16 }) {
          ForEach([1, 2, 3, 4, 5], (item: number) => {
            ExploreCard({ index: item })
          })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 20, bottom: 100 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
  }
}

@Component
struct ExploreCard {
  @Prop index: number = 0;

  build() {
    Column() {
      Row() {
        Column() {
          Text(['🐕', '🐱', '🐰', '🦜', '🐹'][this.index % 5])
            .fontSize(20)
        }
        .width(40)
        .height(40)
        .borderRadius(12)
        .backgroundColor(AppColors.PRIMARY_LIGHT)
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(['宠物达人小王', '猫咪铲屎官', '兔子爱好者', '鹦鹉饲养员', '仓鼠日常'][this.index % 5])
            .fontSize(14)
            .fontColor(AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
          Text('2小时前')
            .fontSize(12)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ top: 2 })
        }
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })
        .layoutWeight(1)

        Text('➕ 关注')
          .fontSize(12)
          .fontColor(AppColors.PRIMARY_COLOR)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('#ECFDF5')
          .borderRadius(14)
      }
      .width('100%')

      Text(['分享我家金毛的日常', '猫咪睡姿大赏', '如何养好一只兔子', '鹦鹉学说话训练', '仓鼠的小窝布置'][this.index % 5])
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .width('100%')
        .margin({ top: 12 })

      Row() {
        Column() {
          Text('📷')
            .fontSize(28)
        }
        .layoutWeight(1)
        .height(120)
        .borderRadius(12)
        .backgroundColor('#F1F5F9')
        .justifyContent(FlexAlign.Center)

        Column() {
          Text('📷')
            .fontSize(28)
        }
        .layoutWeight(1)
        .height(120)
        .borderRadius(12)
        .backgroundColor('#F1F5F9')
        .justifyContent(FlexAlign.Center)
        .margin({ left: 10 })
      }
      .width('100%')
      .margin({ top: 12 })

      Row() {
        Text('❤️ ' + [128, 256, 89, 167, 78][this.index % 5])
          .fontSize(13)
          .fontColor(AppColors.TEXT_TERTIARY)
        Text('💬 ' + [34, 56, 21, 45, 18][this.index % 5])
          .fontSize(13)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 20 })
        Blank()
      }
      .width('100%')
      .margin({ top: 12 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      ToastUtil.show('查看详情');
    })
  }
}

@Component
struct ShopContent {
  @State products: Product[] = [];
  @State activeCategory: number = 0;
  categories: string[] = ['全部', '食品', '用品', '玩具', '医疗'];

  aboutToAppear() {
    this.products = MockDataRepository.getProducts();
  }

  build() {
    Column() {
      Row() {
        Text('商城')
          .fontSize(24)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Blank()
        Row() {
          Text('🛒')
            .fontSize(20)
        }
        .width(44)
        .height(44)
        .borderRadius(12)
        .backgroundColor(AppColors.CARD_BG)
        .justifyContent(FlexAlign.Center)
        .shadow({ radius: 8, color: AppColors.SHADOW, offsetY: 4 })
        .onClick(() => {
          RouterManager.push(PageUrls.CART);
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 16, bottom: 12 })

      Scroll() {
        Row({ space: 10 }) {
          ForEach(this.categories, (category: string, index: number) => {
            Text(category)
              .fontSize(13)
              .fontColor(this.activeCategory === index ? Color.White : AppColors.TEXT_PRIMARY)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.activeCategory === index ? AppColors.PRIMARY_COLOR : AppColors.BG_SECONDARY)
              .borderRadius(20)
              .onClick(() => {
                this.activeCategory = index;
              })
          })
        }
        .padding({ left: 20, right: 20 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .padding({ bottom: 16 })

      Scroll() {
        Grid() {
          ForEach(this.products, (product: Product) => {
            GridItem() {
              ShopProductCard({ product: product })
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 100 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
  }
}

@Component
struct ShopProductCard {
  @Prop product: Product = new Product();

  build() {
    Column() {
      Column() {
        Text('🐾')
          .fontSize(40)
        Row() {
          Text('❤')
            .fontSize(16)
            .fontColor(AppColors.TEXT_TERTIARY)
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .padding({ right: 8, top: 8 })
      }
      .width('100%')
      .height(130)
      .borderRadius({ topLeft: 16, topRight: 16 })
      .backgroundColor(this.product.isOnSale ? '#FEF3C7' : '#ECFDF5')
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(this.product.name)
          .fontSize(13)
          .fontColor(AppColors.TEXT_PRIMARY)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text('¥' + this.product.price.toFixed(1))
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.PRIMARY_COLOR)
          Blank()
          Button() {
            Text('+')
              .fontSize(18)
              .fontColor(Color.White)
          }
          .width(28)
          .height(28)
          .borderRadius(14)
          .backgroundColor(AppColors.PRIMARY_COLOR)
          .onClick(() => {
            ToastUtil.show('已添加到购物车');
          })
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .width('100%')
      .padding(12)
    }
    .width('100%')
    .borderRadius(16)
    .backgroundColor(AppColors.CARD_BG)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      ToastUtil.show('查看商品详情');
    })
  }
}

@Component
struct ProfileContent {
  @State showAddPetDialog: boolean = false;
  @State petCount: number = 0;
  @State userName: string = '';
  private petManager: PetManager = PetManager.getInstance();
  private authManager: AuthManager = AuthManager.getInstance();

  async aboutToAppear() {
    await this.loadPetCount();
    await this.loadUser();
  }

  async loadPetCount() {
    try {
      const pets = await this.petManager.getPets();
      this.petCount = pets.length;
    } catch (error) {
      console.error('Failed to load pet count:', JSON.stringify(error));
      this.petCount = 0;
    }
  }

  async loadUser() {
    try {
      const currentUser = await this.authManager.getCurrentUser();
      if (currentUser) {
        this.userName = currentUser.name || '铲屎官';
      }
    } catch (err) {
      console.error('ProfileContent: Failed to load user', JSON.stringify(err));
    }
  }

  build() {
    Scroll() {
      Column() {
        this.ProfileHeader()
        this.StatsSection()
        this.MenuSection()
      }
      .width('100%')
      .padding({ bottom: 100 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.BG_PRIMARY)
    .scrollBar(BarState.Off)
  }

  @Builder
  ProfileHeader() {
    Column() {
      Column() {
        Column() {
          Text('👤')
            .fontSize(40)
        }
        .width(80)
        .height(80)
        .borderRadius(40)
        .backgroundColor(AppColors.PRIMARY_LIGHT)
        .justifyContent(FlexAlign.Center)
        .shadow({ radius: 12, color: AppColors.SHADOW, offsetY: 4 })

        Text(this.userName || '铲屎官')
          .fontSize(20)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 16 })

        Text('宠小伴 · 享受陪伴时光')
          .fontSize(13)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .width('100%')
      .padding({ top: 32, bottom: 28 })
    }
    .width('100%')
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  StatsSection() {
    Row() {
      Column() {
        Text(this.petCount.toString())
          .fontSize(22)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Text('我的宠物')
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      Column() {
        Text('12')
          .fontSize(22)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Text('收藏')
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
      Column() {
        Text('8')
          .fontSize(22)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Bold)
        Text('订单')
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 4 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 20, bottom: 20 })
    .margin({ left: 20, right: 20, top: 12 })
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
  }

  @Builder
  MenuSection() {
    Column() {
      ProfileMenuItem({ icon: '🐕', label: '我的宠物', onTap: () => RouterManager.push(PageUrls.MY_PETS) })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56, right: 20 })
      ProfileMenuItem({ icon: '📋', label: '健康记录', onTap: () => RouterManager.push(PageUrls.HEALTH_RECORDS) })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56, right: 20 })
      ProfileMenuItem({ icon: '📦', label: '我的订单', onTap: () => RouterManager.push(PageUrls.MY_ORDERS) })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56, right: 20 })
      ProfileMenuItem({ icon: '❤', label: '我的收藏', onTap: () => RouterManager.push(PageUrls.FAVORITES) })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56, right: 20 })
      ProfileMenuItem({ icon: '⚙️', label: '设置', onTap: () => RouterManager.push(PageUrls.SETTINGS) })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56, right: 20 })
      ProfileMenuItem({ icon: 'ℹ️', label: '关于我们', onTap: () => RouterManager.push(PageUrls.ABOUT_US) })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 12, bottom: 12 })
    .margin({ left: 20, right: 20, top: 12 })
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
  }
}

@Component
struct ProfileMenuItem {
  @Prop icon: string = '';
  @Prop label: string = '';
  onTap?: () => void;

  build() {
    Row() {
      Text(this.icon)
        .fontSize(20)
      Text(this.label)
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ left: 14 })
      Blank()
      Text('›')
        .fontSize(20)
        .fontColor(AppColors.TEXT_TERTIARY)
    }
    .width('100%')
    .height(56)
    .onClick(() => {
      this.onTap?.();
    })
  }
}
