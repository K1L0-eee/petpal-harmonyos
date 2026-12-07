import { AppColors } from '../ui/theme/Color';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager, PageUrls } from '../common/Router';
import { AuthManager } from '../data/AuthManager';
import { AppState } from '../common/AppState';

@Entry
@Component
struct Settings {
  @State notificationsEnabled: boolean = true;
  @State darkModeEnabled: boolean = false;
  @State isLoggingOut: boolean = false;

  async aboutToAppear() {
    await this.loadDarkMode();
  }

  async loadDarkMode() {
    try {
      const authManager = AuthManager.getInstance();
      this.darkModeEnabled = await authManager.isDarkMode();
    } catch (err) {
      console.error('Settings: Failed to load dark mode', JSON.stringify(err));
    }
  }

  async handleLogout() {
    this.isLoggingOut = true;
    try {
      await AppState.logout();
      ToastUtil.show('退出登录成功');
      RouterManager.replace(PageUrls.LOGIN);
    } catch (err) {
      ToastUtil.show('退出失败，请稍后重试');
    } finally {
      this.isLoggingOut = false;
    }
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 16 }) {
          this.ProfileSection()
          this.SettingsSection()
          this.OtherSection()
          this.LogoutSection()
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

  @Builder
  Header() {
    Row() {
      Button() {
        Text('‹')
          .fontSize(28)
          .fontColor(AppColors.TEXT_PRIMARY)
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        RouterManager.back();
      })

      Text('设置')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Blank()
        .width(48)
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 12 })
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  ProfileSection() {
    Column() {
      Text('个人信息')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .width('100%')
        .margin({ bottom: 12 })

      this.SettingItem('👤', '个人资料', () => {
        RouterManager.push(PageUrls.PROFILE);
      })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
      this.SettingItem('🔒', '账号安全', () => {
        ToastUtil.show('账号安全');
      })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
  }

  @Builder
  SettingsSection() {
    Column() {
      Text('通用设置')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .width('100%')
        .margin({ bottom: 12 })

      this.SwitchSettingItem('🔔', '消息通知', this.notificationsEnabled, (value: boolean) => {
        this.notificationsEnabled = value;
        ToastUtil.show(value ? '已开启通知' : '已关闭通知');
      })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
      this.SwitchSettingItem('🌙', '深色模式', this.darkModeEnabled, async (value: boolean) => {
        this.darkModeEnabled = value;
        try {
          const authManager = AuthManager.getInstance();
          await authManager.setDarkMode(value);
        } catch (err) {
          console.error('Settings: Failed to set dark mode', JSON.stringify(err));
        }
        ToastUtil.show(value ? '已切换到深色模式' : '已切换到浅色模式');
      })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
      this.SettingItem('🗂️', '清除缓存', () => {
        ToastUtil.show('缓存已清除');
      })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
  }

  @Builder
  OtherSection() {
    Column() {
      Text('其他')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .width('100%')
        .margin({ bottom: 12 })

      this.SettingItem('📖', '用户协议', () => {
        ToastUtil.show('用户协议');
      })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
      this.SettingItem('🔏', '隐私政策', () => {
        ToastUtil.show('隐私政策');
      })
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 56 })
      this.SettingItem('ℹ️', '关于我们', () => {
        RouterManager.push(PageUrls.ABOUT_US);
      })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
  }

  @Builder
  LogoutSection() {
    Column() {
      Button(this.isLoggingOut ? '退出中...' : '退出登录')
        .fontSize(16)
        .fontColor('#F56C6C')
        .type(ButtonType.Normal)
        .width('100%')
        .height(56)
        .backgroundColor(AppColors.CARD_BG)
        .borderRadius(20)
        .enabled(!this.isLoggingOut)
        .onClick(() => {
          this.handleLogout();
        })
    }
    .width('100%')
  }

  @Builder
  SettingItem(icon: string, label: string, onTap?: () => void) {
    Row() {
      Text(icon)
        .fontSize(20)
      Text(label)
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
      onTap?.();
    })
  }

  @Builder
  SwitchSettingItem(icon: string, label: string, value: boolean, onChange: (value: boolean) => void) {
    Row() {
      Text(icon)
        .fontSize(20)
      Text(label)
        .fontSize(15)
        .fontColor(AppColors.TEXT_PRIMARY)
        .margin({ left: 14 })
      Blank()
      Toggle({ type: ToggleType.Switch, isOn: value })
        .selectedColor(AppColors.PRIMARY_COLOR)
        .onChange((isOn: boolean) => {
          onChange(isOn);
        })
    }
    .width('100%')
    .height(56)
  }
}
