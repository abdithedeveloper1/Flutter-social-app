
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:demo/provider/tweet_provider.dart';

class CreateTweet extends ConsumerStatefulWidget {
  const CreateTweet({super.key});

  @override
  ConsumerState<CreateTweet> createState() => _CreateTweetState();
}

class _CreateTweetState extends ConsumerState<CreateTweet> {
  final TextEditingController _tweetController = TextEditingController();

  @override
  void dispose() {
    _tweetController.dispose();
    super.dispose();
  }

  // -------------------------
  // Post tweet and close screen
  // -------------------------
  void _postTweet() {
    final text = _tweetController.text.trim();
    if (text.isEmpty) return; // optional: prevent empty tweet

    ref.read(tweetProvider).postTweet(text);
    _tweetController.clear();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post your idea'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0), // added padding for consistency
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _tweetController,
                maxLines: 5,
                maxLength: 280,
                decoration: const InputDecoration(
                  hintText: 'Post your idea or thought here.....',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
               // full-width button
                child: ElevatedButton(
                  onPressed: _postTweet,
                  child: const Text('Post',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}