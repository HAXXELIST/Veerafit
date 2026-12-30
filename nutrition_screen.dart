import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/nutrition_api_service.dart';
import '../state/app_state.dart';
import '../widgets/macro_bar.dart';

class NutritionScreen extends StatefulWidget {
  final AppState state;
  const NutritionScreen({super.key, required this.state});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  String _query = '';
  String _mode = 'local'; // local, usda, off
  bool _loading = false;
  String? _statusNote;
  List<FoodItem> _remote = [];

  Future<void> _searchRemote() async {
    if (_mode == 'local' || _query.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _statusNote = null;
    });
    try {
      final res = _mode == 'usda'
          ? await NutritionApiService.searchUsda(
              _query,
              apiKey: widget.state.profile.usdaApiKey,
            )
          : await NutritionApiService.searchOpenFoodFacts(_query);
      if (mounted) {
        setState(() {
          _remote = res;
          if (res.isEmpty) {
            _statusNote = 'No online results found. Try another keyword or switch to Local India.';
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _statusNote = _mode == 'usda'
              ? 'Could not reach USDA FoodData Central. Check internet or your free API key in Profile.'
              : 'Could not reach Open Food Facts (offline?). Your 1,190 local foods still work offline.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final items = _mode == 'local'
        ? widget.state.allFoods
            .where((f) =>
                q.isEmpty ||
                f.name.toLowerCase().contains(q) ||
                f.tamilName.toLowerCase().contains(q) ||
                f.category.toLowerCase().contains(q))
            .take(60)
            .toList()
        : _remote;

    final p = widget.state.profile;
    final st = widget.state;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0D1320),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              children: [
                MacroBar(
                  label: 'Calories',
                  value: st.todayKcal,
                  target: p.dailyCalorieTarget.toDouble(),
                  color: const Color(0xFF00E676),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: MacroBar(
                        label: 'Protein',
                        value: st.todayProtein,
                        target: p.proteinTargetG.toDouble(),
                        color: const Color(0xFF38BDF8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: MacroBar(
                        label: 'Carbs',
                        value: st.todayCarbs,
                        target: p.carbsTargetG.toDouble(),
                        color: const Color(0xFF818CF8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: MacroBar(
                        label: 'Fat',
                        value: st.todayFat,
                        target: p.fatTargetG.toDouble(),
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: _mode == 'local'
                        ? 'Search 1,190 Tamil/Indian foods...'
                        : 'Search online foods (press Go)...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color(0xFF0D1320),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                  onSubmitted: (_) => _searchRemote(),
                ),
              ),
              if (_mode != 'local') ...[
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _loading ? null : _searchRemote,
                  child: const Text('Go'),
                ),
              ],
            ],
          ),
        ),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Local India (1,190)', style: TextStyle(fontSize: 11)),
              selected: _mode == 'local',
              onSelected: (_) => setState(() {
                _mode = 'local';
                _statusNote = null;
              }),
            ),
            ChoiceChip(
              label: const Text('USDA FDC (CC0)', style: TextStyle(fontSize: 11)),
              selected: _mode == 'usda',
              onSelected: (_) => setState(() {
                _mode = 'usda';
                _statusNote = null;
              }),
            ),
            ChoiceChip(
              label: const Text('Open Food Facts (ODbL)', style: TextStyle(fontSize: 11)),
              selected: _mode == 'off',
              onSelected: (_) => setState(() {
                _mode = 'off';
                _statusNote = null;
              }),
            ),
          ],
        ),
        if (_mode == 'off')
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Data © Open Food Facts contributors (ODbL 1.0)',
              style: TextStyle(fontSize: 10, color: Colors.white38),
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(14),
            child: CircularProgressIndicator(color: Color(0xFF00E676)),
          ),
        if (_statusNote != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              _statusNote!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 12),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final f = items[i];
              return Card(
                color: const Color(0xFF0D1320),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    f.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${f.tamilName} • ${f.kcalPer100g.round()} kcal/100g • P ${f.proteinPer100g}g',
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF00E676)),
                    onPressed: () {
                      widget.state.logMeal(f, 'lunch', 100);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Logged 100g ${f.name}!')),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
