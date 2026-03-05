
// tweet_model.dart
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

class Tweet {
  final String id;
  final String uid;
  final String name;
  final String profilePic;
  final String tweet;
  final Timestamp postTime;

  Tweet({
    this.id = '',
    required this.uid,
    required this.name,
    required this.profilePic,
    required this.tweet,
    required this.postTime,
  });

  /// Copy with updated fields
  Tweet copyWith({
    String? id,
    String? uid,
    String? name,
    String? profilePic,
    String? tweet,
    Timestamp? postTime,
  }) {
    return Tweet(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      profilePic: profilePic ?? this.profilePic,
      tweet: tweet ?? this.tweet,
      postTime: postTime ?? this.postTime,
    );
  }

  /// Dart → Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'profilePic': profilePic,
      'tweet': tweet,
      'postTime': postTime, 
    };
  }

  /// Firestore → Dart
  factory Tweet.fromMap(Map<String, dynamic> map) {
    final dynamic rawPostTime = map['postTime'];

    return Tweet(
      id: map['id']?.toString() ?? '',
      uid: map['uid']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      profilePic: map['profilePic']?.toString() ?? '',
      tweet: map['tweet']?.toString() ?? '',
      postTime: rawPostTime is Timestamp ? rawPostTime : Timestamp.now(),
    );
  }

  /// Optional JSON helpers (not required for Firestore)
  String toJson() => json.encode(toMap());

  factory Tweet.fromJson(String source) =>
      Tweet.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'Tweet(id: $id, uid: $uid, name: $name, profilePic: $profilePic, tweet: $tweet, postTime: $postTime)';
  }

  @override
  bool operator ==(covariant Tweet other) {
    if (identical(this, other)) return true;

    return other.id == id &&
      other.uid == uid &&
        other.name == name &&
        other.profilePic == profilePic &&
        other.tweet == tweet &&
        other.postTime == postTime;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      uid.hashCode ^
        name.hashCode ^
        profilePic.hashCode ^
        tweet.hashCode ^
        postTime.hashCode;
  }
}
