// Edit profile - change display name, username, bio
// =============================================================================

import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class EditProfileScreen extends StatefulWidget {
  final AppUser user;

  const EditProfileScreen({super.key, required this.user});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _displayNameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  final _auth = AuthService();
  final _store = FirestoreService();
  final _picker = ImagePicker();
  bool _saving = false;
  XFile? _pickedAvatar;
  Uint8List? _webAvatarBytes;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.user.displayName);
    _usernameController = TextEditingController(text: widget.user.username);
    _bioController = TextEditingController(text: widget.user.bio);
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      String? avatarUrl = widget.user.avatarUrl;
      if (_pickedAvatar != null) {
        final ext = _pickedAvatar!.name.split('.').last.toLowerCase();
        final path = '${widget.user.id}/profile_${DateTime.now().millisecondsSinceEpoch}.$ext';
        avatarUrl = kIsWeb
            ? await _store.uploadBytes(
                await _pickedAvatar!.readAsBytes(),
                path,
                contentType: _imageContentType(ext),
              )
            : await _store.uploadFile(File(_pickedAvatar!.path), path);
      }
      final updated = widget.user.copyWith(
        displayName: _displayNameController.text.trim(),
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        avatarUrl: avatarUrl,
      );
      await _auth.updateProfile(updated);
      if (mounted) {
        setState(() => _saving = false);
        Navigator.of(context).pop(updated);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save profile: $e')),
        );
      }
    }
  }

  Future<void> _pickAvatar() async {
    final x = await _picker.pickImage(source: ImageSource.gallery);
    if (x == null) return;
    final bytes = kIsWeb ? await x.readAsBytes() : null;
    if (!mounted) return;
    setState(() {
      _pickedAvatar = x;
      _webAvatarBytes = bytes;
    });
  }

  String? _imageContentType(String ext) {
    if (ext == 'jpg' || ext == 'jpeg') return 'image/jpeg';
    if (ext == 'png') return 'image/png';
    if (ext == 'gif') return 'image/gif';
    if (ext == 'webp') return 'image/webp';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Edit profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        centerTitle: true,
        leading: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Done'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: Colors.grey.shade300,
                  child: _pickedAvatar != null
                      ? ClipOval(
                          child: kIsWeb
                              ? (_webAvatarBytes != null
                                  ? Image.memory(_webAvatarBytes!, width: 96, height: 96, fit: BoxFit.cover)
                                  : Icon(Icons.person, size: 48, color: Colors.grey.shade600))
                              : Image.file(
                                  File(_pickedAvatar!.path),
                                  width: 96,
                                  height: 96,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(Icons.person, size: 48, color: Colors.grey.shade600),
                                ),
                        )
                      : widget.user.avatarUrl != null
                          ? ClipOval(
                              child: Image.network(widget.user.avatarUrl!, width: 96, height: 96, fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Icon(Icons.person, size: 48, color: Colors.grey.shade600)),
                            )
                          : Icon(Icons.person, size: 48, color: Colors.grey.shade600),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _saving ? null : _pickAvatar,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Icon(Icons.camera_alt, size: 20, color: Colors.grey.shade700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _displayNameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Color(0xFFFAFAFA),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Color(0xFFFAFAFA),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _bioController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Bio',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
              filled: true,
              fillColor: Color(0xFFFAFAFA),
            ),
          ),
        ],
      ),
    );
  }
}
