import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Official YouTube embedded player using youtube-nocookie.com with a proper
/// Referer identifying com.veerafit.app (no spoofed browser User-Agent),
/// plus a 1-tap "Watch on YouTube" button via url_launcher whenever embed fails.
class YoutubeEmbedPlayer extends StatefulWidget {
  final String videoId;
  final String title;

  const YoutubeEmbedPlayer({
    super.key,
    required this.videoId,
    required this.title,
  });

  @override
  State<YoutubeEmbedPlayer> createState() => _YoutubeEmbedPlayerState();
}

class _YoutubeEmbedPlayerState extends State<YoutubeEmbedPlayer> {
  late final WebViewController _controller;
  bool _hasError = false;

  Uri get _watchUri => Uri.parse('https://www.youtube.com/watch?v=${widget.videoId}');

  Uri get _embedUri => Uri.parse(
        'https://www.youtube-nocookie.com/embed/${widget.videoId}?rel=0&modestbranding=1&playsinline=1',
      );

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF05080F))
      ..setNavigationDelegate(
        NavigationDelegate(
          onWebResourceError: (_) {
            if (mounted) setState(() => _hasError = true);
          },
          onNavigationRequest: (req) {
            if (req.url.contains('youtube.com/watch') || req.url.contains('youtu.be/')) {
              _openExternal();
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        _embedUri,
        headers: const {
          'Referer': 'https://com.veerafit.app/',
        },
      );
  }

  Future<void> _openExternal() async {
    await launchUrl(_watchUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: _hasError
                ? Container(
                    color: const Color(0xFF0D1320),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.videocam_off_rounded, color: Color(0xFF38BDF8), size: 36),
                        const SizedBox(height: 8),
                        const Text(
                          'Video unavailable offline or embed restricted.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: _openExternal,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF00E676),
                            foregroundColor: Colors.black,
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Watch on YouTube'),
                        ),
                      ],
                    ),
                  )
                : WebViewWidget(controller: _controller),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _openExternal,
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              foregroundColor: const Color(0xFF38BDF8),
            ),
            icon: const Icon(Icons.open_in_new_rounded, size: 14),
            label: const Text('Watch on YouTube', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }
}
