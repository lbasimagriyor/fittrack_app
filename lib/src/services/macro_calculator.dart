abstract class BmrStrategy {
  double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
  });
}

class MaleBmrStrategy extends BmrStrategy {
  @override
  double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
  }
}

class FemaleBmrStrategy extends BmrStrategy {
  @override
  double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
  }
}

class MacroResult {
  final double tdee;
  final double protein;
  final double carbs;
  final double fat;

  const MacroResult({
    required this.tdee,
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}

class MacroCalculatorService {
  MacroResult calculate({
    required bool isMale,
    required double weightKg,
    required double heightCm,
    required int age,
    required String goalId,
  }) {
    if (weightKg <= 0 || heightCm <= 0 || age <= 0) {
      throw ArgumentError('Boy, kilo ve yas sifirdan buyuk olmalidir.');
    }

    final BmrStrategy strategy = isMale ? MaleBmrStrategy() : FemaleBmrStrategy();
    double tdee = strategy.calculateBmr(
          weightKg: weightKg,
          heightCm: heightCm,
          age: age,
        ) *
        1.4;

    late final double protein;
    late final double carbs;
    late final double fat;

    if (goalId == 'fat') {
      tdee -= 400;
      protein = (tdee * 0.4) / 4;
      carbs = (tdee * 0.35) / 4;
      fat = (tdee * 0.25) / 9;
    } else if (goalId == 'bulk') {
      tdee += 300;
      protein = (tdee * 0.3) / 4;
      carbs = (tdee * 0.5) / 4;
      fat = (tdee * 0.2) / 9;
    } else {
      protein = (tdee * 0.33) / 4;
      carbs = (tdee * 0.34) / 4;
      fat = (tdee * 0.33) / 9;
    }

    return MacroResult(
      tdee: tdee,
      protein: protein,
      carbs: carbs,
      fat: fat,
    );
  }
}
