import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:video_player/video_player.dart';
import '../controllers/player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/player_osd_overlay.dart';

class VideoStagePage extends StatefulWidget {
  const VideoStagePage({super.key, required this.label});
  final String label;
  @override
  State<VideoStagePage> createState() => _VideoStageState();
}
