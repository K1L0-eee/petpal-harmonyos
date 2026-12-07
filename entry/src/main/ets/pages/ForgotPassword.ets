import { RouterManager, PageUrls } from '../common/Router';
import { RippleGradientButton } from '../ui/components/Buttons';
import { AppColors } from '../ui/theme/Color';
import { AuthManager } from '../data/AuthManager';
import { AppState } from '../common/AppState';
import { ToastUtil } from '../common/ToastUtil';
import { ValidationUtils } from '../common/ValidationUtils';

@Entry
@Component
struct ForgotPassword {
  @State phone: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State newPasswordVisible: boolean = false;
  @State confirmPasswordVisible: boolean = false;
  @State isLoading: boolean = false;
  @State phoneError: string = '';
  @State newPasswordError: string = '';
  @State confirmPasswordError: string = '';
  @State step: number = 1;

  validateAndSetPhone(value: string): void {
    this.phone = value;
    const validation = ValidationUtils.validatePhone(value);
    this.phoneError = validation.valid ? '' : validation.message;
  }

  validateAndSetNewPassword(value: string): void {
    this.newPassword = value;
    const validation = ValidationUtils.validatePassword(value);
    this.newPasswordError = validation.valid ? '' : validation.message;
  }

  validateAndSetConfirmPassword(value: string): void {
    this.confirmPassword = value;
    const validation = ValidationUtils.validateConfirmPassword(this.newPassword, value);
    this.confirmPasswordError = validation.valid ? '' : validation.message;
  }

  validateStep1(): boolean {
    const phoneValidation = ValidationUtils.validatePhone(this.phone);
    this.phoneError = phoneValidation.valid ? '' : phoneValidation.message;
    return phoneValidation.valid;
  }

  validateStep2(): boolean {
    const newPasswordValidation = ValidationUtils.validatePassword(this.newPassword);
    const confirmValidation = ValidationUtils.validateConfirmPassword(this.newPassword, this.confirmPassword);

    this.newPasswordError = newPasswordValidation.valid ? '' : newPasswordValidation.message;
    this.confirmPasswordError = confirmValidation.valid ? '' : confirmValidation.message;

    return newPasswordValidation.valid && confirmValidation.valid;
  }

  async handleStep1() {
    if (!this.validateStep1()) {
      return;
    }

    this.isLoading = true;

    try {
      const authManager = AuthManager.getInstance();
      const existingUser = await authManager.findUserByPhone(this.phone);
      if (!existingUser) {
        ToastUtil.show('该手机号未注册');
        return;
      }
      this.step = 2;
      ToastUtil.show('请设置新密码');
    } catch (err) {
      ToastUtil.show('验证失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  async handleResetPassword() {
    if (!this.validateStep2()) {
      return;
    }

    this.isLoading = true;

    try {
      const authManager = AuthManager.getInstance();
      await authManager.resetPassword(this.phone, this.newPassword);
      ToastUtil.show('密码重置成功！');
      RouterManager.replace(PageUrls.LOGIN);
    } catch (err) {
      ToastUtil.show(err.message || '重置失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      Column() {
        Row() {
          Button('←')
            .fontSize(24)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              if (this.step === 2) {
                this.step = 1;
              } else {
                RouterManager.back();
              }
            })
            .margin({ right: 12 })

          Text(this.step === 1 ? '忘记密码' : '重置密码')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.TEXT_PRIMARY)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding(16)

      Column() {
        if (this.step === 1) {
          Column() {
            Column() {
              Text('请输入您的手机号')
                .fontSize(14)
                .fontColor(AppColors.TEXT_SECONDARY)
                .alignSelf(ItemAlign.Start)

              TextInput({ text: this.phone, placeholder: '请输入手机号' })
                .type(InputType.PhoneNumber)
                .enterKeyType(EnterKeyType.Done)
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

            RippleGradientButton({
              text: this.isLoading ? '验证中...' : '下一步',
              isLoading: this.isLoading,
              isEnabled: !this.isLoading,
              onTap: () => {
                this.handleStep1();
              }
            })
            .margin({ top: 32 })
          }
          .width('100%')
          .padding(24)
        } else {
          Column() {
            Column() {
              Text('请设置新密码')
                .fontSize(14)
                .fontColor(AppColors.TEXT_SECONDARY)
                .alignSelf(ItemAlign.Start)

              Row() {
                TextInput({ text: this.newPassword, placeholder: '请输入新密码' })
                  .type(this.newPasswordVisible ? InputType.Normal : InputType.Password)
                  .showPasswordIcon(false)
                  .enterKeyType(EnterKeyType.Next)
                  .onChange((value: string) => {
                    this.validateAndSetNewPassword(value);
                  })
                  .layoutWeight(1)
                  .backgroundColor(Color.Transparent)
                  .height('100%')

                Button('👁️')
                  .fontSize(16)
                  .backgroundColor(Color.Transparent)
                  .onClick(() => {
                    this.newPasswordVisible = !this.newPasswordVisible;
                  })
              }
              .height(48)
              .backgroundColor(AppColors.BG_SECONDARY)
              .borderRadius(12)
              .padding({ left: 16, right: 16 })
              .margin({ top: 8 })

              if (this.newPasswordError) {
                Text(this.newPasswordError)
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
            .margin({ top: 8 })

            Column() {
              Text('请确认新密码')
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

            RippleGradientButton({
              text: this.isLoading ? '重置中...' : '确认重置',
              isLoading: this.isLoading,
              isEnabled: !this.isLoading,
              onTap: () => {
                this.handleResetPassword();
              }
            })
            .margin({ top: 32 })
          }
          .width('100%')
          .padding(24)
        }
      }
      .width('100%')
      .backgroundColor(AppColors.CARD_BG)
      .borderRadius(24)
      .shadow({
        radius: 20,
        color: '#1A000000',
        offsetY: 8
      })
      .margin({ left: 20, right: 20, top: 20 })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.WHITE)
  }
}
