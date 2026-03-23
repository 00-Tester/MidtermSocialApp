// VIDEO POST - Shows a video with a play/pause button
// =============================================================================

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPostWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPostWidget({super.key, required this.videoUrl});

  @override
  State<VideoPostWidget> createState() => _VideoPostWidgetState();
}

class _VideoPostWidgetState extends State<VideoPostWidget> {
  late VideoPlayerController _controller;

  // When this widget appears on screen, load the video from the URL
  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl))
      ..initialize().then((_) {
        setState(() {}); // Video is ready - update the screen
      });
  }

  // When the user scrolls away and this widget goes off screen, stop the video
  // (Otherwise the video would keep playing and use memory in the background)
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9, // Wide rectangle shape
      child: Stack(
        alignment: Alignment.center,
        children: [
          // If video is ready, show it. Otherwise show a loading spinner
          if (_controller.value.isInitialized)
            VideoPlayer(_controller)
          else
            Container(
              color: Colors.black12,
              child: const Center(child: CircularProgressIndicator()),
            ),
          // Big play/pause button in the middle
          Center(
            child: IconButton(
              iconSize: 64,
              icon: Icon(
                _controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              onPressed: () {
                setState(() {
                  if (_controller.value.isPlaying) {
                    _controller.pause();
                  } else {
                    _controller.play();
                  }
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
