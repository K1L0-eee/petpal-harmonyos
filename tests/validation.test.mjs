import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { loadEtsModule } from './_ets_loader.mjs';

const { ValidationUtils } = loadEtsModule('entry/src/main/ets/common/ValidationUtils.ets');

describe('ValidationUtils - Equivalence Partitioning & Boundary Analysis', () => {
  describe('validatePhone', () => {
    const cases = [
      ['empty string', '', false, '请输入手机号'],
      ['10 digits (min-1)', '1380013800', false, '请输入正确的手机号'],
      ['11 digits valid 13x', '13800138000', true, ''],
      ['11 digits valid 19x', '19912345678', true, ''],
      ['12 digits (max+1)', '138001380001', false, '请输入正确的手机号'],
      ['invalid prefix 12x', '12800138000', false, '请输入正确的手机号'],
      ['invalid prefix 20x', '20800138000', false, '请输入正确的手机号'],
      ['contains non-digit', '1380013800a', false, '请输入正确的手机号'],
      ['contains spaces', '138 0013 8000', false, '请输入正确的手机号'],
    ];

    for (const [label, input, expectedValid, expectedMsg] of cases) {
      it(`phone [${label}]`, () => {
        const res = ValidationUtils.validatePhone(input);
        assert.equal(res.valid, expectedValid);
        assert.equal(res.message, expectedMsg);
      });
    }
  });

  describe('validatePassword', () => {
    const cases = [
      ['empty string', '', false, '请输入密码'],
      ['spaces only', '      ', false, '密码至少需要6位'],
      ['5 chars (min-1)', 'a1234', false, '密码至少需要6位'],
      ['6 chars boundary (valid)', 'a12345', true, ''],
      ['20 chars boundary (valid)', 'abcdefghij1234567890', true, ''],
      ['21 chars (max+1)', 'abcdefghij12345678901', false, '密码不能超过20位'],
      ['digits only', '12345678', false, '密码需要包含字母和数字'],
      ['letters only', 'abcdefgh', false, '密码需要包含字母和数字'],
      ['valid with leading/trailing spaces', '  abc123  ', true, ''],
      ['special chars + letter + digit', 'Pet@2026!', true, ''],
    ];

    for (const [label, input, expectedValid, expectedMsg] of cases) {
      it(`password [${label}]`, () => {
        const res = ValidationUtils.validatePassword(input);
        assert.equal(res.valid, expectedValid);
        assert.equal(res.message, expectedMsg);
      });
    }
  });

  describe('validateConfirmPassword', () => {
    const cases = [
      ['empty confirm', 'abc123', '', false, '请再次输入密码'],
      ['mismatch', 'abc123', 'abc124', false, '两次密码输入不一致'],
      ['case mismatch', 'Abc123', 'abc123', false, '两次密码输入不一致'],
      ['exact match', 'abc123', 'abc123', true, ''],
    ];

    for (const [label, pwd, confirm, expectedValid, expectedMsg] of cases) {
      it(`confirm [${label}]`, () => {
        const res = ValidationUtils.validateConfirmPassword(pwd, confirm);
        assert.equal(res.valid, expectedValid);
        assert.equal(res.message, expectedMsg);
      });
    }
  });

  describe('validateName', () => {
    const cases = [
      ['empty string', '', false, '请输入昵称'],
      ['spaces only', '   ', false, '请输入昵称'],
      ['1 char min boundary', '橘', true, ''],
      ['Chinese nickname', '橘猫小橘', true, ''],
      ['20 chars max boundary', '12345678901234567890', true, ''],
      ['21 chars (max+1)', '123456789012345678901', false, '昵称不能超过20个字符'],
    ];

    for (const [label, input, expectedValid, expectedMsg] of cases) {
      it(`name [${label}]`, () => {
        const res = ValidationUtils.validateName(input);
        assert.equal(res.valid, expectedValid);
        assert.equal(res.message, expectedMsg);
      });
    }
  });

  describe('validateEmail', () => {
    const cases = [
      ['empty (optional field)', '', true, ''],
      ['valid standard email', 'petpal@example.com', true, ''],
      ['valid subdomain email', 'user.name@mail.sbs.edu.cn', true, ''],
      ['missing @ symbol', 'petpal.example.com', false, '请输入正确的邮箱'],
      ['missing domain', 'petpal@', false, '请输入正确的邮箱'],
      ['contains whitespace', 'pet pal@example.com', false, '请输入正确的邮箱'],
      ['missing TLD dot', 'petpal@localhost', false, '请输入正确的邮箱'],
    ];

    for (const [label, input, expectedValid, expectedMsg] of cases) {
      it(`email [${label}]`, () => {
        const res = ValidationUtils.validateEmail(input);
        assert.equal(res.valid, expectedValid);
        assert.equal(res.message, expectedMsg);
      });
    }
  });
});
