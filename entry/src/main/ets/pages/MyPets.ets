import { AppColors } from '../ui/theme/Color';
import { Pet, PetType, Gender, getPetTypeDisplayName, getGenderDisplayName } from '../data/Pet';
import { PetManager } from '../data/PetManager';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager, PageUrls, PetEditParams } from '../common/Router';

@Entry
@Component
struct MyPets {
  @State pets: Pet[] = [];
  @State showAddDialog: boolean = false;
  @State showDeleteDialog: boolean = false;
  @State deletingPetId: string = '';

  aboutToAppear() {
    this.loadPets();
  }

  onPageShow() {
    this.loadPets();
  }

  async loadPets() {
    try {
      const petManager = PetManager.getInstance();
      this.pets = await petManager.getPets();
    } catch (error) {
      console.error('Failed to load pets:', JSON.stringify(error));
      this.pets = [];
    }
  }

  async deletePet(petId: string) {
    try {
      const petManager = PetManager.getInstance();
      await petManager.deletePet(petId);
      await this.loadPets();
      ToastUtil.show('删除成功');
    } catch (error) {
      ToastUtil.show('删除失败，请稍后重试');
    } finally {
      this.showDeleteDialog = false;
    }
  }

  build() {
    Column() {
      this.Header()

      if (this.pets.length === 0) {
        this.EmptyState()
      } else {
        this.PetsList()
      }

      this.DeleteDialog()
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

      Text('我的宠物')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Button() {
        Text('+')
          .fontSize(28)
          .fontColor(AppColors.PRIMARY_COLOR)
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        RouterManager.push(PageUrls.ADD_PET);
      })
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 12 })
    .backgroundColor(AppColors.CARD_BG)
  }

  @Builder
  EmptyState() {
    Column() {
      Column() {
        Text('🐾')
          .fontSize(80)
      }
      .width(140)
      .height(140)
      .borderRadius(70)
      .backgroundColor(AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Text('还没有宠物')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24 })

      Text('点击右上角添加你的第一个毛孩子吧！')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
        .padding({ left: 40, right: 40 })

      Button() {
        Text('添加宠物')
          .fontSize(15)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Medium)
      }
      .margin({ top: 32 })
      .padding({ left: 32, right: 32, top: 12, bottom: 12 })
      .borderRadius(24)
      .backgroundColor(AppColors.PRIMARY_COLOR)
      .onClick(() => {
        RouterManager.push(PageUrls.ADD_PET);
      })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  PetsList() {
    Scroll() {
      Column({ space: 16 }) {
        ForEach(this.pets, (pet: Pet, index: number) => {
          this.PetCard(pet, index)
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 100 })
      .alignItems(HorizontalAlign.Start)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }

  @Builder
  PetCard(pet: Pet, index: number) {
    Row() {
      Column() {
        if (pet.avatarUrl) {
          Image(pet.avatarUrl)
            .width(72)
            .height(72)
            .objectFit(ImageFit.Cover)
        } else if (pet.avatarFile) {
          Image($r('app.media.' + pet.avatarFile))
            .width(72)
            .height(72)
            .objectFit(ImageFit.Cover)
        } else {
          Text(this.getPetEmoji(pet.type))
            .fontSize(36)
        }
      }
      .width(72)
      .height(72)
      .borderRadius(20)
      .backgroundColor((pet.avatarUrl || pet.avatarFile) ? Color.Transparent : AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Column() {
        Text(pet.name)
          .fontSize(16)
          .fontColor(AppColors.TEXT_PRIMARY)
          .fontWeight(FontWeight.Medium)

        Text(`${getPetTypeDisplayName(pet.type)} · ${getGenderDisplayName(pet.gender)} · ${pet.calculatedAge === '未设置' ? pet.calculatedAge : pet.calculatedAge + '岁'}`)
          .fontSize(13)
          .fontColor(AppColors.TEXT_TERTIARY)
          .margin({ top: 4 })

        if (pet.breed) {
          Text(pet.breed)
            .fontSize(12)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ top: 2 })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 16 })

      Button() {
        Text('删除')
          .fontSize(14)
          .fontColor('#F56C6C')
      }
      .width(64)
      .height(36)
      .borderRadius(18)
      .backgroundColor('#FFF0F0')
      .onClick(() => {
        this.deletingPetId = pet.id;
        this.showDeleteDialog = true;
      })
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      const params: PetEditParams = { petId: pet.id };
      RouterManager.push(PageUrls.ADD_PET, params);
    })
  }

  @Builder
  DeleteDialog() {
    if (this.showDeleteDialog) {
      Column() {
        Blank()
          .backgroundColor('rgba(0, 0, 0, 0.5)')
          .onClick(() => {
            this.showDeleteDialog = false;
          })

        Column() {
          Text('确定要删除这个宠物吗？')
            .fontSize(18)
            .fontColor(AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 32 })

          Row({ space: 12 }) {
            Button() {
              Text('取消')
                .fontSize(16)
                .fontColor(AppColors.TEXT_PRIMARY)
                .fontWeight(FontWeight.Medium)
            }
            .layoutWeight(1)
            .height(56)
            .borderRadius(28)
            .backgroundColor(AppColors.BG_SECONDARY)
            .onClick(() => {
              this.showDeleteDialog = false;
            })

            Button() {
              Text('删除')
                .fontSize(16)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Medium)
            }
            .layoutWeight(1)
            .height(56)
            .borderRadius(28)
            .backgroundColor('#F56C6C')
            .onClick(() => {
              this.deletePet(this.deletingPetId);
            })
          }
          .width('100%')
        }
        .width('100%')
        .padding(24)
        .backgroundColor(Color.White)
        .borderRadius({ topLeft: 20, topRight: 20 })
        .margin({ left: 20, right: 20 })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(999)
    }
  }

  getPetEmoji(type: PetType): string {
    switch (type) {
      case PetType.DOG: return '🐕';
      case PetType.CAT: return '🐱';
      case PetType.BIRD: return '🦜';
      case PetType.RABBIT: return '🐰';
      case PetType.HAMSTER: return '🐹';
      default: return '🐾';
    }
  }
}
