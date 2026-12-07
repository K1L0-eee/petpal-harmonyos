import { AppColors } from '../ui/theme/Color';
import { HealthRecord, HealthRecordType } from '../data/HealthRecord';
import { MockDataRepository } from '../data/MockDataRepository';
import { ToastUtil } from '../common/ToastUtil';
import { RouterManager } from '../common/Router';

@Entry
@Component
struct HealthRecords {
  @State records: HealthRecord[] = [];

  aboutToAppear() {
    this.records = MockDataRepository.getHealthRecords();
  }

  build() {
    Column() {
      this.Header()

      if (this.records.length === 0) {
        this.EmptyState()
      } else {
        this.RecordsList()
      }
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

      Text('健康记录')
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
        ToastUtil.show('添加记录功能开发中');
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
        Text('📋')
          .fontSize(72)
      }
      .width(130)
      .height(130)
      .borderRadius(65)
      .backgroundColor(AppColors.PRIMARY_LIGHT)
      .justifyContent(FlexAlign.Center)

      Text('还没有健康记录')
        .fontSize(18)
        .fontColor(AppColors.TEXT_PRIMARY)
        .fontWeight(FontWeight.Bold)
        .margin({ top: 24 })

      Text('点击右上角添加第一条健康记录吧！')
        .fontSize(14)
        .fontColor(AppColors.TEXT_TERTIARY)
        .margin({ top: 8 })
        .textAlign(TextAlign.Center)
        .padding({ left: 40, right: 40 })
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  RecordsList() {
    Scroll() {
      Column({ space: 16 }) {
        ForEach(this.records, (record: HealthRecord, index: number) => {
          this.RecordCard(record, index)
        })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 100 })
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  @Builder
  RecordCard(record: HealthRecord, index: number) {
    Column() {
      Row() {
        Column() {
          Text(this.getTypeIcon(record.type))
            .fontSize(24)
        }
        .width(48)
        .height(48)
        .borderRadius(14)
        .backgroundColor(this.getTypeBgColor(record.type))
        .justifyContent(FlexAlign.Center)

        Column() {
          Text(record.title)
            .fontSize(15)
            .fontColor(AppColors.TEXT_PRIMARY)
            .fontWeight(FontWeight.Medium)

          Text(record.petName)
            .fontSize(13)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 14 })

        Text(this.formatDate(record.date))
          .fontSize(12)
          .fontColor(AppColors.TEXT_TERTIARY)
      }
      .width('100%')

      if (record.description) {
        Text(record.description)
          .fontSize(13)
          .fontColor(AppColors.TEXT_SECONDARY)
          .width('100%')
          .margin({ top: 12 })
      }

      if (record.veterinarian) {
        Row() {
          Text('🏥')
            .fontSize(14)
          Text(record.veterinarian)
            .fontSize(13)
            .fontColor(AppColors.TEXT_TERTIARY)
            .margin({ left: 6 })
        }
        .width('100%')
        .margin({ top: 10 })
        .padding({ top: 10 })
      }
    }
    .width('100%')
    .padding(18)
    .backgroundColor(AppColors.CARD_BG)
    .borderRadius(20)
    .shadow({ radius: 10, color: AppColors.SHADOW, offsetY: 3 })
    .onClick(() => {
      ToastUtil.show(`查看 ${record.title} 详情`);
    })
  }

  getTypeIcon(type: HealthRecordType): string {
    switch (type) {
      case HealthRecordType.CHECKUP: return '📊';
      case HealthRecordType.VACCINATION: return '💉';
      case HealthRecordType.TREATMENT: return '🩺';
      case HealthRecordType.MEDICATION: return '💊';
      default: return '📋';
    }
  }

  getTypeBgColor(type: HealthRecordType): ResourceColor {
    switch (type) {
      case HealthRecordType.CHECKUP: return '#E8F4FD';
      case HealthRecordType.VACCINATION: return '#D1FAE5';
      case HealthRecordType.TREATMENT: return '#FEF3C7';
      case HealthRecordType.MEDICATION: return '#EDE9FE';
      default: return AppColors.PRIMARY_LIGHT;
    }
  }

  formatDate(timestamp: number): string {
    if (timestamp <= 0) {
      return '';
    }
    const date = new Date(timestamp);
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }
}
