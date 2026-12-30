import 'package:flutter_test/flutter_test.dart';
import 'package:veerafit/models/exercise.dart';
import 'package:veerafit/models/user_profile.dart';
import 'package:veerafit/models/food_item.dart';

void main() {
  test('17-muscle primary & AND/OR matching works accurately', () {
    const ex = Exercise(
      id: 'ex_demo',
      name: 'Lever Chest Press',
      tamil: '',
      muscle: 'Chest',
      targetMuscles: ['Chest'],
      secondaryMuscles: ['Shoulders', 'Triceps'],
      equip: 'Machine',
      diff: 'Beginner',
      kcalPerMin: 7,
      recommendedSets: '3x10',
      youtubeId: '2D9YRYUOxGo',
      steps: [],
    );
    expect(ex.isPrimaryFor('Chest'), isTrue);
    expect(ex.isPrimaryFor('Triceps'), isFalse);
    expect(ex.matchesAll({'Chest', 'Triceps'}), isTrue);
    expect(ex.matchesAll({'Chest', 'Quads'}), isFalse);
    expect(ex.matchesAny({'Chest', 'Quads'}), isTrue);
  });

  test('Epley 1RM, volume, and stride estimate compute accurately', () {
    expect(WorkoutLog.calculateEpley1RM(18, 10), closeTo(24.0, 0.01));
    expect(WorkoutLog.calculateVolume(3, 10, 20), closeTo(600.0, 0.01));
    const p = UserProfile(heightCm: 170, weightKg: 70, age: 25, goal: 'maintain');
    expect(p.strideMeters, closeTo(0.7055, 0.001));
    expect(p.dailyCalorieTarget, greaterThan(1600));
  });

  test('Food macro scaling works', () {
    const f = FoodItem(
      id: 'pb', name: 'Peanut Butter', tamilName: '', category: 'Weight Gain',
      kcalPer100g: 588, proteinPer100g: 25, carbsPer100g: 20, fatPer100g: 50, fiberPer100g: 6,
      units: [FoodUnit(label: '100g', grams: 100)],
    );
    expect(f.macrosForGrams(50)['kcal'], closeTo(294.0, 0.1));
  });
}
