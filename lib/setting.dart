

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'package:demo/provider/user_provider.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final currentUser = ref.read(userProvider);
    _nameController.text = currentUser.user.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _getInitial(String name) {
    if (name.trim().isEmpty) return '';
    return name.trim()[0].toUpperCase();
  }

 
  bool _isNetworkImage(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  Future<void> _updateProfileImage(LocalUser currentUser) async {
    if (currentUser.id.isEmpty) {
      _showSnackBar('Please sign in first.');
      return;
    }

    try {
      final XFile? pickedImage = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );

      if (pickedImage == null) return;

      await ref.read(userProvider.notifier).updateProfilePicture(File(pickedImage.path));

      if (!mounted) return;
      _showSnackBar('Profile photo updated.');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Image picker failed: $e');
    }
  }

  // -------------------------
  // Update name
  // -------------------------
  Future<void> _updateName() async {
    final newName = _nameController.text.trim();

    try {
      await ref.read(userProvider.notifier).updateName(newName);

      if (!mounted) return;
      Navigator.pop(context);
      _showSnackBar('Name updated successfully');
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch global user state for automatic rebuilds
    final LocalUser currentUser = ref.watch(userProvider);
    final String profilePic = currentUser.user.profilePic;
    final bool hasNetworkProfilePic = _isNetworkImage(profilePic);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // -------------------------
            // Profile Avatar
            // -------------------------
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _updateProfileImage(currentUser),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blueGrey,
                foregroundImage: hasNetworkProfilePic ? NetworkImage(profilePic) : null,
                child: hasNetworkProfilePic
                    ? null
                    : Text(
                        _getInitial(currentUser.user.name),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            // -------------------------
            // Name TextField
            // -------------------------
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Update name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // -------------------------
            // Update Button
            // -------------------------
            ElevatedButton(
              onPressed: _updateName,
              child: const Text('Update name'),
            ),
          ],
        ),
      ),
    );
  }
}