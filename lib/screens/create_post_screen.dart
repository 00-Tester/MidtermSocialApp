// Create post - pick image/video, choose Story or Profile, upload
// =============================================================================

import 'dart:io';
import 'dart:typed_data';
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../app_session.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _auth = AuthService();
  final _store = FirestoreService();
  final _picker = ImagePicker();
  XFile? _selectedFile;
  Uint8List? _webPreviewBytes;
  bool _isVideo = false;
  final _captionController = TextEditingController();
  bool _postToStory = false;
  bool _uploading = false;

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final x = await _picker.pickImage(source: ImageSource.gallery);
    if (x != null) {
      final bytes = kIsWeb ? await x.readAsBytes() : null;
      setState(() {
        _selectedFile = x;
        _webPreviewBytes = bytes;
        _isVideo = false;
      });
    }
  }

  Future<void> _pickVideo() async {
    final x = await _picker.pickVideo(source: ImageSource.gallery);
    if (x != null) {
      setState(() {
        _selectedFile = x;
        _webPreviewBytes = null;
        _isVideo = true;
      });
    }
  }

  Future<void> _upload() async {
    final uid = _auth.currentFirebaseUser?.uid;
    if (uid == null || _selectedFile == null) return;
    setState(() => _uploading = true);
    try {
      final ext = _selectedFile!.name.split('.').last.toLowerCase();
      final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.$ext';
      final url = kIsWeb
          ? await _store.uploadBytes(
              await _selectedFile!.readAsBytes(),
              path,
              contentType: _contentTypeFor(ext, _isVideo),
            ).timeout(const Duration(seconds: 30))
          : await _store.uploadFile(File(_selectedFile!.path), path).timeout(const Duration(seconds: 30));
      if (_postToStory) {
        await _store
            .addStory(authorId: uid, mediaUrl: url, isVideo: _isVideo)
            .timeout(const Duration(seconds: 15));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to your story')));
      } else {
        await _store
            .addPost(
              authorId: uid,
              caption: _captionController.text.trim(),
              imageUrl: _isVideo ? null : url,
              videoUrl: _isVideo ? url : null,
            )
            .timeout(const Duration(seconds: 15));
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Posted')));
      }
      if (mounted) {
        setState(() {
          _selectedFile = null;
          _webPreviewBytes = null;
          _captionController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        final msg = _friendlyUploadError(e);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) {
        setState(() => _uploading = false);
      }
    }
  }

  String? _contentTypeFor(String ext, bool isVideo) {
    if (isVideo) {
      if (ext == 'mp4') return 'video/mp4';
      if (ext == 'webm') return 'video/webm';
      if (ext == 'mov') return 'video/quicktime';
      return null;
    }
    if (ext == 'jpg' || ext == 'jpeg') return 'image/jpeg';
    if (ext == 'png') return 'image/png';
    if (ext == 'gif') return 'image/gif';
    if (ext == 'webp') return 'image/webp';
    return null;
  }

  String _friendlyUploadError(Object error) {
    if (error is TimeoutException) {
      return 'Upload timed out. Your network may be slow or unstable. Please try again.';
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Upload blocked by Firebase Storage rules (permission denied).';
        case 'unauthenticated':
          return 'Your login session expired. Please log in again.';
        case 'unauthorized':
          return 'You are not allowed to upload this file.';
        case 'canceled':
          return 'Upload was canceled.';
        case 'quota-exceeded':
          return 'Firebase Storage quota exceeded. Try again later.';
        case 'object-not-found':
          return 'Storage path not found. Please retry.';
        case 'retry-limit-exceeded':
          return 'Upload retried too many times. Check your internet and try again.';
        case 'network-request-failed':
          return 'Network request failed during upload. Check your connection.';
        default:
          return error.message ?? 'Firebase error (${error.code}).';
      }
    }
    return error.toString();
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<AppSession>();
    if (session.offlineMode) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('New post', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
          centerTitle: true,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Text(
              'Sign in with Firebase to post photos and stories. Offline mode uses sample posts only.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.4, color: Colors.grey.shade700),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('New post', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20)),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_selectedFile != null) ...[
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
              ),
              clipBehavior: Clip.antiAlias,
              child: _isVideo
                  ? Center(child: Icon(Icons.videocam, size: 64, color: Colors.grey.shade600))
                  : kIsWeb
                      ? (_webPreviewBytes != null
                          ? Image.memory(_webPreviewBytes!, fit: BoxFit.cover)
                          : Center(child: Icon(Icons.photo, size: 64, color: Colors.grey.shade600)))
                      : Image.file(File(_selectedFile!.path), fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            ToggleButtons(
              isSelected: <bool>[!_postToStory, _postToStory],
              onPressed: (idx) => setState(() => _postToStory = idx == 1),
              borderRadius: BorderRadius.circular(14),
              selectedColor: Colors.white,
              fillColor: Colors.black87,
              color: Colors.black87,
              constraints: const BoxConstraints(minWidth: 140),
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Profile'),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('Story'),
                ),
              ],
            ),
            if (!_postToStory) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _captionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Caption',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: const Color(0xFFF3F3F3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _uploading ? null : _upload,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: _uploading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Post'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _uploading
                  ? null
                  : () => setState(() {
                        _selectedFile = null;
                        _webPreviewBytes = null;
                      }),
              child: const Text('Remove'),
            ),
          ] else ...[
            const SizedBox(height: 32),
            Text('Choose photo or video', style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Photo'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
                const SizedBox(width: 16),
                FilledButton.tonalIcon(
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.videocam),
                  label: const Text('Video'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
