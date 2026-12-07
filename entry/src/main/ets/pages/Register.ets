import { RouterManager, PageUrls } from '../common/Router';
import { RippleGradientButton } from '../ui/components/Buttons';
import { AppColors } from '../ui/theme/Color';
import { AuthManager } from '../data/AuthManager';
import { AppState } from '../common/AppState';
import { ToastUtil } from '../common/ToastUtil';
import { ValidationUtils } from '../common/ValidationUtils';

@Entry
@Component
struct Register {
  @State name: string = '';
  @State phone: string = '';
  @State password: string = '';
  @State confirmPassword: string = '';
  @State passwordVisible: boolean = false;
  @State confirmPasswordVisible: boolean = false;
  @State isLoading: boolean = false;
  @State agreed: boolean = false;
  @State nameError: string = '';
  @State phoneError: string = '';
  @State passwordError: string = '';
  @State confirmPasswordError: string = '';

  validateAndSetName(value: string): void {
    this.name = value;
    const validation = ValidationUtils.validateName(value);
    this.nameError = validation.valid ? '' : validation.message;
  }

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

  validateAndSetConfirmPassword(value: string): void {
    this.confirmPassword = value;
    const validation = ValidationUtils.validateConfirmPassword(this.password, value);
    this.confirmPasswordError = validation.valid ? '' : validation.message;
  }

  validateForm(): boolean {
    const phoneValidation = ValidationUtils.validatePhone(this.phone);
    const passwordValidation = ValidationUtils.validatePassword(this.password);
    const confirmValidation = ValidationUtils.validateConfirmPassword(this.password, this.confirmPassword);
    const nameValidation = ValidationUtils.validateName(this.name);

    this.phoneError = phoneValidation.valid ? '' : phoneValidation.message;
    this.passwordError = passwordValidation.valid ? '' : passwordValidation.message;
    this.confirmPasswordError = confirmValidation.valid ? '' : confirmValidation.message;
    this.nameError = nameValidation.valid ? '' : nameValidation.message;

    if (!this.agreed) {
      ToastUtil.show('请先同意用户协议和隐私政策');
      return false;
    }

    return phoneValidation.valid && passwordValidation.valid && confirmValidation.valid && nameValidation.valid;
  }

  async handleRegister() {
    if (!this.validateForm()) {
      return;
    }

    this.isLoading = true;

    try {
      const authManager = AuthManager.getInstance();
      await authManager.register(this.phone, this.password, this.name);
      await AppState.init();
      ToastUtil.show('注册成功！');
      RouterManager.replace(PageUrls.MAIN);
    } catch (err) {
      ToastUtil.show(err.message || '注册失败，请稍后重试');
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

        Text('创建账号')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.TEXT_PRIMARY)
          .margin({ top: 24 })

        Text('加入PetPal大家庭')
          .fontSize(16)
          .fontColor(AppColors.TEXT_SECONDARY)
          .margin({ top: 12 })
          .textAlign(TextAlign.Center)
      }
      .margin({ top: 40, bottom: 24 })

      Scroll() {
        Column() {
          Column() {
            Text('昵称')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)
              .alignSelf(ItemAlign.Start)

            TextInput({ text: this.name, placeholder: '请输入昵称' })
              .type(InputType.Normal)
              .enterKeyType(EnterKeyType.Next)
              .onChange((value: string) => {
                this.validateAndSetName(value);
              })
              .height(48)
              .backgroundColor(AppColors.BG_SECONDARY)
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
              .margin({ top: 8 })

            if (this.nameError) {
              Text(this.nameError)
                .fontSize(12)
                .fontColor('#F56C6C')
                .alignSelf(ItemAlign.Start)
                .margin({ top: 4 })
            }
          }
          .width('100%')

          Column() {
            Text('手机号')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)
              .alignSelf(ItemAlign.Start)
              .margin({ top: 16 })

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
                .enterKeyType(EnterKeyType.Next)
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

            Text('密码需要包含字母和数字，长度6-20位')
              .fontSize(12)
              .fontColor(AppColors.TEXT_TERTIARY)
              .alignSelf(ItemAlign.Start)
              .margin({ top: 4 })
          }
          .width('100%')

          Column() {
            Text('确认密码')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)
              .alignSelf(ItemAlign.Start)
              .margin({ top: 16 })

            Row() {
              TextInput({ text: this.confirmPassword, placeholder: '请再次输入密码' })
                .type(this.confirmPasswordVisible ? InputType.Normal : InputType.Password)
                .showPasswordIcon(false)
                .enterKeyType(EnterKeyType.Done)
                .onChange((value: string) => {
                  this.validateAndSetConfirmPassword(value);
                })
                .layoutWeight(1)
                .backgroundColor(Color.Transparent)
                .height('100%')

              Button('👁️')
                .fontSize(16)
                .backgroundColor(Color.Transparent)
                .onClick(() => {
                  this.confirmPasswordVisible = !this.confirmPasswordVisible;
                })
            }
            .height(48)
            .backgroundColor(AppColors.BG_SECONDARY)
            .borderRadius(12)
            .padding({ left: 16, right: 16 })
            .margin({ top: 8 })

            if (this.confirmPasswordError) {
              Text(this.confirmPasswordError)
                .fontSize(12)
                .fontColor('#F56C6C')
                .alignSelf(ItemAlign.Start)
                .margin({ top: 4 })
            }
          }
          .width('100%')

          Row() {
            Column() {
              if (this.agreed) {
                Text('✓')
                  .fontSize(12)
                  .fontColor(Color.White)
              }
            }
            .width(18)
            .height(18)
            .borderRadius(4)
            .backgroundColor(this.agreed ? AppColors.PRIMARY_COLOR : '#E2E8F0')
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.agreed = !this.agreed;
            })

            Text('我已阅读并同意')
              .fontSize(13)
              .fontColor(AppColors.TEXT_SECONDARY)
              .margin({ left: 8 })

            Text('用户协议')
              .fontSize(13)
              .fontColor(AppColors.PRIMARY_COLOR)

            Text('和')
              .fontSize(13)
              .fontColor(AppColors.TEXT_SECONDARY)

            Text('隐私政策')
              .fontSize(13)
              .fontColor(AppColors.PRIMARY_COLOR)
          }
          .width('100%')
          .margin({ top: 20 })

          RippleGradientButton({
            text: this.isLoading ? '注册中...' : '注册',
            isLoading: this.isLoading,
            isEnabled: !this.isLoading,
            onTap: () => {
              this.handleRegister();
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
            Text('已有账号？')
              .fontSize(14)
              .fontColor(AppColors.TEXT_SECONDARY)

            Text('立即登录')
              .fontSize(14)
              .fontColor(AppColors.PRIMARY_COLOR)
              .fontWeight(FontWeight.Bold)
              .margin({ left: 4 })
              .onClick(() => {
                RouterManager.replace(PageUrls.LOGIN);
              })
          }
          .margin({ top: 24, bottom: 24 })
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
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .margin({ left: 20, right: 20 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 16, right: 16, bottom: 16 })
    .backgroundColor(AppColors.WHITE)
  }
}
