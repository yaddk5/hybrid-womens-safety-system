// test/unit_test.dart
import 'package:flutter_test/flutter_test.dart';

void main() {

  // ── Auth error message mapping ─────────────────────────────────────
  group('AuthService error messages', () {
    String handleAuthError(String code) {
      switch (code) {
        case 'user-not-found': return 'No account found with this email.';
        case 'wrong-password': return 'Incorrect password. Please try again.';
        case 'email-already-in-use': return 'An account already exists with this email.';
        case 'weak-password': return 'Password must be at least 6 characters.';
        case 'invalid-credential': return 'Incorrect email or password.';
        case 'too-many-requests': return 'Too many attempts. Please try again later.';
        default: return 'Login failed. Please check your details.';
      }
    }

    test('user-not-found returns correct message', () {
      expect(handleAuthError('user-not-found'),
          'No account found with this email.');
    });

    test('wrong-password returns correct message', () {
      expect(handleAuthError('wrong-password'),
          'Incorrect password. Please try again.');
    });

    test('email-already-in-use returns correct message', () {
      expect(handleAuthError('email-already-in-use'),
          'An account already exists with this email.');
    });

    test('weak-password returns correct message', () {
      expect(handleAuthError('weak-password'),
          'Password must be at least 6 characters.');
    });

    test('unknown error code returns default message', () {
      expect(handleAuthError('some-unknown-code'),
          'Login failed. Please check your details.');
    });
  });

  // ── Hardware SOS timestamp filter ──────────────────────────────────
  group('Hardware SOS timestamp filter', () {
    bool isAlertTooOld(DateTime alertTime, {int thresholdSeconds = 60}) {
      final diff = DateTime.now().difference(alertTime);
      return diff.inSeconds > thresholdSeconds;
    }

    test('alert from 30 seconds ago is NOT too old', () {
      final recent = DateTime.now().subtract(const Duration(seconds: 30));
      expect(isAlertTooOld(recent), false);
    });

    test('alert from 2 minutes ago IS too old', () {
      final old = DateTime.now().subtract(const Duration(minutes: 2));
      expect(isAlertTooOld(old), true);
    });

    test('alert from exactly 60 seconds ago is NOT too old', () {
      final borderline = DateTime.now().subtract(const Duration(seconds: 60));
      expect(isAlertTooOld(borderline), false);
    });

    test('alert from 61 seconds ago IS too old', () {
      final justOver = DateTime.now().subtract(const Duration(seconds: 61));
      expect(isAlertTooOld(justOver), true);
    });
  });

  // ── SOS cooldown timer logic ────────────────────────────────────────
  group('SOS cooldown logic', () {
    bool isCooldownActive(int lastSosMs, int currentMs,
        {int cooldownMs = 5000}) {
      return (currentMs - lastSosMs) < cooldownMs;
    }

    test('press within 5 seconds triggers cooldown', () {
      expect(isCooldownActive(1000, 4000), true);
    });

    test('press after 5 seconds is allowed', () {
      expect(isCooldownActive(1000, 7000), false);
    });

    test('press exactly at 5 seconds is allowed', () {
      expect(isCooldownActive(1000, 6000), false);
    });
  });

  // ── Severity level mapping ──────────────────────────────────────────
  group('Severity level labels', () {
    String severityLabel(String level) {
      switch (level) {
        case 'Low': return 'Minor concern';
        case 'Medium': return 'Moderate risk';
        case 'High': return 'Serious danger';
        default: return 'Unknown';
      }
    }

    test('Low severity returns correct label', () {
      expect(severityLabel('Low'), 'Minor concern');
    });

    test('Medium severity returns correct label', () {
      expect(severityLabel('Medium'), 'Moderate risk');
    });

    test('High severity returns correct label', () {
      expect(severityLabel('High'), 'Serious danger');
    });

    test('unknown severity returns Unknown', () {
      expect(severityLabel('Critical'), 'Unknown');
    });
  });

  // ── Email validation ────────────────────────────────────────────────
  group('Email validation', () {
    bool isValidEmail(String email) {
      return email.contains('@') && email.contains('.');
    }

    test('valid email passes', () {
      expect(isValidEmail('user@example.com'), true);
    });

    test('email without @ fails', () {
      expect(isValidEmail('userexample.com'), false);
    });

    test('email without dot fails', () {
      expect(isValidEmail('user@examplecom'), false);
    });

    test('empty string fails', () {
      expect(isValidEmail(''), false);
    });
  });

  // ── Password strength validation ────────────────────────────────────
  group('Password validation', () {
    bool isValidPassword(String password) {
      return password.length >= 6;
    }

    test('password of 6 characters is valid', () {
      expect(isValidPassword('abc123'), true);
    });

    test('password of 5 characters is invalid', () {
      expect(isValidPassword('ab123'), false);
    });

    test('empty password is invalid', () {
      expect(isValidPassword(''), false);
    });

    test('long password is valid', () {
      expect(isValidPassword('securepassword123'), true);
    });
  });

  // ── NEW: FCM token validation ───────────────────────────────────────
  group('FCM token validation', () {
    bool isValidFcmToken(String? token) {
      return token != null && token.isNotEmpty && token.length > 20;
    }

    test('valid token passes', () {
      expect(isValidFcmToken('cX7F9aB3kL2mN8pQ5rT6yU1iZ8wE4rT7yU1iZ8'), true);
    });

    test('null token fails', () {
      expect(isValidFcmToken(null), false);
    });

    test('empty token fails', () {
      expect(isValidFcmToken(''), false);
    });

    test('short token fails', () {
      expect(isValidFcmToken('short'), false);
    });
  });

  // ── NEW: Emergency contact verification (UID-based) ─────────────────
  group('Emergency contact verification', () {
    bool isContact(List<Map<String, dynamic>> contacts, String currentUid) {
      return contacts.any((contact) => contact['contactId'] == currentUid);
    }

    test('current UID found in contacts list returns true', () {
      final contacts = [
        {'contactId': 'user123', 'name': 'Alice'},
        {'contactId': 'user456', 'name': 'Bob'},
      ];
      expect(isContact(contacts, 'user456'), true);
    });

    test('current UID not in contacts list returns false', () {
      final contacts = [
        {'contactId': 'user123', 'name': 'Alice'},
        {'contactId': 'user456', 'name': 'Bob'},
      ];
      expect(isContact(contacts, 'user789'), false);
    });

    test('empty contacts list returns false', () {
      expect(isContact([], 'user123'), false);
    });

    test('contact with null contactId is not matched', () {
      final contacts = [
        {'contactId': null, 'name': 'Alice'},
      ];
      expect(isContact(contacts, 'null'), false);
    });
  });

  // ── NEW: Admin role detection ───────────────────────────────────────
  group('Admin role detection', () {
    bool isAdmin(List<Map<String, dynamic>> adminUsers, String uid) {
      return adminUsers.any((doc) => doc['uid'] == uid);
    }

    test('UID found in admin list returns true', () {
      final adminUsers = [
        {'uid': 'admin123', 'email': 'admin@test.com'},
        {'uid': 'admin456', 'email': 'admin2@test.com'},
      ];
      expect(isAdmin(adminUsers, 'admin456'), true);
    });

    test('UID not in admin list returns false', () {
      final adminUsers = [
        {'uid': 'admin123', 'email': 'admin@test.com'},
      ];
      expect(isAdmin(adminUsers, 'regularUser789'), false);
    });

    test('empty admin list returns false', () {
      expect(isAdmin([], 'admin123'), false);
    });
  });
}