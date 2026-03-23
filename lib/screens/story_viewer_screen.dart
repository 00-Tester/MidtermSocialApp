// Story viewer - full screen story (no timer; tap to advance)
// =============================================================================

import 'package:flutter/material.dart';

class StoryViewerScreen extends StatefulWidget {
  final Map<String, dynamic> story;

  const StoryViewerScreen({super.key, required this.story});

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen> {
  int _index = 0;

  List<Map<String, dynamic>> get _items {
    final list = widget.story['items'];
    if (list is List) return List<Map<String, dynamic>>.from(list.map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}));
    return [];
  }

  @override
  Widget build(BuildContext context) {
    final username = widget.story['username'] as String? ?? '';
    final items = _items;
    if (items.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
          title: Text(username, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ),
        body: const Center(child: Text('No story content', style: TextStyle(color: Colors.white54))),
      );
    }
    final item = items[_index];
    final mediaUrl = item['mediaUrl'] as String? ?? '';
    final isVideo = item['isVideo'] as bool? ?? false;
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          if (_index < items.length - 1) {
            setState(() => _index++);
          } else {
            Navigator.of(context).pop();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (mediaUrl.isNotEmpty)
              isVideo
                  ? const Center(child: Icon(Icons.videocam, size: 80, color: Colors.white54))
                  : Image.network(mediaUrl, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.white54, size: 64))),
            SafeArea(
              child: Column(
                children: [
                  AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.of(context).pop()),
                    title: Text(username, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  ),
                  if (items.length > 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: List.generate(items.length, (i) {
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              height: 2,
                              decoration: BoxDecoration(
                                color: i <= _index ? Colors.white : Colors.white24,
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
