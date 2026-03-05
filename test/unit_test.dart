

import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:demo/provider/user_provider.dart'; // import your logic

void main() {
  group('UserNotifier login', () {
    late FakeFirebaseFirestore fakeFirestore;
    late MockFirebaseAuth mockAuth;
    late UserNotifier userNotifier;

    const testUid = 'uid-123';
    const testEmail = 'test@example.com';
    const testPassword = 'password123';
    const testName = 'Test User';

    setUp(() {
      fakeFirestore = FakeFirebaseFirestore();
      final mockUser = MockUser(uid: testUid, email: testEmail);
      mockAuth = MockFirebaseAuth(mockUser: mockUser, signedIn: false);

      userNotifier = UserNotifier(
        auth: mockAuth,
        firestore: fakeFirestore,
      );
    });

    test('Initial state is empty', () {
      expect(userNotifier.state.id, '');
      expect(userNotifier.state.user.name, '');
      expect(userNotifier.state.user.email, '');
      expect(userNotifier.state.user.profilePic, '');
    });

    test('Successful login updates state', () async {
      // Prepare fake Firestore data
      await fakeFirestore.collection('users').doc(testUid).set({
        'name': testName,
        'email': testEmail,
        'profilePic': '',
      });

      // Call login
      await userNotifier.login(email: testEmail, password: testPassword);

      // Verify state
      expect(userNotifier.state.id, testUid);
      expect(userNotifier.state.user.name, testName);
      expect(userNotifier.state.user.email, testEmail);
      expect(userNotifier.state.user.profilePic, '');
    });

    test('Login fails if Firestore user does not exist', () async {
      await expectLater(
        userNotifier.login(email: testEmail, password: testPassword),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('User profile data not found in Firestore'),
          ),
        ),
      );
    });
  });
}