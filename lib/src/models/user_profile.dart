class UserProfile {
  double _heightCm;
  double _weightKg;
  int _age;
  bool _isMale;

  UserProfile({
    required double heightCm,
    required double weightKg,
    required int age,
    required bool isMale,
  })  : _heightCm = heightCm,
        _weightKg = weightKg,
        _age = age,
        _isMale = isMale;

  double get heightCm => _heightCm;
  double get weightKg => _weightKg;
  int get age => _age;
  bool get isMale => _isMale;

  set heightCm(double value) {
    if (value < 100 || value > 230) {
      throw ArgumentError('Boy 100-230 cm araliginda olmalidir.');
    }
    _heightCm = value;
  }

  set weightKg(double value) {
    if (value < 25 || value > 400) {
      throw ArgumentError('Kilo 25-400 kg araliginda olmalidir.');
    }
    _weightKg = value;
  }

  set age(int value) {
    if (value < 10 || value > 100) {
      throw ArgumentError('Yas 10-100 araliginda olmalidir.');
    }
    _age = value;
  }

  set isMale(bool value) {
    _isMale = value;
  }
}
