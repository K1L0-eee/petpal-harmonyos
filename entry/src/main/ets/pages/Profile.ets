import { AppColors } from '../ui/theme/Color';
import { RouterManager, PageUrls } from '../common/Router';
import { AppState } from '../common/AppState';
import { AuthManager } from '../data/AuthManager';
import { User, UserUpdate } from '../data/User';
import { ToastUtil } from '../common/ToastUtil';
import { ValidationUtils } from '../common/ValidationUtils';
import { RippleGradientButton } from '../ui/components/Buttons';

@Entry
@Component
struct Profile {
  @State isLoading: boolean = false;
  @State user: User | null = null;
  @State name: string = '';
  @State phone: string = '';
  @State avatar: string = '';
  @State bio: string = '';
  @State nameError: string = '';
  @State nameChanged: boolean = false;
  @State bioChanged: boolean = false;

  async aboutToAppear() {
    await this.loadUser();
  }

  async loadUser() {
    try {
      const authManager = AuthManager.getInstance();
      const currentUser = await authManager.getCurrentUser();
      if (currentUser) {
        this.user = currentUser;
        this.name = currentUser.name || '';
        this.phone = currentUser.phone || '';
        this.avatar = currentUser.avatar || '';
        this.bio = currentUser.bio || '';
        this.nameChanged = !!currentUser.name;
      }
    } catch (err) {
      console.error('Profile: Failed to load user', JSON.stringify(err));
    }
  }

  validateAndSetName(value: string): void {
    this.name = value;
    const validation = ValidationUtils.validateName(value);
    this.nameError = validation.valid ? '' : validation.message;
  }

  async saveName() {
    if (this.nameChanged && this.user?.name) {
      ToastUtil.show('昵称只能修改一次');
      return;
    }

    const nameValidation = ValidationUtils.validateName(this.name);
    this.nameError = nameValidation.valid ? '' : nameValidation.message;
    if (!nameValidation.valid) {
      return;
    }

    this.isLoading = true;
    try {
      const authManager = AuthManager.getInstance();
      const userUpdate: UserUpdate = {
        name: this.name,
        bio: this.user?.bio || '',
        avatar: this.avatar
      };
      await authManager.updateUser(userUpdate);
      await AppState.refreshUser();
      await this.loadUser();
      ToastUtil.show('保存成功');
    } catch (err) {
      ToastUtil.show('保存失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  async saveBio() {
    this.isLoading = true;
    try {
      const authManager = AuthManager.getInstance();
      const userUpdate: UserUpdate = {
        name: this.user?.name || '',
        bio: this.bio,
        avatar: this.avatar
      };
      await authManager.updateUser(userUpdate);
      await AppState.refreshUser();
      await this.loadUser();
      ToastUtil.show('保存成功');
    } catch (err) {
      ToastUtil.show('保存失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 16 }) {
          this.ProfileCard()
          this.InfoSection()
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

      Text('个人资料')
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
  ProfileCard() {
    Column() {
      Column() {
        Text(this.name.charAt(0) || 'U')
          .fontSize(40)
          .fontColor(Color.White)
      }
      .width(80)
      .height(80)
      .borderRadius(40)
      .backgroundColor(AppColors.PRIMARY_COLOR)
      .justifyContent(FlexAlign.Center)

      Text(this.name || '用户' + this.phone.slice(-4))
        .fontSize(20)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 12 })

      Text(this.phone)
        .fontSize(14)
        .fontColor(AppColors.TEXT_SECONDARY)
        .margin({ top: 4 })
    }
    .width('100%')
    .padding(24)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
  }

  @Builder
  InfoSection() {
    Column() {
      Text('基本信息')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .width('100%')
        .margin({ bottom: 12 })

      this.NameItem()
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 16 })
      this.PhoneItem()
      Divider().color(AppColors.BG_SECONDARY).margin({ left: 16 })
      this.BioItem()
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
  }

  @Builder
  NameItem() {
    Column() {
      Row() {
        Text('昵称')
          .fontSize(15)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width(80)

        Blank()

        TextInput({ text: this.name, placeholder: '请输入昵称' })
          .type(InputType.Normal)
          .enterKeyType(EnterKeyType.Done)
          .enabled(!this.nameChanged || !this.user?.name)
          .onChange((value: string) => {
            this.validateAndSetName(value);
          })
          .onSubmit(() => {
            this.saveName();
          })
          .height(48)
          .backgroundColor(AppColors.BG_SECONDARY)
          .borderRadius(12)
          .padding({ left: 12, right: 12 })
          .layoutWeight(1)
      }
      .width('100%')

      if (this.nameError) {
        Text(this.nameError)
          .fontSize(12)
          .fontColor('#F56C6C')
          .alignSelf(ItemAlign.Start)
          .margin({ top: 4 })
      }

      if (this.nameChanged && this.user?.name) {
        Text('昵称只能修改一次')
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
          .alignSelf(ItemAlign.Start)
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  @Builder
  PhoneItem() {
    Row() {
      Text('手机号')
        .fontSize(15)
        .fontColor(AppColors.TEXT_SECONDARY)
        .width(80)

      Blank()

      Text(this.phone)
        .fontSize(15)
        .fontColor(AppColors.TEXT_TERTIARY)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .height(52)
  }

  @Builder
  BioItem() {
    Column() {
      Text('个人简介')
        .fontSize(14)
        .fontColor(AppColors.TEXT_SECONDARY)
        .alignSelf(ItemAlign.Start)

      TextArea({ text: this.bio, placeholder: '请输入个人简介' })
        .onChange((value: string) => {
          this.bio = value;
        })
        .onChange(() => {
          this.saveBio();
        })
        .height(100)
        .backgroundColor(AppColors.BG_SECONDARY)
        .borderRadius(12)
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .margin({ top: 8 })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }
}
