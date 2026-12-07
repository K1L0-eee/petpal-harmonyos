export enum HealthRecordType {
  VACCINATION = 0,
  CHECKUP = 1,
  TREATMENT = 2,
  MEDICATION = 3,
  DIET = 4,
  EXERCISE = 5,
  OTHER = 6
}

export function getHealthRecordTypeDisplayName(type: HealthRecordType): string {
  switch (type) {
    case HealthRecordType.VACCINATION:
      return '疫苗接种';
    case HealthRecordType.CHECKUP:
      return '体检';
    case HealthRecordType.TREATMENT:
      return '治疗';
    case HealthRecordType.MEDICATION:
      return '用药';
    case HealthRecordType.DIET:
      return '饮食';
    case HealthRecordType.EXERCISE:
      return '运动';
    default:
      return '其他';
  }
}

export class HealthRecord {
  id: number = 0;
  petId: string = '';
  petName: string = '';
  title: string = '';
  description: string = '';
  date: number = 0;
  type: HealthRecordType = HealthRecordType.OTHER;
  veterinarian: string | null = null;
  cost: number | null = null;
  nextReminderDate: number | null = null;

  constructor() {
  }
}
