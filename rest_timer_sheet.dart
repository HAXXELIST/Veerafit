import 'dart:async';
import 'package:flutter/material.dart';

class RestTimerSheet extends StatefulWidget {
  final int initialSeconds;
  final String reason;

  const RestTimerSheet({
    super.key,
    required this.initialSeconds,
    required this.reason,
  });

  @override
  State<RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<RestTimerSheet> {
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        if (mounted) setState(() => _remaining = 0);
      } else {
        if (mounted) setState(() => _remaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _adjust(int delta) {
    setState(() {
      _remaining = (_remaining + delta).clamp(0, 600);
    });
  }

  @override
  Widget build(BuildContext context) {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF0D1320),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.reason,
            style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 13),
          ),
          const SizedBox(height: 10),
          Text(
            '$m:$s',
            style: const TextStyle(
              fontSize: 54,
              fontWeight: FontWeight.w800,
              color: Color(0xFF00E676),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => _adjust(-15),
                child: const Text('−15 s'),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: () => _adjust(15),
                child: const Text('+15 s'),
              ),
              const SizedBox(width: 10),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF00E676),
                  foregroundColor: Colors.black,
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(_remaining == 0 ? 'Done' : 'Skip'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
