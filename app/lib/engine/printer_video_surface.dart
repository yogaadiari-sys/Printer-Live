import 'package:flutter/widgets.dart';

/// One native surface uses the Activity-owned ExoPlayer instance.
class PrinterVideoSurface extends StatelessWidget {
  const PrinterVideoSurface({super.key});

  @override
  Widget build(BuildContext context) =>
      const AndroidView(viewType: 'pfp_printer/video_surface');
}
