


import 'package:demo/login_screen.dart';
import 'package:demo/provider/user_provider.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TestUserNotifier extends UserNotifier {
  TestUserNotifier({
    required FirebaseAuth auth,
    required FakeFirebaseFirestore firestore,
  }) : super(auth: auth, firestore: firestore);

  bool loginCalled = false;
  String? lastEmail;
  String? lastPassword;

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {
    loginCalled = true;
    lastEmail = email;
    lastPassword = password;

    // Throw to keep the test on LoginScreen and avoid navigation into Home,
    // while still proving that pressing the button calls provider.login().
    throw FirebaseAuthException(code: 'wrong-password', message: 'Invalid password');
  }
}

void main() {
  group('Login button widget test', () {
    late FakeFirebaseFirestore fakeFirestore;
    late MockFirebaseAuth mockAuth;
    late TestUserNotifier testNotifier;

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      mockAuth = MockFirebaseAuth(signedIn: false);
      testNotifier = TestUserNotifier(auth: mockAuth, firestore: fakeFirestore);
    });

    testWidgets('tapping Login with empty fields shows validators', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProvider.overrideWith((ref) => testNotifier),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      // Tap the real Login button
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();

      expect(find.text('Enter email'), findsOneWidget);
      expect(find.text('Enter password'), findsOneWidget);
      expect(testNotifier.loginCalled, isFalse);
    });

    testWidgets('tapping Login with valid input calls provider login', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProvider.overrideWith((ref) => testNotifier),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'test@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'password123',
      );

      // Tap the real Login button
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();

      expect(testNotifier.loginCalled, isTrue);
      expect(testNotifier.lastEmail, 'test@example.com');
      expect(testNotifier.lastPassword, 'password123');
    });
  });
}