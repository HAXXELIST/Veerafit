import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/exercise.dart';
import '../state/app_state.dart';
import '../widgets/anatomy_3d_viewer.dart';
import '../widgets/youtube_embed_player.dart';
import '../widgets/rest_timer_sheet.dart';

class AnatomyStudioScreen extends StatefulWidget {
  final AppState state;
  const AnatomyStudioScreen({super.key, required this.state});

  @override
  State<AnatomyStudioScreen> createState() => _AnatomyStudioScreenState();
}

class _AnatomyStudioScreenState extends State<AnatomyStudioScreen> {
  double _zoom = 1.0;
  double _targetYaw = 0.22;
  int _cameraTrigger = 0;
  bool _matchAll = false; // false = OR, true = AND
  String _searchQuery = '';
  final List<String> _selected = []; // up to 2 muscles

  static const _allMuscles = [
    'Chest', 'Back', 'Lats', 'Mid Back', 'Lower Back', 'Traps',
    'Shoulders', 'Biceps', 'Triceps', 'Forearms',
    'Abs', 'Obliques', 'Glutes', 'Quads', 'Hamstrings', 'Adductors', 'Calves',
  ];

  void _setCamera(double yaw) {
    setState(() {
      _targetYaw = yaw;
      _cameraTrigger++;
    });
  }

  void _toggleMuscle(String m) {
    setState(() {
      if (_selected.contains(m)) {
        _selected.remove(m);
      } else if (_selected.length < 2) {
        _selected.add(m);
      } else {
        _selected.removeAt(0);
        _selected.add(m);
      }
    });
  }

