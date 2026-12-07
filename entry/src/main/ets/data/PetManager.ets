import { preferences } from '@kit.ArkData';
import { Pet } from './Pet';
import { common } from '@kit.AbilityKit';

const PREFS_NAME = 'PetPalPrefs';
const KEY_PETS = 'pets';

interface PetData {
  id: string;
  name: string;
  type: number;
  breed: string;
  age: number;
  weight: number;
  gender: number;
  birthDate: number;
  avatarUrl: string;
  avatarFile: string;
  notes: string;
  isNeutered: boolean | null;
}

export class PetManager {
  private static instance: PetManager | null = null;
  private prefs: preferences.Preferences | null = null;
  private pets: Pet[] = [];

  static init(context: common.Context): void {
    if (PetManager.instance === null) {
      PetManager.instance = new PetManager();
      PetManager.instance.initPrefs(context);
    }
  }

  static getInstance(): PetManager {
    if (PetManager.instance === null) {
      throw new Error('PetManager not initialized');
    }
    return PetManager.instance;
  }

  private async initPrefs(context: common.Context): Promise<void> {
    try {
      const prefsResult = await preferences.getPreferences(context, PREFS_NAME);
      this.prefs = prefsResult as preferences.Preferences;
      await this.loadPets();
      console.info('PetManager: Preferences initialized');
    } catch (err) {
      console.error('PetManager: Failed to init preferences:', JSON.stringify(err));
    }
  }

  private async loadPets(): Promise<void> {
    if (!this.prefs) return;
    try {
      const petsJson = await this.prefs.get(KEY_PETS, '[]') as string;
      const parsedData = JSON.parse(petsJson) as PetData[];
      // 将普通对象转换为Pet实例
      this.pets = parsedData.map((data: PetData) => {
        const pet = new Pet();
        pet.id = data.id || '';
        pet.name = data.name || '';
        pet.type = data.type !== undefined ? data.type : 0;
        pet.breed = data.breed || '';
        pet.age = data.age || 0;
        pet.weight = data.weight || 0;
        pet.gender = data.gender !== undefined ? data.gender : 2;
        pet.birthDate = data.birthDate || 0;
        pet.avatarUrl = data.avatarUrl || '';
        pet.avatarFile = data.avatarFile || '';
        pet.notes = data.notes || '';
        pet.isNeutered = data.isNeutered !== undefined ? data.isNeutered : null;
        return pet;
      });
    } catch (err) {
      console.error('PetManager: Failed to load pets:', JSON.stringify(err));
      this.pets = [];
    }
  }

  private async savePets(): Promise<void> {
    if (!this.prefs) return;
    try {
      const petsJson = JSON.stringify(this.pets);
      await this.prefs.put(KEY_PETS, petsJson);
      await this.prefs.flush();
    } catch (err) {
      console.error('PetManager: Failed to save pets:', JSON.stringify(err));
    }
  }

  async getPets(): Promise<Pet[]> {
    await this.loadPets();
    return [...this.pets];
  }

  async addPet(pet: Pet): Promise<Pet> {
    this.pets.push(pet);
    await this.savePets();
    return pet;
  }

  async updatePet(pet: Pet): Promise<Pet> {
    const index = this.pets.findIndex(p => p.id === pet.id);
    if (index !== -1) {
      this.pets[index] = pet;
      await this.savePets();
    }
    return pet;
  }

  async deletePet(petId: string): Promise<void> {
    this.pets = this.pets.filter(p => p.id !== petId);
    await this.savePets();
  }

  async getPetById(petId: string): Promise<Pet | null> {
    await this.loadPets();
    return this.pets.find(p => p.id === petId) || null;
  }
}
