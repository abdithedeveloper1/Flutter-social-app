
// tweet_provider.dart;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:demo/models/tweet_model.dart';
import 'package:demo/provider/user_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// define StreamProvider to listen to tweets collection in Firestore 
//and map it to a list of Tweet objects
final tweetPostProvider = StreamProvider.autoDispose<List<Tweet>>((ref) {
  return FirebaseFirestore.instance
      .collection('tweets')
      .orderBy('postTime', descending: true)
      .snapshots()
      .map((event){
      List<Tweet> tweets = [];
      for(int i=0; i<event.docs.length; i++){
         tweets.add(Tweet.fromMap({...event.docs[i].data(), 'id': event.docs[i].id}));
        }
      return tweets;
      },);
});

// define delete tweet method
Future<void> deleteTweet(String tweetId) async {
  await FirebaseFirestore.instance.collection('tweets')
                          .doc(tweetId).delete();
}

final tweetProvider = Provider<TweetApi>((ref) {
  return TweetApi(ref);
}
);

class TweetApi{
  TweetApi(this.ref);
  final Ref ref;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> postTweet(String tweet) async {
    LocalUser currentUser = ref.read(userProvider);
     try {
      final newTweet = Tweet(
        uid: currentUser.id,
        name: currentUser.user.name,
        profilePic: currentUser.user.profilePic,
        tweet: tweet,
        postTime: Timestamp.now(),
      );

      await _firestore.collection('tweets').add(newTweet.toMap());
    } catch (e) {
      print('Error posting tweet: $e');
    }
    
  }
}


