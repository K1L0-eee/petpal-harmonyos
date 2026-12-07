import { AppColors } from '../ui/theme/Color';
import { RouterManager, PetEditParams } from '../common/Router';
import { ToastUtil } from '../common/ToastUtil';
import { PhotoPickerUtil } from '../common/PhotoPickerUtil';
import { Pet, PetType, Gender } from '../data/Pet';
import { PetManager } from '../data/PetManager';

interface AvatarOption {
  name: string;
  file: string;
}

// 品种数据
const catBreeds = [
  '布偶猫', '暹罗猫', '缅因猫', '英短银渐层',
  '狸花猫', '美短猫', '英短猫', '英短金渐层'
];

const dogBreeds = [
  '金毛犬', '拉布拉多', '柯基犬', '博美犬',
  '哈士奇', '边牧犬', '柴犬', '贵宾犬'
];

const genderOptions = ['弟弟', '妹妹'];
const neuteredOptions = ['未绝育', '已绝育'];

// 头像数据
const catAvatars: AvatarOption[] = [
  { name: '布偶猫', file: 'buroumao' },
  { name: '暹罗猫', file: 'xianluomao' },
  { name: '缅因猫', file: 'mianyinmao' },
  { name: '英短银渐层', file: 'yingduanyinjianceng' },
  { name: '狸花猫', file: 'lihuamao' },
  { name: '美短猫', file: 'meiduanmao' },
  { name: '英短猫', file: 'yingduanmao' },
  { name: '英短金渐层', file: 'yingduanjinjianceng' }
];

const dogAvatars: AvatarOption[] = [
  { name: '金毛犬', file: 'jinmaoquan' },
  { name: '拉布拉多', file: 'labuladuo' },
  { name: '柯基犬', file: 'kejiquan' },
  { name: '博美犬', file: 'bomeiquan' },
  { name: '哈士奇', file: 'hashiqi' },
  { name: '边牧犬', file: 'bianmuquan' },
  { name: '柴犬', file: 'chaiquan' },
  { name: '贵宾犬', file: 'guibinquan' }
];

@Entry
@Component
struct AddPet {
  @State isLoading: boolean = false;
  @State isEdit: boolean = false;
  @State editingPetId: string = '';
  @State petName: string = '';
  @State breed: string = '';
  @State birthDate: string = '';
  @State gender: Gender = Gender.UNKNOWN;
  @State isNeutered: boolean | null = null; // null表示未设置
  @State weight: number = 0;
  @State avatarUrl: string = '';
  @State avatarFile: string = ''; // 存储选择的默认头像文件名

  // 对话框控制
  @State showAvatarPicker: boolean = false;
  @State showDefaultAvatarPicker: boolean = false;
  @State showNameInput: boolean = false;
  @State showBreedPicker: boolean = false;
  @State showDatePicker: boolean = false;
  @State showGenderPicker: boolean = false;
  @State showNeuteredPicker: boolean = false;
  @State showWeightPicker: boolean = false;

  // 临时状态
  @State tempName: string = '';
  @State nameError: string = '';
  @State breedTab: number = 0; // 0=猫咪, 1=狗狗
  @State selectedYear: number = 0; // 0表示未设置
  @State selectedMonth: number = 0;
  @State selectedDay: number = 0;
  @State tempGenderIndex: number = 0; // 0=未设置
  @State tempNeuteredIndex: number = 0; // 0=未设置
  
  // 出生日期是否已设置
  @State birthDateSet: boolean = false;

  // 滚动选择器索引
  @State yearIndex: number = 0;
  @State monthIndex: number = 0;
  @State dayIndex: number = 0;

  // 体重选择
  @State weightValue: number = 5;
  
  // 体重刻度滚动
  private scroller: Scroller = new Scroller();

  // 年份数据
  @State years: string[] = [];
  @State months: string[] = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12'];
  @State days: string[] = [];

