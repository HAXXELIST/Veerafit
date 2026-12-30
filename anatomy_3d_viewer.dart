import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// True 360-degree Interactive 3D Human Anatomy Viewer powered by
/// Google <model-viewer> + real CC BY 4.0 open-anatomy-3d GLB mesh
/// (BodyParts3D / HuBMAP / MakeHuman — zero generated images, zero watermarks).
class Anatomy3DViewer extends StatefulWidget {
  final List<String> selectedMuscles;
  final ValueChanged<String> onMuscleTap;
  final double zoom;
  final double? targetYaw;
  final int cameraTrigger;

  const Anatomy3DViewer({
    super.key,
    required this.selectedMuscles,
    required this.onMuscleTap,
    this.zoom = 1.0,
    this.targetYaw,
    this.cameraTrigger = 0,
  });

  @override
  State<Anatomy3DViewer> createState() => _Anatomy3DViewerState();
}

class _Anatomy3DViewerState extends State<Anatomy3DViewer> {
  static const String _modelUrl =
      'https://cdn.jsdelivr.net/npm/open-anatomy-3d@0.1.0/models/anatomy-male.glb';

  late final WebViewController _ctrl;
  bool _ready = false;

  String get _viewerHtml => '''
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no" />
<script type="module" src="https://cdn.jsdelivr.net/npm/@google/model-viewer@4.0.0/dist/model-viewer.min.js"></script>
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: 100%; height: 100%; overflow: hidden;
    background: radial-gradient(circle at 50% 42%, #112035 0%, #070C16 58%, #05080F 100%);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
  }
  model-viewer {
    width: 100%; height: 100%;
    background-color: transparent;
    --poster-color: transparent;
  }
  .credit {
    position: fixed; right: 10px; bottom: 6px;
    font-size: 9px; color: rgba(148,163,184,0.65);
    pointer-events: none;
  }
  .ring {
    position: fixed; left: 50%; bottom: 20px;
    width: 180px; height: 28px;
    transform: translateX(-50%);
    border-radius: 50%;
    border: 1.5px solid rgba(0,230,118,0.28);
    box-shadow: 0 0 26px rgba(0,230,118,0.16);
    pointer-events: none;
  }
  .status {
    position: fixed; top: 10px; left: 10px;
    font-size: 10px; font-weight: 700; color: #38BDF8;
    background: rgba(5,8,15,0.75);
    border: 1px solid rgba(56,189,248,0.35);
    padding: 4px 10px; border-radius: 999px;
    pointer-events: none;
  }
</style>
</head>
<body>
  <div class="ring"></div>
  <model-viewer
    id="mv"
    src="$_modelUrl"
    alt="Interactive 3D Human Anatomy"
    camera-controls
    touch-action="pan-y"
    auto-rotate
    auto-rotate-delay="1200"
    rotation-per-second="18deg"
    shadow-intensity="1.1"
    exposure="1.15"
    environment-image="neutral"
    camera-orbit="0deg 78deg 2.8m"
    min-camera-orbit="auto auto 1.2m"
    max-camera-orbit="auto auto 5.0m">
  </model-viewer>
  <div class="status" id="st">Loading 3D Body...</div>
  <div class="credit">3D: open-anatomy-3d / BodyParts3D (CC BY 4.0)</div>
  <script>
    const mv = document.getElementById('mv');
    const st = document.getElementById('st');
    mv.addEventListener('load', () => {
      st.textContent = '3D LIVE • Drag 360°';
      st.style.color = '#00E676';
      st.style.borderColor = 'rgba(0,230,118,0.45)';
    });
    mv.addEventListener('error', () => {
      st.textContent = 'Check internet to load 3D mesh';
      st.style.color = '#FCA5A5';
    });
    window.setOrbitDeg = (deg) => {
      mv.autoRotate = false;
      mv.cameraOrbit = deg + 'deg 78deg 2.8m';
    };
    window.setZoom = (z) => {
      const dist = Math.max(1.2, Math.min(4.8, 2.8 / z));
      const parts = mv.getCameraOrbit();
      const deg = (parts.theta * 180 / Math.PI).toFixed(1);
      const phi = (parts.phi * 180 / Math.PI).toFixed(1);
      mv.cameraOrbit = deg + 'deg ' + phi + 'deg ' + dist.toFixed(2) + 'm';
    };
    window.toggleSpin = () => {
      mv.autoRotate = !mv.autoRotate;
    };
  </script>
</body>
</html>
''';

  @override
  void initState() {
    super.initState();
    _ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF05080F))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => _ready = true);
          },
        ),
      )
      ..loadHtmlString(_viewerHtml, baseUrl: 'https://com.veerafit.app/');
  }

  @override
  void didUpdateWidget(covariant Anatomy3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready) return;
    if (widget.cameraTrigger != oldWidget.cameraTrigger &&
        widget.targetYaw != null) {
      final deg = (widget.targetYaw! * 180 / math.pi).round();
      _ctrl.runJavaScript('window.setOrbitDeg && window.setOrbitDeg($deg);');
    }
    if ((widget.zoom - oldWidget.zoom).abs() > 0.01) {
      _ctrl.runJavaScript(
        'window.setZoom && window.setZoom(${widget.zoom.toStringAsFixed(2)});',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 420,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF05080F),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          WebViewWidget(controller: _ctrl),
          Positioned(
            top: 10,
            right: 12,
            child: InkWell(
              onTap: () {
                if (_ready) {
                  _ctrl.runJavaScript('window.toggleSpin && window.toggleSpin();');
                }
              },
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xBF05080F),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: const Color(0xFF00E676).withValues(alpha: 0.45),
                  ),
                ),
                child: const Text(
                  '↻ Spin',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF00E676),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
