import 'dart:async';
import 'package:flutter/material.dart';
import '../state/app_state.dart';

class DistanceScreen extends StatefulWidget {
  final AppState state;
  const DistanceScreen({super.key, required this.state});

  @override
  State<DistanceScreen> createState() => _DistanceScreenState();
}

class _DistanceScreenState extends State<DistanceScreen> {
  Timer? _timer;
  bool _running = false;
  int _elapsedSeconds = 0;
  int _startSteps = 0;

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      _startSteps = widget.state.stepsToday;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsedSeconds++);
      });
      setState(() => _running = true);
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _elapsedSeconds = 0;
      _startSteps = widget.state.stepsToday;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionSteps = (widget.state.stepsToday - _startSteps).clamp(0, 100000);
    final sessionMeters = sessionSteps * widget.state.profile.strideMeters;
    final sessionKm = sessionMeters / 1000.0;
    final paceMinPerKm =
        sessionKm > 0.05 ? (_elapsedSeconds / 60.0) / sessionKm : 0.0;
    final min = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final sec = (_elapsedSeconds % 60).toString().padLeft(2, '0');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Daily Activity & Cardio',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        const SizedBox(height: 2),
        Text(
          'Estimated stride: ${widget.state.profile.strideMeters.toStringAsFixed(2)} m (based on profile height)',
          style: const TextStyle(fontSize: 12, color: Colors.white54),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1320),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              const Text(
                'ESTIMATED DISTANCE',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.2,
                  color: Color(0xFF38BDF8),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '~${widget.state.todayDistanceKm.toStringAsFixed(2)} km',
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF00E676),
                ),
              ),
              Text(
                '${widget.state.stepsToday} steps today',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat('Time', '$min:$sec'),
                  _Stat('Session', '${sessionMeters.round()} m'),
                  _Stat(
                    'Pace',
                    paceMinPerKm > 0 ? '${paceMinPerKm.toStringAsFixed(1)} min/km' : '--',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676),
                      foregroundColor: Colors.black,
                    ),
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running ? 'Pause' : 'Start Session'),
                    onPressed: _toggleTimer,
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(onPressed: _reset, child: const Text('Reset')),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('+500 steps'),
                    onPressed: () => widget.state.addManualSteps(500),
                  ),
                  ActionChip(
                    label: const Text('+1,000 steps'),
                    onPressed: () => widget.state.addManualSteps(1000),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Distance and pace are estimates calculated from stride length (not GPS).',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: Colors.white38),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Color(0xFF38BDF8),
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white54)),
      ],
    );
  }
}