  void _openVideoModal(Exercise ex) {
    final setsCtrl = TextEditingController(text: '3');
    final repsCtrl = TextEditingController(text: '10');
    final weightCtrl = TextEditingController(text: '10');
    int rpe = 8;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D1320),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final sets = int.tryParse(setsCtrl.text) ?? 3;
          final reps = int.tryParse(repsCtrl.text) ?? 10;
          final weight = double.tryParse(weightCtrl.text) ?? 0;
          final oneRm = WorkoutLog.calculateEpley1RM(weight, reps);
          final volume = WorkoutLog.calculateVolume(sets, reps, weight);

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(18, 16, 18, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                Text(ex.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    ...ex.primaryList.map((m) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00E676).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF00E676), width: 0.8),
                          ),
                          child: Text(m, style: const TextStyle(fontSize: 10, color: Color(0xFF00E676), fontWeight: FontWeight.w700)),
                        )),
                    ...ex.secondaryMuscles.map((m) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(m, style: const TextStyle(fontSize: 10, color: Colors.white70)),
                        )),
                  ],
                ),
                const SizedBox(height: 12),
                if (ex.youtubeId != null && ex.youtubeId!.isNotEmpty) ...[
                  YoutubeEmbedPlayer(videoId: ex.youtubeId!, title: ex.name),
                  const SizedBox(height: 6),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF05080F),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF38BDF8), size: 36),
                        const SizedBox(height: 6),
                        const Text(
                          'Instant YouTube form demo (Zero API needed)',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF38BDF8),
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () {
                            final q = Uri.encodeComponent('how to do ${ex.name} proper form');
                            launchUrl(
                              Uri.parse('https://www.youtube.com/results?search_query=$q'),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: const Text('Watch Form Demo on YouTube', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                ...ex.steps.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text('• $s', style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.35)),
                    )),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: setsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Sets'),
                        onChanged: (_) => setSheet(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: repsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Reps'),
                        onChanged: (_) => setSheet(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Weight kg'),
                        onChanged: (_) => setSheet(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'RPE: $rpe/10  •  Epley 1RM: ${oneRm.toStringAsFixed(1)} kg  •  Volume: ${volume.toStringAsFixed(0)} kg',
                  style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.w700, fontSize: 12),
                ),
                Slider(
                  value: rpe.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (v) => setSheet(() => rpe = v.round()),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676),
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () async {
                      final isPr = await widget.state.logWorkout(
                        exercise: ex,
                        sets: sets,
                        reps: reps,
                        weightKg: weight,
                        rpe: rpe,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (!mounted) return;
                      if (isPr) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF00E676),
                            content: Text(
                              'NEW PR! ${ex.name} — ${oneRm.toStringAsFixed(1)} kg',
                              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
                            ),
                          ),
                        );
                      }
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (_) => RestTimerSheet(
                          initialSeconds: rpe >= 9 ? 150 : 90,
                          reason: rpe >= 9
                              ? 'RPE $rpe • Extended 2m 30s rest'
                              : 'Standard 90 s rest',
                        ),
                      );
                    },
                    child: const Text('Log Set & Start Rest Timer', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selSet = _selected.toSet();
    final q = _searchQuery.trim().toLowerCase();

    final matching = widget.state.allExercises.where((ex) {
      if (q.isNotEmpty &&
          !ex.name.toLowerCase().contains(q) &&
          !ex.allMuscles.any((m) => m.toLowerCase().contains(q))) {
        return false;
      }
      if (selSet.isEmpty) return true;
      if (selSet.length == 1) {
        return ex.isPrimaryFor(selSet.first);
      }
      return _matchAll ? ex.matchesAll(selSet) : ex.matchesAny(selSet);
    }).toList();

    matching.sort((a, b) => b.relevanceScore(selSet).compareTo(a.relevanceScore(selSet)));

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset('assets/images/app_logo.png', width: 34, height: 34),
                ),
                const SizedBox(width: 9),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Veera Fit 3D Studio',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text('360° interactive muscle body • Select up to 2',
                        style: TextStyle(fontSize: 10, color: Colors.white54)),
                  ],
                ),
              ],
            ),
            if (_selected.length == 2)
              TextButton(
                onPressed: () => setState(() => _matchAll = !_matchAll),
                child: Text(
                  _matchAll ? 'Match: AND' : 'Match: OR',
                  style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF05080F),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white12),
          ),
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            children: [
              Anatomy3DViewer(
                selectedMuscles: List.of(_selected),
                onMuscleTap: _toggleMuscle,
                zoom: _zoom,
                targetYaw: _targetYaw,
                cameraTrigger: _cameraTrigger,
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  OutlinedButton(onPressed: () => _setCamera(0.0), child: const Text('Front')),
                  OutlinedButton(onPressed: () => _setCamera(math.pi / 2), child: const Text('Side')),
                  OutlinedButton(onPressed: () => _setCamera(math.pi), child: const Text('Back')),
                  IconButton(
                    tooltip: 'Zoom in',
                    onPressed: () => setState(() => _zoom = (_zoom + 0.2).clamp(0.8, 2.0)),
                    icon: const Icon(Icons.zoom_in_rounded, color: Color(0xFF38BDF8)),
                  ),
                  IconButton(
                    tooltip: 'Zoom out',
                    onPressed: () => setState(() => _zoom = (_zoom - 0.2).clamp(0.8, 2.0)),
                    icon: const Icon(Icons.zoom_out_rounded, color: Color(0xFF38BDF8)),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() {
                      _selected.clear();
                      _searchQuery = '';
                      _zoom = 1.0;
                    }),
                    child: const Text('Clear'),
                  ),
                ],
              ),
              if (_selected.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Selected: ${_selected.join('  +  ')}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00E676),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search all 358 exercises...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: const Color(0xFF0D1320),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: const Text('All', style: TextStyle(fontSize: 11)),
                  selected: _selected.isEmpty,
                  onSelected: (_) => setState(() => _selected.clear()),
                ),
              ),
              ..._allMuscles.map((m) {
                final isSel = _selected.contains(m);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(m, style: const TextStyle(fontSize: 11)),
                    selected: isSel,
                    selectedColor: const Color(0xFF00E676).withValues(alpha: 0.25),
                    checkmarkColor: const Color(0xFF00E676),
                    onSelected: (_) => _toggleMuscle(m),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${matching.length} exercises${_selected.isEmpty ? ' (All)' : ' • ${_selected.join(_matchAll ? ' AND ' : ' OR ')}'}',
          style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        ...matching.map((ex) {
          return Card(
            color: const Color(0xFF0D1320),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Colors.white10),
            ),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              leading: Icon(
                Icons.play_circle_fill_rounded,
                color: ex.youtubeId != null ? const Color(0xFF00E676) : const Color(0xFF38BDF8),
                size: 32,
              ),
              title: Text(ex.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text(
                '${ex.primaryList.join(' • ')}${ex.secondaryMuscles.isNotEmpty ? ' + ${ex.secondaryMuscles.take(2).join(', ')}' : ''} | ${ex.equip}',
                style: const TextStyle(color: Colors.white60, fontSize: 11),
              ),
              trailing: FilledButton.tonal(
                onPressed: () => _openVideoModal(ex),
                child: Text(ex.youtubeId != null ? 'Embed' : 'Watch'),
              ),
            ),
          );
        }),
      ],
    );
  }
}
