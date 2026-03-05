


// user_model.dart
// used to convert data between Firestore and Dart objects;
import 'dart:convert';

class FirebaseUser {
  final String email;
  final String name;
  final String profilePic;
  
  FirebaseUser({
    required this.email,
    required this.name,
    required this.profilePic,

  });
  FirebaseUser copyWith({
    String? email,
    String? name,
    String? profilePic,

  }) {
      return FirebaseUser(
      email: email ?? this.email,
      name: name ?? this.name,
      profilePic: profilePic ?? this.profilePic,
      );
      
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'email': email,
      'name': name,
      'profilePic': profilePic,
      
    };
  }

  factory FirebaseUser.fromMap(Map<String, dynamic> map) {
    return FirebaseUser(
      email: map['email']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      profilePic: map['profilePic']?.toString() ?? '',
    
    );
  }

  String toJson() => json.encode(toMap());

  factory FirebaseUser.fromJson(String source) => FirebaseUser.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'FirebaseUser( email: $email,name: $name, profilePic: $profilePic)';

  @override
  bool operator ==(covariant FirebaseUser other) {
    if (identical(this, other)) return true;
  
    return 
      other.email == email &&
      other.name == name &&
      other.profilePic == profilePic ;
      
  }

  @override
  int get hashCode => email.hashCode ^ name.hashCode ^ profilePic.hashCode ;
}


