export interface ValidationResult {
  valid: boolean;
  message: string;
}

export class ValidationUtils {
  static validatePhone(phone: string): ValidationResult {
    if (!phone || phone.length === 0) {
      return { valid: false, message: '请输入手机号' };
    }
    const phoneRegex = /^1[3-9]\d{9}$/;
    if (!phoneRegex.test(phone)) {
      return { valid: false, message: '请输入正确的手机号' };
    }
    return { valid: true, message: '' };
  }

  static validatePassword(password: string): ValidationResult {
    if (!password || password.length === 0) {
      return { valid: false, message: '请输入密码' };
    }
    const trimmedPassword = password.trim();
    if (trimmedPassword.length < 6) {
      return { valid: false, message: '密码至少需要6位' };
    }
    if (trimmedPassword.length > 20) {
      return { valid: false, message: '密码不能超过20位' };
    }
    const hasLetter = /[a-zA-Z]/.test(trimmedPassword);
    const hasNumber = /[0-9]/.test(trimmedPassword);
    if (!hasLetter || !hasNumber) {
      return { valid: false, message: '密码需要包含字母和数字' };
    }
    return { valid: true, message: '' };
  }

  static validateConfirmPassword(password: string, confirmPassword: string): ValidationResult {
    if (!confirmPassword || confirmPassword.length === 0) {
      return { valid: false, message: '请再次输入密码' };
    }
    if (password !== confirmPassword) {
      return { valid: false, message: '两次密码输入不一致' };
    }
    return { valid: true, message: '' };
  }

  static validateName(name: string): ValidationResult {
    if (!name || name.trim().length === 0) {
      return { valid: false, message: '请输入昵称' };
    }
    if (name.length > 20) {
      return { valid: false, message: '昵称不能超过20个字符' };
    }
    return { valid: true, message: '' };
  }

  static validateEmail(email: string): ValidationResult {
    if (!email || email.length === 0) {
      return { valid: true, message: '' };
    }
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return { valid: false, message: '请输入正确的邮箱' };
    }
    return { valid: true, message: '' };
  }
}
