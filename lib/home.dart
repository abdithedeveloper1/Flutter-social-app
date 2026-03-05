

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// import scrollable widget to display tweets

import 'package:demo/provider/user_provider.dart';
import 'package:demo/login_screen.dart';
import 'package:demo/setting.dart';
import 'package:demo/create.dart';
import 'package:demo/models/tweet_model.dart';
import 'package:demo/provider/tweet_provider.dart';

class Home extends ConsumerWidget {
  const Home({super.key});

  // -------------------------
  // Helper: check if URL is network image
  // -------------------------
  bool _isNetworkImage(String? path) {
    if (path == null || path.trim().isEmpty) return false;
    return path.startsWith('http://') || path.startsWith('https://');
  }

  // -------------------------
  // Helper: get first capital letter
  // -------------------------
  String _getInitial(String? name) {
    if (name == null) return '';
    if (name.trim().isEmpty) return '';
    return name.trim()[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LocalUser currentUser = ref.watch(userProvider);
    final String profilePic = currentUser.user.profilePic;
    final String userName = currentUser.user.name;
    final bool hasNetworkProfilePic = _isNetworkImage(profilePic);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        bottom: PreferredSize(preferredSize: const Size.fromHeight(4),
         child: Container(
          height: 3,
          color: Colors.blueGrey[100],
        )),
        title: const Image(image: AssetImage('assets/twitter.png'
      ),
      width: 50,
      ),
        centerTitle: true,
        leading: Builder(
    builder: (context) {
      return GestureDetector(
      onTap: () => Scaffold.of(context).openDrawer(),
        child: Container(
         margin: const EdgeInsets.all(3), // <-- this is the margin
          child: CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blueGrey,
             foregroundImage:
              hasNetworkProfilePic ? NetworkImage(profilePic) : null,
               child: hasNetworkProfilePic
              ? null
              : Text(
                  _getInitial(userName),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                ),
             ),
           );
         },
       ),
      ),


      drawer: Drawer(
        child: Column(
          children: [
            const SizedBox(height: 40),

            // Profile avatar in drawer
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blueGrey,
              foregroundImage:
                  hasNetworkProfilePic ? NetworkImage(profilePic) : null,
              child: hasNetworkProfilePic
                  ? null
                  : Text(
                      _getInitial(userName),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
            const SizedBox(height: 10),

            // Name & email
            Text(userName, style: const TextStyle(fontSize: 16)),
           
            const Divider(),

            // Settings option
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SettingsPage()),
                );
              },
            ),

            // Logout option
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Sign Out"),
              onTap: () {
                FirebaseAuth.instance.signOut();
                ref.read(userProvider.notifier).logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),

      // -------------------------
      // Body: tweets stream
      // -------------------------
      body: ref.watch(tweetPostProvider).when(
            data: (List<Tweet> tweets) {
              return ListView.separated(
                  separatorBuilder: (context, index) => const Divider(
                         color: Colors.grey,
                  ),
                itemCount: tweets.length,
                itemBuilder: (context, index) {
                  final tweet = tweets[index];
                  final String tweetProfilePic = tweet.profilePic;
                  final String tweetName = tweet.name;
                  return Dismissible(
                    key: ValueKey(
                      tweet.id.isNotEmpty
                          ? tweet.id
                          : '${tweet.uid}-${tweet.postTime.millisecondsSinceEpoch}-$index',
                    ),
                    direction: DismissDirection.horizontal,
                    background: Container(
                      color: Colors.red.shade600,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    secondaryBackground: Container(
                      color: Colors.red.shade600,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) async {
                      return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete Tweet'),
                              content: const Text(
                                'Are you sure you want to delete this tweet?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(true),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                ),
                              ],
                            ),
                          ) ??
                          false;
                    },
                    onDismissed: (_) async {
                      try {
                        if (tweet.id.isEmpty) {
                          throw Exception('Tweet id missing, cannot delete.');
                        }
                        await deleteTweet(tweet.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Tweet deleted'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Delete failed: $e'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      }
                    },
                    child: ListTile(
                      leading: CircleAvatar(
                        foregroundImage: _isNetworkImage(tweetProfilePic)
                            ? NetworkImage(tweetProfilePic)
                            : null,
                        backgroundColor: Colors.blueGrey,
                        child: !_isNetworkImage(tweetProfilePic)
                            ? Text(
                                _getInitial(tweetName),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        tweetName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        tweet.tweet,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stack) => Center(
              child: Text(
                'Something went wrong: $error',
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ),

      // -------------------------
      // Floating Action Button
      // -------------------------
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateTweet()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}