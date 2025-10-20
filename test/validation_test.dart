import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_testing_lab/utils/validation.dart';

void main() {
  group('Email Validation', () {
    test('Valid emails should pass', () {
      expect(ValidationHelper.isValidEmail('test@example.com'), true);
      expect(ValidationHelper.isValidEmail('user.name@mail.co'), true);
    });

    test('Invalid emails should fail', () {
      expect(ValidationHelper.isValidEmail('a@'), false);
      expect(ValidationHelper.isValidEmail('@b.com'), false);
      expect(ValidationHelper.isValidEmail('plainaddress'), false);
    });
  });

  group('Password Validation', () {
    test('Valid passwords should pass', () {
      expect(ValidationHelper.isValidPassword('Aa1@abcd'), true);
      expect(ValidationHelper.isValidPassword('StrongP@ssw0rd'), true);
    });

    test('Weak passwords should fail', () {
      expect(ValidationHelper.isValidPassword('abc'), false);
      expect(ValidationHelper.isValidPassword('abcdefgh'), false);
      expect(ValidationHelper.isValidPassword('ABCDEFGH1'), false);
    });
  });
}
