export enum PetType {
  DOG = 0,
  CAT = 1,
  BIRD = 2,
  RABBIT = 3,
  HAMSTER = 4,
  OTHER = 5
}

export function getPetTypeDisplayName(type: PetType): string {
  switch (type) {
    case PetType.DOG:
      return '狗狗';
    case PetType.CAT:
      return '猫咪';
    case PetType.BIRD:
      return '鸟类';
    case PetType.RABBIT:
      return '兔子';
    case PetType.HAMSTER:
      return '仓鼠';
    default:
      return '其他';
  }
}

export enum Gender {
  MALE = 0,
  FEMALE = 1,
  UNKNOWN = 2
}

export function getGenderDisplayName(gender: Gender): string {
  switch (gender) {
    case Gender.MALE:
      return '弟弟';
    case Gender.FEMALE:
      return '妹妹';
    default:
      return '未设置';
  }
}

export class Pet {
  id: string = '';
  name: string = '';
  type: PetType = PetType.DOG;
  breed: string = '';
  age: number = 0;
  weight: number = 0;
  gender: Gender = Gender.UNKNOWN;
  birthDate: number = 0;
  avatarUrl: string = '';
  avatarFile: string = '';
  notes: string = '';
  isNeutered: boolean | null = null;

  constructor() {
  }

  get calculatedAge(): string {
    if (this.birthDate > 0) {
      const birthDateObj = new Date(this.birthDate);
      const today = new Date();
      let age = today.getFullYear() - birthDateObj.getFullYear();
      const monthDiff = today.getMonth() - birthDateObj.getMonth();
      if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthDateObj.getDate())) {
        age--;
      }
      return age.toString();
    }
    if (this.age > 0) {
      return this.age.toString();
    }
    return '未设置';
  }
}
