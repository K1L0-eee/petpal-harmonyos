import { describe, it, expect } from '@ohos/hypium';
import { ValidationUtils } from '../main/ets/common/ValidationUtils';

export default function localUnitTest() {
  describe('ValidationUtilsUnitTest', () => {
    it('validatePhone_equivalenceAndBoundaries', 0, () => {
      expect(ValidationUtils.validatePhone('').valid).assertFalse();
      expect(ValidationUtils.validatePhone('1380013800').valid).assertFalse();
      expect(ValidationUtils.validatePhone('13800138000').valid).assertTrue();
      expect(ValidationUtils.validatePhone('19912345678').valid).assertTrue();
      expect(ValidationUtils.validatePhone('138001380001').valid).assertFalse();
      expect(ValidationUtils.validatePhone('12800138000').valid).assertFalse();
      expect(ValidationUtils.validatePhone('1380013800a').valid).assertFalse();
    });

    it('validatePassword_equivalenceAndBoundaries', 0, () => {
      expect(ValidationUtils.validatePassword('').valid).assertFalse();
      expect(ValidationUtils.validatePassword('a1234').valid).assertFalse();
      expect(ValidationUtils.validatePassword('a12345').valid).assertTrue();
      expect(ValidationUtils.validatePassword('abcdefghij1234567890').valid).assertTrue();
      expect(ValidationUtils.validatePassword('abcdefghij12345678901').valid).assertFalse();
      expect(ValidationUtils.validatePassword('12345678').valid).assertFalse();
      expect(ValidationUtils.validatePassword('abcdefgh').valid).assertFalse();
    });

    it('validateConfirmPassword_consistency', 0, () => {
      expect(ValidationUtils.validateConfirmPassword('abc123', '').valid).assertFalse();
      expect(ValidationUtils.validateConfirmPassword('abc123', 'abc124').valid).assertFalse();
      expect(ValidationUtils.validateConfirmPassword('abc123', 'abc123').valid).assertTrue();
    });

    it('validateName_boundaries', 0, () => {
      expect(ValidationUtils.validateName('').valid).assertFalse();
      expect(ValidationUtils.validateName('   ').valid).assertFalse();
      expect(ValidationUtils.validateName('橘猫小橘').valid).assertTrue();
      expect(ValidationUtils.validateName('12345678901234567890').valid).assertTrue();
      expect(ValidationUtils.validateName('123456789012345678901').valid).assertFalse();
    });

    it('validateEmail_optionalAndFormat', 0, () => {
      expect(ValidationUtils.validateEmail('').valid).assertTrue();
      expect(ValidationUtils.validateEmail('petpal@example.com').valid).assertTrue();
      expect(ValidationUtils.validateEmail('petpal.example.com').valid).assertFalse();
      expect(ValidationUtils.validateEmail('pet pal@example.com').valid).assertFalse();
    });
  });
}