  aboutToAppear() {
    // 初始化年份数据
    const currentYear = new Date().getFullYear();
    for (let i = currentYear - 20; i <= currentYear; i++) {
      this.years.push(i.toString());
    }
    // 默认不选中任何年份（未设置状态）
    this.yearIndex = 0;
    this.selectedYear = 0;
    this.selectedMonth = 0;
    this.selectedDay = 0;
    this.updateDays();

    // 检查是否是编辑模式
    const params = RouterManager.getParams();
    if (params && params.petId) {
      this.isEdit = true;
      this.editingPetId = params.petId as string;
      this.loadPetData(this.editingPetId);
    }
  }

  async loadPetData(petId: string) {
    try {
      const petManager = PetManager.getInstance();
      const pet = await petManager.getPetById(petId);
      if (pet) {
        this.petName = pet.name;
        this.breed = pet.breed;
        
        // 处理生日 - 如果是时间戳就保持原样，如果是字符串就设置
        if (typeof pet.birthDate === 'number' && pet.birthDate > 0) {
          this.birthDate = `${pet.birthDate}`;
          // 尝试从时间戳解析日期
          const birthDateObj = new Date(pet.birthDate);
          this.selectedYear = birthDateObj.getFullYear();
          this.selectedMonth = birthDateObj.getMonth() + 1;
          this.selectedDay = birthDateObj.getDate();
          this.birthDateSet = true;
          
          // 更新索引
          const yearIndex = this.years.findIndex(y => parseInt(y) === this.selectedYear);
          if (yearIndex !== -1) this.yearIndex = yearIndex;
          this.monthIndex = this.selectedMonth - 1;
          this.updateDays();
          this.dayIndex = this.selectedDay - 1;
        } else {
          this.birthDate = '';
          this.selectedYear = 0;
          this.selectedMonth = 0;
          this.selectedDay = 0;
          this.birthDateSet = false;
        }
        
        this.gender = pet.gender;
        this.isNeutered = pet.isNeutered;
        this.weight = pet.weight;
        this.avatarUrl = pet.avatarUrl;
        this.avatarFile = pet.avatarFile;
        this.weightValue = pet.weight > 0 ? pet.weight : 5;

        // 更新其他索引
        this.tempGenderIndex = this.gender === Gender.MALE ? 0 : 1; // 0=弟弟, 1=妹妹
        this.tempNeuteredIndex = this.isNeutered === null ? 0 : (this.isNeutered ? 1 : 0); // 0=未绝育, 1=已绝育
      }
    } catch (error) {
      console.error('Failed to load pet:', JSON.stringify(error));
    }
  }

  updateDays() {
    const now = new Date();
    const currentYear = now.getFullYear();
    const currentMonth = now.getMonth() + 1;
    const currentDay = now.getDate();
    
    const daysInMonth = new Date(this.selectedYear, this.selectedMonth, 0).getDate();
    let maxDay = daysInMonth;
    
    // 如果是当前年月，只显示到今天
    if (this.selectedYear === currentYear && this.selectedMonth === currentMonth) {
      maxDay = currentDay;
    }
    
    this.days = [];
    for (let i = 1; i <= maxDay; i++) {
      this.days.push(i.toString());
    }
    if (this.selectedDay > maxDay) {
      this.selectedDay = maxDay;
      this.dayIndex = maxDay - 1;
    }
  }

  checkDate() {
    const now = new Date();
    const currentYear = now.getFullYear();
    const currentMonth = now.getMonth() + 1;
    const currentDay = now.getDate();

    if (this.selectedYear > currentYear) {
      this.selectedYear = currentYear;
      this.yearIndex = this.years.length - 1;
      this.selectedMonth = currentMonth;
      this.monthIndex = currentMonth - 1;
      this.selectedDay = currentDay;
      this.dayIndex = currentDay - 1;
      this.updateDays();
    } else if (this.selectedYear === currentYear) {
      if (this.selectedMonth > currentMonth) {
        this.selectedMonth = currentMonth;
        this.monthIndex = currentMonth - 1;
        this.selectedDay = currentDay;
        this.dayIndex = currentDay - 1;
        this.updateDays();
      } else if (this.selectedMonth === currentMonth) {
        if (this.selectedDay > currentDay) {
          this.selectedDay = currentDay;
          this.dayIndex = currentDay - 1;
        }
      }
    }
  }

