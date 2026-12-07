import { RouterManager, PageUrls } from '../common/Router';
import { RippleGradientButton } from '../ui/components/Buttons';
import { AppColors } from '../ui/theme/Color';
import { AuthManager } from '../data/AuthManager';
import { AppState } from '../common/AppState';
import { ToastUtil } from '../common/ToastUtil';
import { ValidationUtils } from '../common/ValidationUtils';

@Entry
@Component
struct Login {
  @State phone: string = '';
  @State password: string = '';
  @State passwordVisible: boolean = false;
  @State isLoading: boolean = false;
  @State phoneError: string = '';
  @State passwordError: string = '';

  validateAndSetPhone(value: string): void {
    this.phone = value;
    const validation = ValidationUtils.validatePhone(value);
    this.phoneError = validation.valid ? '' : validation.message;
  }

  validateAndSetPassword(value: string): void {
    this.password = value;
    const validation = ValidationUtils.validatePassword(value);
    this.passwordError = validation.valid ? '' : validation.message;
  }

  validateForm(): boolean {
    const phoneValidation = ValidationUtils.validatePhone(this.phone);
    const passwordValidation = ValidationUtils.validatePassword(this.password);

    this.phoneError = phoneValidation.valid ? '' : phoneValidation.message;
    this.passwordError = passwordValidation.valid ? '' : passwordValidation.message;

    return phoneValidation.valid && passwordValidation.valid;
  }

  async handleLogin() {
    if (!this.phone || !this.password) {
      ToastUtil.show('请输入手机号和密码');
      return;
    }

    this.isLoading = true;

    try {
      const authManager = AuthManager.getInstance();
      await authManager.login(this.phone, this.password);
      await AppState.init();
      ToastUtil.show('登录成功！');
      RouterManager.replace(PageUrls.MAIN);
    } catch (err) {
      ToastUtil.show(err.message || '登录失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  handleThirdPartyLogin(platform: string) {
    ToastUtil.show(platform + '登录开发中，敬请期待');
  }

  build() {
    Column() {
      Column() {
        Text('PetPal')
          .fontSize(48)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.PRIMARY_COLOR)

        Text('欢迎回来')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 24 })

        Text('登录后享受完整功能')
          .fontSize(16)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 12 })
          .textAlign(TextAlign.Center)
      }
      .margin({ top: 60, bottom: 40 })

      Column() {
        Column() {
          Text('手机号')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)

          TextInput({ text: this.phone, placeholder: '请输入手机号' })
            .type(InputType.PhoneNumber)
            .enterKeyType(EnterKeyType.Next)
            .onChange((value: string) => {
              this.validateAndSetPhone(value);
            })
            .height(48)
            .backgroundColor(AppColors.BG_SECONDARY)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .margin({ top: 8 })

          if (this.phoneError) {
            Text(this.phoneError)
              .fontSize(12)
              .fontColor('#F56C6C')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 4 })
          }
        }
        .width('100%')

        Column() {
          Text('密码')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)
            .alignSelf(ItemAlign.Start)
            .margin({ top: 16 })

          Row() {
              TextInput({ text: this.password, placeholder: '请输入密码' })
                .type(this.passwordVisible ? InputType.Normal : InputType.Password)
                .showPasswordIcon(false)
                .enterKeyType(EnterKeyType.Done)
                .onChange((value: string) => {
                  this.validateAndSetPassword(value);
                })
                .layoutWeight(1)
                .backgroundColor(Color.Transparent)
                .height('100%')

              Button('👁️')
                .fontSize(16)
                .backgroundColor(Color.Transparent)
                .onClick(() => {
                  this.passwordVisible = !this.passwordVisible;
                })
            }
          .height(48)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(12)
          .padding({ left: 16, right: 16 })
          .margin({ top: 8 })

          if (this.passwordError) {
            Text(this.passwordError)
              .fontSize(12)
              .fontColor('#F56C6C')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 4 })
          }
        }
        .width('100%')

        Row() {
          Blank()

          Text('忘记密码？')
            .fontSize(14)
            .fontColor(AppColors.PRIMARY_COLOR)
            .onClick(() => {
              RouterManager.push(PageUrls.FORGOT_PASSWORD);
            })
        }
        .width('100%')
        .margin({ top: 16 })

        RippleGradientButton({
          text: this.isLoading ? '登录中...' : '登录',
          isLoading: this.isLoading,
          isEnabled: !this.isLoading,
          onTap: () => {
            this.handleLogin();
          }
        })
        .margin({ top: 24 })

        Row() {
          Column() {
            Divider()
              .color(AppColors.BG_SECONDARY)
          }
          .layoutWeight(1)

          Text('或')
            .fontSize(14)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ left: 16, right: 16 })

          Column() {
            Divider()
              .color(AppColors.BG_SECONDARY)
          }
          .layoutWeight(1)
        }
        .width('100%')
        .margin({ top: 24 })

        Row({ space: 24 }) {
          Column() {
            Text('微信')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ top: 8 })
          }
          .onClick(() => {
            this.handleThirdPartyLogin('微信');
          })

          Column() {
            Text('QQ')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ top: 8 })
          }
          .onClick(() => {
            this.handleThirdPartyLogin('QQ');
          })

          Column() {
            Text('微博')
              .fontSize(12)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ top: 8 })
          }
          .onClick(() => {
            this.handleThirdPartyLogin('微博');
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 24 })

        Row() {
          Text('还没有账号？')
            .fontSize(14)
            .fontColor(AppColors.TEXT_SECONDARY)

          Text('立即注册')
            .fontSize(14)
            .fontColor(AppColors.PRIMARY_COLOR)
            .fontWeight(FontWeight.Bold)
            .margin({ left: 4 })
            .onClick(() => {
              RouterManager.replace(PageUrls.REGISTER);
            })
        }
        .margin({ top: 24 })
      }
      .width('100%')
      .padding(24)
      .backgroundColor(AppColors.CARD_BG)
      .borderRadius(24)
      .shadow({
        radius: 20,
        color: '#1A000000',
        offsetY: 8
      })
      .margin({ left: 20, right: 20 })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, bottom: 32 })
    .backgroundColor(AppColors.WHITE)
  }
}
