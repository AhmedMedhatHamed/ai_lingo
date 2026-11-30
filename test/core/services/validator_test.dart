import 'package:ai_lingo/core/services/validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.name', () {
    test('returns error for null, empty, or spaces only', () {
      expect(Validators.name(null), 'Full name is required');
      expect(Validators.name(''), 'Full name is required');
      expect(Validators.name('   '), 'Full name is required');
    });

    test('returns error when shorter than 3 characters', () {
      expect(Validators.name('Al'), 'Name must be at least 3 characters');
      expect(Validators.name(' Al '), 'Name must be at least 3 characters');
    });

    test('returns null for a valid name', () {
      expect(Validators.name('Ahmed'), isNull);
      expect(Validators.name('Ali'), isNull);
    });
  });

  group('Validators.email', () {
    test('returns error for null, empty, or spaces only', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('   '), 'Email is required');
    });

    test('returns error for invalid emails', () {
      const invalid = [
        'plainaddress',
        'missing-at.com',
        '@no-user.com',
        'user@',
        'user@domain',
        'user@domain.c',
        'user name@domain.com',
      ];
      for (final email in invalid) {
        expect(Validators.email(email), 'Enter a valid email address',
            reason: email);
      }
    });

    test('returns null for valid emails', () {
      const valid = [
        'test@example.com',
        'first.last@example.com',
        'user-name@sub.example.co',
        'user_1@example.org',
      ];
      for (final email in valid) {
        expect(Validators.email(email), isNull, reason: email);
      }
    });

    test('trims surrounding spaces', () {
      expect(Validators.email('  test@example.com  '), isNull);
    });
  });

  group('Validators.password', () {
    test('returns error for null or empty', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password(''), 'Password is required');
    });

    test('returns error when shorter than 8 characters', () {
      expect(Validators.password('1234567'),
          'Password must be at least 8 characters');
    });

    test('returns null for 8 or more characters', () {
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('a much longer password'), isNull);
    });
  });

  group('Validators.phone', () {
    test('returns error for null, empty, or spaces only', () {
      expect(Validators.phone(null), 'Phone number is required');
      expect(Validators.phone(''), 'Phone number is required');
      expect(Validators.phone('  '), 'Phone number is required');
    });

    test('returns error for invalid Egyptian numbers', () {
      const invalid = [
        '0133333333', // too short
        '01333333333', // 013 is not a valid prefix
        '0103605915', // 10 digits
        '010360591500', // 12 digits
        '+201036059150', // international format not accepted
        '1036059150',
        '01a36059150',
      ];
      for (final phone in invalid) {
        expect(Validators.phone(phone), 'Enter a valid Egyptian phone number',
            reason: phone);
      }
    });

    test('returns null for valid Egyptian numbers', () {
      const valid = [
        '01036059150',
        '01123169695',
        '01234567890',
        '01512345678',
      ];
      for (final phone in valid) {
        expect(Validators.phone(phone), isNull, reason: phone);
      }
    });

    test('trims surrounding spaces', () {
      expect(Validators.phone(' 01036059150 '), isNull);
    });
  });
}