  build() {
    Column() {
      this.Header()

      Scroll() {
        Column({ space: 20 }) {
          this.AvatarSection()
          this.FormSection()
          this.SaveButton()
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 20, bottom: 100 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)

      // 所有对话框
      this.AvatarPickerDialog()
      this.DefaultAvatarPickerDialog()
      this.NameInputDialog()
      this.BreedPickerDialog()
      this.DatePickerDialog()
      this.GenderPickerDialog()
      this.NeuteredPickerDialog()
      this.WeightPickerDialog()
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

      Blank()
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 12 })
    .backgroundColor(Color.White)
  }

  @Builder
  AvatarSection() {
    Column() {
      Column() {
        if (this.avatarUrl) {
          Image(this.avatarUrl)
            .width(60)
            .height(60)
            .objectFit(ImageFit.Cover)
        } else if (this.avatarFile) {
          Image($r('app.media.' + this.avatarFile))
            .width(60)
            .height(60)
            .objectFit(ImageFit.Cover)
        } else {
          Image($r('sys.media.ohos_ic_public_camera'))
            .width(60)
            .height(60)
            .objectFit(ImageFit.Contain)
            .fillColor(Color.White)
        }
      }
      .width(120)
      .height(120)
      .borderRadius(60)
      .backgroundColor(this.avatarFile || this.avatarUrl ? Color.Transparent : AppColors.PRIMARY_COLOR)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.showAvatarPicker = true;
      })

