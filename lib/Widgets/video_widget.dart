import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

class Video_widget extends StatefulWidget {
  final String videoUrl;
  final bool isMedia;
  const Video_widget({super.key, this.isMedia = false, required this.videoUrl});

  @override
  State<Video_widget> createState() => _Video_widgetState();
}

class _Video_widgetState extends State<Video_widget> {
  late final player = Player();
  late final controller = VideoController(player);

  @override
  void initState() {
    super.initState();
    player.open(play: false, Media(widget.videoUrl));
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Video(
      controller: controller,
      height: MediaQuery.of(context).size.height / 4,
      fit: BoxFit.cover,
      controls: widget.isMedia ? null : AdaptiveVideoControls,
    );
  }
}
