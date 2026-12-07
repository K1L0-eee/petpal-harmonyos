import { AppColors } from '../ui/theme/Color';
import { RouterManager, PageUrls } from '../common/Router';
import { AppState } from '../common/AppState';

@Entry
@Component
struct Index {
  @State isLoaded: boolean = false;

  async aboutToAppear() {
    await AppState.init();
    setTimeout(() => {
      this.isLoaded = true;
      if (AppState.isLoggedIn) {
        RouterManager.replace(PageUrls.MAIN);
      } else {
        RouterManager.replace(PageUrls.LOGIN);
      }
    }, 500);
  }

  build() {
    Column() {
      if (!this.isLoaded) {
        Column() {
          Text('PetPal')
            .fontSize(48)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.PRIMARY_COLOR)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(AppColors.WHITE)
      }
    }
    .width('100%')
    .height('100%')
  }
}