      Text('点击添加照片')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: 16 })
    }
    .width('100%')
    .padding({ top: 20, bottom: 20 })
  }

  @Builder
  FormSection() {
    Column() {
      // 宠物昵称
      Row() {
        Text('宠物昵称')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)

        Blank()

        Text(this.petName ? this.petName : '未设置')
          .fontSize(15)
          .fontColor(this.petName ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .textAlign(TextAlign.End)

        Text('›')
          .fontSize(18)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .onClick(() => {
        this.tempName = this.petName;
        this.nameError = '';
        this.showNameInput = true;
      })

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ left: 16 })

      // 宠物品种
      Row() {
        Text('宠物品种')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)

        Blank()

        Text(this.breed ? this.breed : '未设置')
          .fontSize(15)
          .fontColor(this.breed ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .textAlign(TextAlign.End)

        Text('›')
          .fontSize(18)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .onClick(() => {
        this.showBreedPicker = true;
      })

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ left: 16 })

      // 出生日期
      Row() {
        Text('出生日期')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)

        Blank()

        Text(this.getBirthDateText())
          .fontSize(15)
          .fontColor(this.selectedYear > 0 ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .textAlign(TextAlign.End)

        Text('›')
          .fontSize(18)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .onClick(() => {
        this.showDatePicker = true;
      })

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ left: 16 })

      // 宠物性别
      Row() {
        Text('宠物性别')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)

        Blank()

        Text(this.getGenderText())
          .fontSize(15)
          .fontColor(this.gender !== Gender.UNKNOWN ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .textAlign(TextAlign.End)

        Text('›')
          .fontSize(18)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .onClick(() => {
        this.tempGenderIndex = this.gender === Gender.MALE ? 0 : 1;
        this.showGenderPicker = true;
      })

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ left: 16 })

      // 是否绝育
      Row() {
        Text('是否绝育')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)

        Blank()

        Text(this.getNeuteredText())
          .fontSize(15)
          .fontColor(this.isNeutered === null ? AppColors.TEXT_TERTIARY : AppColors.TEXT_PRIMARY)
          .textAlign(TextAlign.End)

        Text('›')
          .fontSize(18)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .onClick(() => {
        if (this.isNeutered === null) {
          this.tempNeuteredIndex = 0;
        } else if (this.isNeutered) {
          this.tempNeuteredIndex = 2;
        } else {
          this.tempNeuteredIndex = 1;
        }
        this.showNeuteredPicker = true;
      })

      Divider()
        .color(AppColors.BG_SECONDARY)
        .margin({ left: 16 })

      // 宠物体重
      Row() {
        Text('宠物体重')
          .fontSize(15)
          .fontColor(AppColors.TEXT_PRIMARY)

        Blank()

        Text(this.weight > 0 ? `${this.weight.toFixed(1)}kg` : '未设置')
          .fontSize(15)
          .fontColor(this.weight > 0 ? AppColors.TEXT_PRIMARY : AppColors.TEXT_TERTIARY)
          .textAlign(TextAlign.End)

        Text('›')
          .fontSize(18)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ left: 8 })
      }
      .width('100%')
      .height(56)
      .onClick(() => {
        if (this.weight === 0) {
          this.weightValue = 5;
        } else {
          this.weightValue = this.weight;
        }
        this.showWeightPicker = true;
      })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(Color.White)
    .borderRadius(20)
  }

  @Builder
  SaveButton() {
    Button() {
      if (this.isLoading) {
        LoadingProgress()
          .width(24)
          .height(24)
          .color(Color.White)
      } else {
        Text('保存宠物')
          .fontSize(16)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
    }
    .width('100%')
    .height(56)
    .borderRadius(28)
    .backgroundColor(this.canSave() ? AppColors.PRIMARY_COLOR : '#D0D0D0')
    .enabled(this.canSave())
    .onClick(() => {
      this.savePet();
    })
    .margin({ top: 8 })
  }

  canSave(): boolean {
    return this.petName.length > 0;
  }

  getGenderText(): string {
    switch (this.gender) {
      case Gender.MALE: return '弟弟';
      case Gender.FEMALE: return '妹妹';
      default: return '未设置';
    }
  }

  getNeuteredText(): string {
    if (this.isNeutered === null) return '未设置';
    return this.isNeutered ? '已绝育' : '未绝育';
  }

  getBirthDateText(): string {
    if (this.birthDateSet && this.selectedYear > 0 && this.selectedMonth > 0 && this.selectedDay > 0) {
      return `${this.selectedYear}年${this.selectedMonth}月${this.selectedDay}日`;
    }
    return '未设置';
  }

  async savePet() {
    if (!this.petName) {
      ToastUtil.show('请输入宠物昵称');
      return;
    }

    this.isLoading = true;

    try {
      const petManager = PetManager.getInstance();
      const pet = new Pet();
      
      if (this.isEdit) {
        pet.id = this.editingPetId;
      } else {
        pet.id = 'pet_' + Date.now();
      }
      
      pet.name = this.petName;
      pet.breed = this.breed;
      
      // 处理生日 - 从年月日转换为时间戳
      if (this.birthDateSet && this.selectedYear > 0 && this.selectedMonth > 0 && this.selectedDay > 0) {
        const birthDateObj = new Date(this.selectedYear, this.selectedMonth - 1, this.selectedDay);
        pet.birthDate = birthDateObj.getTime();
      } else {
        pet.birthDate = 0;
      }
      
      pet.gender = this.gender;
      pet.isNeutered = this.isNeutered !== null ? this.isNeutered : false;
      pet.weight = this.weight;
      if (this.avatarUrl) {
        pet.avatarUrl = this.avatarUrl;
        pet.avatarFile = '';
      } else if (this.avatarFile) {
        pet.avatarFile = this.avatarFile;
        pet.avatarUrl = '';
      }
      if (this.breedTab === 0) {
        pet.type = PetType.CAT;
      } else {
        pet.type = PetType.DOG;
      }

      if (this.isEdit) {
        await petManager.updatePet(pet);
        ToastUtil.show('修改成功！');
      } else {
        await petManager.addPet(pet);
        ToastUtil.show('保存成功！');
      }
      
      RouterManager.back();
    } catch (error) {
      ToastUtil.show('保存失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  // 头像选择对话框
  @Builder
  AvatarPickerDialog() {
    if (this.showAvatarPicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showAvatarPicker = false;
          })

        Column() {
          Button() {
            Text('拍照')
              .fontSize(16)
              .fontColor(AppColors.PRIMARY_COLOR)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(Color.White)
          .margin({ bottom: 12 })
          .onClick(async () => {
            try {
              const uri = await PhotoPickerUtil.takePhoto();
              this.avatarUrl = uri;
              this.avatarFile = '';
              this.showAvatarPicker = false;
            } catch (error) {
              ToastUtil.show('拍照失败');
              this.showAvatarPicker = false;
            }
          })

          Button() {
            Text('从相册选择')
              .fontSize(16)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(AppColors.BG_SECONDARY)
          .onClick(async () => {
            try {
              const uri = await PhotoPickerUtil.pickFromGallery();
              this.avatarUrl = uri;
              this.avatarFile = '';
              this.showAvatarPicker = false;
            } catch (error) {
              ToastUtil.show('选择照片失败');
              this.showAvatarPicker = false;
            }
          })
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 默认头像选择对话框
  @Builder
  DefaultAvatarPickerDialog() {
    if (this.showDefaultAvatarPicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showDefaultAvatarPicker = false;
          })

        Column() {
          // 标题
          Text('选择头像')
            .fontSize(18)
            .fontColor(AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)
            .margin({ bottom: 16 })

          // 选项卡
          Row() {
            Text('猫咪')
              .fontSize(14)
              .fontColor(this.breedTab === 0 ? AppColors.PRIMARY_COLOR : AppColors.TEXT_TERTIARY)
              .padding({ left: 24, right: 24, top: 8, bottom: 8 })
              .backgroundColor(this.breedTab === 0 ? AppColors.PRIMARY_LIGHT : Color.Transparent)
              .borderRadius(16)
              .onClick(() => {
                this.breedTab = 0;
              })

            Text('狗狗')
              .fontSize(14)
              .fontColor(this.breedTab === 1 ? AppColors.PRIMARY_COLOR : AppColors.TEXT_TERTIARY)
              .padding({ left: 24, right: 24, top: 8, bottom: 8 })
              .backgroundColor(this.breedTab === 1 ? AppColors.PRIMARY_LIGHT : Color.Transparent)
              .borderRadius(16)
              .margin({ left: 12 })
              .onClick(() => {
                this.breedTab = 1;
              })
          }
          .width('100%')
          .margin({ bottom: 20 })

          // 头像网格
          Grid() {
            ForEach(this.breedTab === 0 ? catAvatars : dogAvatars, (avatar: AvatarOption) => {
              GridItem() {
                Column() {
                  Image($r('app.media.' + avatar.file))
                    .width(80)
                    .height(80)
                    .objectFit(ImageFit.Cover)
                    .borderRadius(40)

                  Text(avatar.name)
                    .fontSize(12)
                    .fontColor(AppColors.TEXT_TERTIARY)
                    .margin({ top: 4 })
                }
                .width('100%')
                .padding(8)
                .onClick(() => {
                  this.avatarFile = avatar.file;
                  this.avatarUrl = '';
                  this.showDefaultAvatarPicker = false;
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsGap(12)
          .columnsGap(12)
          .width('100%')
          .height(300)
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 昵称输入对话框
  @Builder
  NameInputDialog() {
    if (this.showNameInput) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showNameInput = false;
          })

        Column() {
          Row() {
            Blank()

            Text('修改宠物昵称')
              .fontSize(18)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Blank()

            Button() {
              Text('×')
                .fontSize(28)
                .fontColor(AppColors.TEXT_TERTIARY)
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.showNameInput = false;
            })
          }
          .width('100%')
          .margin({ bottom: 24 })

          Column() {
            TextInput({ text: this.tempName, placeholder: '宠物昵称' })
              .fontSize(16)
              .onChange((value: string) => {
                this.tempName = value;
                if (!value || value.length === 0) {
                  this.nameError = '宠物昵称不能为空';
                } else {
                  this.nameError = '';
                }
              })
              .height(60)
              .padding({ left: 16, right: 16 })
              .backgroundColor(AppColors.BG_SECONDARY)
              .borderRadius(12)
          }
          .width('100%')

          if (this.nameError) {
            Text(this.nameError)
              .fontSize(14)
              .fontColor('#F56C6C')
              .alignSelf(ItemAlign.Start)
              .margin({ top: 8, bottom: 24 })
          } else {
            // 没有错误时也增加间距
            Blank()
              .height(24)
          }

          Button() {
            Text('保存')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(this.tempName.length > 0 ? AppColors.PRIMARY_COLOR : '#D0D0D0')
          .enabled(this.tempName.length > 0)
          .onClick(() => {
            if (this.tempName.length > 0) {
              this.petName = this.tempName;
              this.showNameInput = false;
            }
          })
        }
        .width('100%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 品种选择对话框
  @Builder
  BreedPickerDialog() {
    if (this.showBreedPicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showBreedPicker = false;
          })

        Column() {
          Row() {
            Text('选择品种')
              .fontSize(18)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Blank()

            Button() {
              Text('×')
                .fontSize(28)
                .fontColor(AppColors.TEXT_TERTIARY)
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.showBreedPicker = false;
            })
          }
          .width('100%')
          .margin({ bottom: 20 })

          // 标签切换
          Row({ space: 32 }) {
            Text('猫咪')
              .fontSize(16)
              .fontColor(this.breedTab === 0 ? AppColors.PRIMARY_COLOR : AppColors.TEXT_TERTIARY)
              .fontWeight(this.breedTab === 0 ? FontWeight.Bold : FontWeight.Normal)
              .onClick(() => {
                this.breedTab = 0;
              })

            Text('狗狗')
              .fontSize(16)
              .fontColor(this.breedTab === 1 ? AppColors.PRIMARY_COLOR : AppColors.TEXT_TERTIARY)
              .fontWeight(this.breedTab === 1 ? FontWeight.Bold : FontWeight.Normal)
              .onClick(() => {
                this.breedTab = 1;
              })
          }
          .width('100%')
          .margin({ bottom: 20 })

          if (this.breedTab === 0) {
            Column() {
              Text('热门品种')
                .fontSize(14)
                .fontColor(AppColors.TEXT_TERTIARY)
                .width('100%')
                .margin({ bottom: 12 })

              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                ForEach(catBreeds, (breedItem: string, index: number) => {
                  Column() {
                    Column() {
                      Image($r('app.media.' + catAvatars[index].file))
                        .width(72)
                        .height(72)
                        .objectFit(ImageFit.Cover)
                        .borderRadius(36)
                    }
                    .width(72)
                    .height(72)
                    .borderRadius(36)
                    .border({ width: 2, color: this.breed === breedItem ? AppColors.PRIMARY_COLOR : Color.Transparent })

                    Text(breedItem)
                      .fontSize(13)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .margin({ top: 8 })
                  }
                  .onClick(() => {
                    this.breed = breedItem;
                    this.breedTab = 0;
                    this.showBreedPicker = false;
                  })
                })
              }
              .width('100%')
            }
            .width('100%')
          } else {
            Column() {
              Text('热门品种')
                .fontSize(14)
                .fontColor(AppColors.TEXT_TERTIARY)
                .width('100%')
                .margin({ bottom: 12 })

              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                ForEach(dogBreeds, (breedItem: string, index: number) => {
                  Column() {
                    Column() {
                      Image($r('app.media.' + dogAvatars[index].file))
                        .width(72)
                        .height(72)
                        .objectFit(ImageFit.Cover)
                        .borderRadius(36)
                    }
                    .width(72)
                    .height(72)
                    .borderRadius(36)
                    .border({ width: 2, color: this.breed === breedItem ? AppColors.PRIMARY_COLOR : Color.Transparent })

                    Text(breedItem)
                      .fontSize(13)
                      .fontColor(AppColors.TEXT_PRIMARY)
                      .margin({ top: 8 })
                  }
                  .onClick(() => {
                    this.breed = breedItem;
                    this.breedTab = 1;
                    this.showBreedPicker = false;
                  })
                })
              }
              .width('100%')
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 日期选择对话框 - 使用真正的滚动选择器
  @Builder
  DatePickerDialog() {
    if (this.showDatePicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showDatePicker = false;
          })

        Column() {
          Row() {
            Text('选择日期')
              .fontSize(18)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Blank()

            Button() {
              Text('×')
                .fontSize(28)
                .fontColor(AppColors.TEXT_TERTIARY)
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.showDatePicker = false;
            })
          }
          .width('100%')
          .margin({ bottom: 24 })
          
          // 三列滚动选择器
          Row() {
            Column() {
              TextPicker({ range: this.years, selected: this.yearIndex })
                .selectedTextStyle({ color: AppColors.PRIMARY_COLOR })
                .disappearTextStyle({ color: AppColors.TEXT_TERTIARY })
                .onChange((value: string | string[], index: number | number[]) => {
                  if (typeof value === 'string' && typeof index === 'number') {
                    this.yearIndex = index;
                    this.selectedYear = parseInt(value);
                    this.updateDays();
                    this.checkDate();
                  }
                })
            }
            .layoutWeight(1)

            Column() {
              TextPicker({ range: this.months, selected: this.monthIndex })
                .selectedTextStyle({ color: AppColors.PRIMARY_COLOR })
                .disappearTextStyle({ color: AppColors.TEXT_TERTIARY })
                .onChange((value: string | string[], index: number | number[]) => {
                  if (typeof value === 'string' && typeof index === 'number') {
                    this.monthIndex = index;
                    this.selectedMonth = parseInt(value);
                    this.updateDays();
                    this.checkDate();
                  }
                })
            }
            .layoutWeight(1)

            Column() {
              TextPicker({ range: this.days, selected: this.dayIndex })
                .selectedTextStyle({ color: AppColors.PRIMARY_COLOR })
                .disappearTextStyle({ color: AppColors.TEXT_TERTIARY })
                .onChange((value: string | string[], index: number | number[]) => {
                  if (typeof value === 'string' && typeof index === 'number') {
                    this.dayIndex = index;
                    this.selectedDay = parseInt(value);
                    this.checkDate();
                  }
                })
            }
            .layoutWeight(1)
          }
          .width('100%')
          .height(200)

          Button() {
            Text('确认')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(AppColors.PRIMARY_COLOR)
          .margin({ top: 24 })
          .onClick(() => {
            this.selectedYear = parseInt(this.years[this.yearIndex]);
            this.selectedMonth = this.monthIndex + 1;
            this.selectedDay = this.dayIndex + 1;
            this.birthDateSet = true;
            this.showDatePicker = false;
          })
        }
        .width('100%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 性别选择对话框 - 使用真正的滚动选择器
  @Builder
  GenderPickerDialog() {
    if (this.showGenderPicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showGenderPicker = false;
          })

        Column() {
          Row() {
            Text('宠物性别')
              .fontSize(18)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Blank()

            Button() {
              Text('×')
                .fontSize(28)
                .fontColor(AppColors.TEXT_TERTIARY)
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.showGenderPicker = false;
            })
          }
          .width('100%')
          .margin({ bottom: 24 })

          // 滚动选择器
          TextPicker({ range: genderOptions, selected: this.tempGenderIndex })
            .selectedTextStyle({ color: AppColors.PRIMARY_COLOR })
            .disappearTextStyle({ color: AppColors.TEXT_TERTIARY })
            .onChange((value: string | string[], index: number | number[]) => {
              if (typeof index === 'number') {
                this.tempGenderIndex = index;
              }
            })
            .height(200)

          Button() {
            Text('确认')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(AppColors.PRIMARY_COLOR)
          .margin({ top: 24 })
          .onClick(() => {
            this.gender = this.tempGenderIndex === 0 ? Gender.MALE : Gender.FEMALE;
            this.showGenderPicker = false;
          })
        }
        .width('100%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 绝育选择对话框 - 使用真正的滚动选择器
  @Builder
  NeuteredPickerDialog() {
    if (this.showNeuteredPicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showNeuteredPicker = false;
          })

        Column() {
          Row() {
            Text('是否绝育')
              .fontSize(18)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Blank()

            Button() {
              Text('×')
                .fontSize(28)
                .fontColor(AppColors.TEXT_TERTIARY)
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.showNeuteredPicker = false;
            })
          }
          .width('100%')
          .margin({ bottom: 24 })

          // 滚动选择器
          TextPicker({ range: neuteredOptions, selected: this.tempNeuteredIndex })
            .selectedTextStyle({ color: AppColors.PRIMARY_COLOR })
            .disappearTextStyle({ color: AppColors.TEXT_TERTIARY })
            .onChange((value: string | string[], index: number | number[]) => {
              if (typeof index === 'number') {
                this.tempNeuteredIndex = index;
              }
            })
            .height(200)

          Button() {
            Text('确认')
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(AppColors.PRIMARY_COLOR)
          .margin({ top: 24 })
          .onClick(() => {
            this.isNeutered = this.tempNeuteredIndex === 0 ? false : true;
            this.showNeuteredPicker = false;
          })
        }
        .width('100%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  // 体重选择对话框 - 自定义刻度选择器
  @Builder
  WeightPickerDialog() {
    if (this.showWeightPicker) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showWeightPicker = false;
          })

        Column() {
          Row() {
            Text('宠物体重')
              .fontSize(18)
              .fontColor(AppColors.TEXT_PRIMARY)
              .fontWeight(FontWeight.Bold)

            Blank()

            Button() {
              Text('×')
                .fontSize(28)
                .fontColor(AppColors.TEXT_TERTIARY)
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.showWeightPicker = false;
            })
          }
          .width('100%')
          .margin({ bottom: 24 })

          // 显示当前体重
          Text(`${this.weightValue.toFixed(1)}KG`)
            .fontSize(64)
            .fontColor(Color.Black)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 40 })

          // 体重选择器 - 上下滚动
          Row() {
            Column() {
              Text('宠物体重 (kg)')
                .fontSize(14)
                .fontColor(AppColors.TEXT_SECONDARY)
            }
            .width('35%')
            .alignItems(HorizontalAlign.Start)

            TextPicker({
              range: this.generateWeightOptions(),
              selected: this.getWeightIndex(this.weightValue)
            })
              .selectedTextStyle({ color: AppColors.TEXT_PRIMARY })
              .disappearTextStyle({ color: AppColors.TEXT_TERTIARY })
              .onChange((value: string | string[], index: number | number[]) => {
                if (typeof index === 'number') {
                  this.weightValue = (index * 0.5) + 0.5;
                }
              })
              .height(100)
              .layoutWeight(1)
          }
          .width('100%')
          .height(100)
          .padding({ left: 18, right: 18 })
          .backgroundColor(AppColors.CARD_BG)
          .borderRadius(18)
          .margin({ bottom: 32 })

          Button() {
            Text('确认')
              .fontSize(18)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .height(56)
          .borderRadius(28)
          .backgroundColor(AppColors.PRIMARY_COLOR)
          .onClick(() => {
            this.weight = this.weightValue;
            this.showWeightPicker = false;
          })
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 24, bottom: 32 })
        .backgroundColor(Color.White)
        .borderRadius(20)
        .margin({ left: 20, right: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  generateWeightOptions(): string[] {
    const options: string[] = [];
    for (let i = 0.5; i <= 50; i += 0.5) {
      options.push(`${i.toFixed(1)}`);
    }
    return options;
  }

  getWeightIndex(weight: number): number {
    return Math.max(0, Math.min(99, Math.round((weight - 0.5) / 0.5)));
  }
}
