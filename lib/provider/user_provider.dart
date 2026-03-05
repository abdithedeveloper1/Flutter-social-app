
// user_provider.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final userProvider = StateNotifierProvider<UserNotifier, LocalUser>((ref) {
  return UserNotifier();
}
);

class LocalUser {
  final String id;
  final FirebaseUser user;

  LocalUser({
    required this.id,
    required this.user,
  });

  LocalUser copyWith({
    String? id, 
    FirebaseUser? user}) {
    return LocalUser(
      id: id ?? this.id,
      user: user ?? this.user,
    );
  }

}

class UserNotifier extends StateNotifier<LocalUser> {
  UserNotifier({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage,
        super(
          LocalUser(
            id: "",
            user: FirebaseUser(
              email: "",
              name: "",
              profilePic: "",
            ),
          ),
        );

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage? _storage;
  
    Future<void> signUp({
    required String email,
    required String name,
    required String password,
    }) async {

    // 1️⃣ Create user with Firebase Auth
    UserCredential cred =
      await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if(!mounted) return;
    String uid = cred.user!.uid;
    
    // 2️⃣ Create user model
    FirebaseUser newUser = FirebaseUser(
      email: email,
      name: name,
      profilePic:"",
    );

    // 3️⃣ Save user in Firestore
    await _firestore
        .collection("users")
        .doc(uid)
        .set(newUser.toMap());
        if(!mounted) return;

    // 4️⃣ Save user in Riverpod state or local state
    state = LocalUser(id: uid, user: newUser);
  }


  //  update name method to update the user's name in both Firestore and local state
  Future<void> updateName(String name) async {
    try {
      // 1️⃣ Update name in Firestore
      await _firestore
             .collection("users")
             .doc(state.id)
             .update({
             "name": name,
            });
      // 2️⃣ Update local state
      state = LocalUser(id: state.id, 
                        user: FirebaseUser(
                        email: state.user.email, 
                         name: name,
                         profilePic: state.user.profilePic
                        )
                        );
         } catch (e) {
         print("Error updating name: $e");
        }
     
       }

  void logout() {
    state = LocalUser(
      id: "", 
      user: FirebaseUser(email: "", name: "", profilePic: "")
      );
  }

Future<void> updateProfilePicture(File image) async {
  if (state.id.isEmpty) {
    throw Exception('login with your account to update profile picture');
  }
  try {
    final storage = _storage ?? FirebaseStorage.instance;
    Reference ref =storage
                   .ref().child("users")
                   .child(state.id)
                   .child('profile.jpg');
    TaskSnapshot snapshot = await ref.putFile(image);
    String profileUrl = await snapshot.ref.getDownloadURL();

    // 4️⃣ Update Firestore
    await _firestore.collection("users").doc(state.id).update({
      "profilePic": profileUrl,
    });
    if(!mounted) return;

    // 5️⃣ Update local state
    state = state.copyWith(
      user: FirebaseUser(email: state.user.email, 
                         name: state.user.name,
                          profilePic: profileUrl
                          )
    );
  } catch (e) {
    print("Error updating profile picture: $e");
    await _firestore.collection("users").doc(state.id).update({
      "profilePic": "",
    });
      if(!mounted) return;

    // 5️⃣ Update local state
    state = state.copyWith(
      user: state.user.copyWith(profilePic: ""),

    );
  } 
  
}

  Future<void> login({
    required String email,
    required String password,
  }) async {

    // 1️⃣ Login with Firebase Auth
    UserCredential cred =
      await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if(!mounted) return;

    String uid = cred.user!.uid;

    // 2️⃣ Get user data from Firestore
    DocumentSnapshot doc =
        await _firestore.collection("users").doc(uid).get();
    if (!doc.exists || doc.data() == null) {
      throw Exception('User profile data not found in Firestore');
    }

    FirebaseUser user =
        FirebaseUser.fromMap(doc.data() as Map<String, dynamic>);

    // 3️⃣ Save in state
    state = LocalUser(id: uid, user: user);
  }




  
  Future<void> loadUserByUid(String uid) async {
    DocumentSnapshot doc =
        await _firestore.collection("users").doc(uid).get();

    if (!doc.exists) return;

    FirebaseUser user =
        FirebaseUser.fromMap(doc.data() as Map<String, dynamic>);

    state = LocalUser(id: uid, user: user);
  }
}



 