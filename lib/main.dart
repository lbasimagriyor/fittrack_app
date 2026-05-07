import 'package:flutter/material.dart';
import 'dart:async';
import 'src/services/macro_calculator.dart';

void main() {
  runApp(const GeminiEvoApp());
}

// ----------------------------------------------------
// GLOBAL SINIR AĞI (HAFIZA - PAKETSİZ)
// ----------------------------------------------------
// Veritabanı kullanılmadığı için uygulama verilerini (State) tutan global bellek değişkenleri.
List<Map<String, dynamic>> workoutLogs = [];
double currentWeight = 75.0;
int globalWater = 0;
int globalXP = 0;
Map<String, double> personalBests = {};
Map<String, DateTime> muscleLastWork = {};

// Uygulamanın kök (root) sınıfı. Tema, renk paleti ve başlangıç ekranı burada yapılandırılır.
class GeminiEvoApp extends StatelessWidget {
  const GeminiEvoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fittrack Titan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.tealAccent,
        scaffoldBackgroundColor: const Color(0xFF010208),
      ),
      home: const MainScreen(),
    );
  }
}

// Ekranlar arası geçişi (Navigation) yöneten ana iskelet bileşeni.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Alt navigasyon barından seçilen index'e göre ekrana basılacak sayfaların listesi.
    final List<Widget> pages = [
      HomeDashboard(onNavigate: () => setState(() => _selectedIndex = 1)),
      const TrainingWorkshopScreen(),
      const ProAnalysisScreen(),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.7, -0.6),
            radius: 1.3,
            colors: [Color(0xFF1A1D3A), Color(0xFF010208)],
          ),
        ),
        child: SafeArea(child: pages[_selectedIndex]),
      ),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0A0A0E),
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: Colors.tealAccent,
        unselectedItemColor: Colors.white10,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.webhook_rounded), label: 'CORE'),
          BottomNavigationBarItem(icon: Icon(Icons.biotech_rounded), label: 'LAB'),
          BottomNavigationBarItem(icon: Icon(Icons.psychology_rounded), label: 'NEURAL'),
        ],
      ),
    );
  }
}

// ----------------------------------------------------
// 1. EKRAN: CORE (XP, RADAR, ISI HARİTASI VE DETAYLI ARŞİV)
// ----------------------------------------------------
class HomeDashboard extends StatefulWidget {
  final VoidCallback onNavigate;
  const HomeDashboard({super.key, required this.onNavigate});
  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final List<String> _days = ["P", "S", "Ç", "P", "C", "C", "P"];

  // Kullanıcının global XP puanına göre mevcut rütbesini hesaplayan algoritma.
  String _getRank() {
    int lv = (globalXP / 500).floor();
    if (lv >= 5) return "TİTAN 👑";
    if (lv >= 2) return "SAVAŞÇI ⚔️";
    return "ÇAYLAK 🛡️";
  }

  // Rütbe seviyesine göre UI tarafında kullanılacak renkleri belirleyen yardımcı fonksiyon.
  Color _getRankColor() {
    int lv = (globalXP / 500).floor();
    if (lv >= 5) return Colors.amberAccent;
    if (lv >= 2) return Colors.orangeAccent;
    return Colors.blueGrey;
  }

  // Kas gruplarının son çalışma tarihlerini (muscleLastWork) kontrol edip,
  // 48 saatlik dinlenme süresinin dolup dolmadığını hesaplayan toparlanma (recovery) sistemi.
  Widget _buildRecoveryRadar() {
    List<String> muscles = ["Göğüs", "Sırt", "Bacak", "Omuz", "Kol"];
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: muscles.map((m) {
        DateTime? last = muscleLastWork[m];
        bool isReady = last == null || DateTime.now().difference(last).inHours > 48;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isReady ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isReady ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3)),
          ),
          child: Text(
            "$m ${isReady ? '🟢' : '🔴'}",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        );
      }).toList(),
    );
  }

  // Geçmiş idmanların detaylarını ekranda Modal (aşağıdan kayarak açılan pencere) şeklinde gösteren fonksiyon.
  void _showWorkoutDetails(Map<String, dynamic> log, int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0A0A0E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(log['dayName'] ?? "Gün", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.tealAccent)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () {
                    // İlgili antrenmanı global bellekten silme işlemi.
                    setState(() => workoutLogs.removeAt(index));
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            Text(
              "${log['date']} | Toplam Hacim: ${(log['totalVolume'] ?? 0).round()} KG",
              style: const TextStyle(color: Colors.white24, fontSize: 12),
            ),
            const Divider(color: Colors.white10, height: 32),
            Expanded(
              child: ListView(
                children: (log['details'] as List<dynamic>? ?? []).map<Widget>((ex) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ex['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text("${ex['tag']} | RPE: ${ex['rpe']}", style: const TextStyle(color: Colors.tealAccent, fontSize: 12)),
                      const SizedBox(height: 8),
                      ...(ex['sets'] as List<dynamic>? ?? []).map<Widget>((s) => Text(
                        "Set: ${s['reps']} Rep x ${s['weight']} KG",
                        style: const TextStyle(color: Colors.white60, fontSize: 14),
                      )).toList(),
                    ],
                  ),
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // XP Bar'ın doluluk oranını (0 ile 1 arası) hesaplayan matematiksel işlem.
    double progress = (globalXP % 500) / 500;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("SEVİYE: ${(globalXP / 500).floor()}", style: const TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getRankColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getRankColor().withOpacity(0.3)),
                ),
                child: Text("RÜTBE: ${_getRank()}", style: TextStyle(color: _getRankColor(), fontSize: 10, fontWeight: FontWeight.bold)),
              )
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white10,
              color: Colors.tealAccent,
              minHeight: 8,
            ),
          ),

          const SizedBox(height: 32),
          const Text('KAS TOPARLANMA RADARI', style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 2)),
          const SizedBox(height: 16),
          _buildRecoveryRadar(),

          const SizedBox(height: 32),
          const Text('ACTIVITY HEATMAP', style: TextStyle(color: Colors.tealAccent, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          // Geçmiş idmanların (workoutLogs) listesini tarayarak, haftanın hangi günlerinde aktivite olduğunu hesaplayan harita mantığı.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              bool active = workoutLogs.any((l) => l['dayIndex'] == i + 1);
              return Column(
                children: [
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: active ? Colors.tealAccent : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_days[i], style: TextStyle(fontSize: 10, color: active ? Colors.tealAccent : Colors.white24)),
                ],
              );
            }),
          ),

          const SizedBox(height: 32),
          Row(
            children: [
              _miniBox("AĞIRLIK", "${currentWeight.round()} KG", Icons.monitor_weight_outlined),
              const SizedBox(width: 16),
              _miniBox("SU", "$globalWater ML", Icons.water_drop_outlined),
            ],
          ),

          const SizedBox(height: 32),
          const Text('HIZLI İŞLEMLER', style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 2)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _actionBtn("+250ml", () => setState(() => globalWater += 250))),
              const SizedBox(width: 12),
              Expanded(child: _actionBtn("+500ml", () => setState(() => globalWater += 500))),
            ],
          ),

          const SizedBox(height: 32),
          const Text('ANTRENMAN ARŞİVİ', style: TextStyle(color: Colors.white24, fontSize: 10, letterSpacing: 2)),
          const SizedBox(height: 16),
          if (workoutLogs.isEmpty)
            const Center(child: Text("Veri girişi bekleniyor...", style: TextStyle(color: Colors.white10)))
          else
            ...List.generate(workoutLogs.length, (i) {
              final log = workoutLogs.reversed.toList()[i];
              final realIndex = workoutLogs.indexOf(log);
              bool isPR = log['isPR'] ?? false;

              return GestureDetector(
                onTap: () => _showWorkoutDetails(log, realIndex),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0E),
                    borderRadius: BorderRadius.circular(24),
                    // Eğer antrenmanda rekor kırılmışsa (PR), görsel çerçeveyi amber (altın) rengine çeviren UI mantığı.
                    border: Border.all(color: isPR ? Colors.amber.withOpacity(0.3) : Colors.white.withOpacity(0.03)),
                  ),
                  child: Row(
                    children: [
                      Icon(isPR ? Icons.workspace_premium : Icons.bolt_rounded, color: isPR ? Colors.amber : Colors.tealAccent, size: 24),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(log['dayName'] ?? "Gün", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(log['title'] ?? "Egzersiz", style: const TextStyle(fontSize: 12, color: Colors.white38)),
                        ],
                      ),
                      const Spacer(),
                      if (isPR) const Text("👑 PB  ", style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                      Text("${(log['totalVolume'] ?? 0).round()} kg", style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  // Tekrarlanan (boiler-plate) kodları azaltmak için oluşturulmuş özel bilgi kutusu bileşeni.
  Widget _miniBox(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0E),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: Colors.tealAccent),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 10, color: Colors.white24)),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // Modüler Buton bileşeni.
  Widget _actionBtn(String text, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        backgroundColor: Colors.white.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Text(text, style: const TextStyle(color: Colors.tealAccent)),
    );
  }
}

// ----------------------------------------------------
// 2. EKRAN: WORKSHOP LAB (SAYAÇ VE DETAYLI GİRİŞ)
// ----------------------------------------------------
class TrainingWorkshopScreen extends StatefulWidget {
  const TrainingWorkshopScreen({super.key});
  @override
  State<TrainingWorkshopScreen> createState() => _TrainingWorkshopScreenState();
}

class _TrainingWorkshopScreenState extends State<TrainingWorkshopScreen> {
  final List<Map<String, dynamic>> _exercises = [];

  int _timeLeft = 0;
  Timer? _timer;

  // Asenkron olarak çalışan ve ana thread'i (UI) dondurmadan geri sayım yapan zamanlayıcı fonksiyon.
  void _startTimer(int seconds) {
    if (_timer != null) _timer!.cancel();
    setState(() => _timeLeft = seconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
        } else {
          timer.cancel();
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("🔥 SÜRE BİTTİ! SETE GİR! 🔥", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
            backgroundColor: Colors.tealAccent,
            duration: Duration(seconds: 3),
          ));
        }
      });
    });
  }

  // Ekran kapatıldığında arka planda açık kalan Timer'ı sonlandırarak bellek sızıntısını (Memory Leak) önler.
  @override
  void dispose() {
    if (_timer != null) _timer!.cancel();
    super.dispose();
  }

  // Formdan girilen verileri hesaplayıp işleyen ve global listeye kaydeden ana metot.
  void _saveWorkout() {
    if (_exercises.isEmpty) return;
    final now = DateTime.now();
    double totalVol = 0;
    bool isPRWorkout = false;

    // Her egzersiz nesnesi ve içindeki setlerin taranıp hacim (Volume) ve rekor hesabı yapılması.
    List<Map<String, dynamic>> details = _exercises.map((e) {
      double exV = 0;
      muscleLastWork[e["tag"]] = DateTime.now(); // Kas radarını güncelle

      for (var s in e["sets"]) {
        double w = double.tryParse(s["weight"].text) ?? 0;
        double r = double.tryParse(s["reps"].text) ?? 0;
        exV += (w * r);

        // Önceki kayıtlarla kıyaslama yapılarak Kişisel Rekor (Personal Best) tespiti.
        if (w > (personalBests[e["name"].text] ?? 0)) {
          personalBests[e["name"].text] = w;
          isPRWorkout = true;
        }
      }
      totalVol += exV;
      return {
        "name": e["name"].text,
        "tag": e["tag"],
        "rpe": e["rpe"].toInt(),
        "sets": e["sets"].map((s) => {"reps": s["reps"].text, "weight": s["weight"].text}).toList()
      };
    }).toList();

    // Verilerin State içerisine eklenmesi ve UI'ın güncellenmesi.
    setState(() {
      workoutLogs.add({
        "title": _exercises[0]["name"].text,
        "date": "${now.day}.${now.month}.${now.year}",
        "dayIndex": now.weekday,
        "dayName": ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"][now.weekday - 1],
        "totalVolume": totalVol,
        "isPR": isPRWorkout,
        "details": details
      });
      globalXP += 100; // Başarılı kayıt sonrası XP Ekle
      _exercises.clear();
      _timeLeft = 0;
      if (_timer != null) _timer!.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _exercises.add({
          "name": TextEditingController(text: "Hareket"),
          "tag": "Göğüs",
          "rpe": 7.0,
          "sets": [{"reps": TextEditingController(), "weight": TextEditingController()}]
        })),
        backgroundColor: Colors.tealAccent,
        child: const Icon(Icons.add, color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('WORKSHOP', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w200)),
                if(_exercises.isNotEmpty)
                  IconButton(onPressed: _saveWorkout, icon: const Icon(Icons.done_all, color: Colors.tealAccent, size: 32)),
              ],
            ),

            // SAYAÇ
            if (_exercises.isNotEmpty)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.tealAccent.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.tealAccent.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: Colors.tealAccent),
                    const SizedBox(width: 12),
                    Text(
                        _timeLeft > 0 ? "00:${_timeLeft.toString().padLeft(2, '0')}" : "DİNLENME",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _timeLeft > 0 ? Colors.white : Colors.white24)
                    ),
                    const Spacer(),
                    GestureDetector(
                        onTap: () => _startTimer(60),
                        child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
                            child: const Text("60S", style: TextStyle(fontSize: 12, color: Colors.tealAccent))
                        )
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                        onTap: () => _startTimer(90),
                        child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(8)),
                            child: const Text("90S", style: TextStyle(fontSize: 12, color: Colors.tealAccent))
                        )
                    ),
                  ],
                ),
              ),

            // EGZERSİZ LİSTESİ
            Expanded(
              child: ListView.builder(
                itemCount: _exercises.length,
                itemBuilder: (context, i) => Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0E),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.05)),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _exercises[i]["name"],
                        style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 18),
                        decoration: const InputDecoration(border: InputBorder.none),
                      ),
                      Row(
                        children: [
                          DropdownButton<String>(
                            value: _exercises[i]["tag"],
                            underline: Container(),
                            items: ["Göğüs", "Sırt", "Bacak", "Omuz", "Kol", "Tüm Vücut"].map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 12)))).toList(),
                            onChanged: (v) => setState(() => _exercises[i]["tag"] = v),
                          ),
                          const Spacer(),
                          Text("RPE: ${_exercises[i]["rpe"].toInt()}", style: const TextStyle(fontSize: 10, color: Colors.tealAccent)),
                          Slider(
                            value: _exercises[i]["rpe"],
                            min: 1, max: 10, divisions: 9,
                            activeColor: Colors.tealAccent,
                            onChanged: (v) => setState(() => _exercises[i]["rpe"] = v),
                          ),
                        ],
                      ),
                      ...List.generate(_exercises[i]["sets"].length, (si) => Row(
                        children: [
                          Text("S${si + 1}", style: const TextStyle(fontSize: 12, color: Colors.white24)),
                          const Spacer(),
                          _inputField(_exercises[i]["sets"][si]["reps"], "Rep"),
                          _inputField(_exercises[i]["sets"][si]["weight"], "KG", true),
                        ],
                      )),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () => setState(() => _exercises[i]["sets"].add({"reps": TextEditingController(), "weight": TextEditingController()})),
                        child: const Text("+ SET EKLE", style: TextStyle(fontSize: 12, color: Colors.tealAccent)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Custom (Özel) Input alanlarını oluşturan metot. Kod tekrarını engellemek için parametrik yapılmıştır.
  Widget _inputField(TextEditingController controller, String hint, [bool isTeal = false]) {
    return SizedBox(
      width: 65,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: TextStyle(color: isTeal ? Colors.tealAccent : Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: "0",
          helperText: hint,
          helperStyle: const TextStyle(fontSize: 10, color: Colors.white24),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 3. EKRAN: NEURAL (HİÇ DOKUNULMAMIŞ UZUN ANALİZ YAPISI)
// ----------------------------------------------------
class ProAnalysisScreen extends StatefulWidget {
  const ProAnalysisScreen({super.key});
  @override
  State<ProAnalysisScreen> createState() => _ProAnalysisScreenState();
}

class _ProAnalysisScreenState extends State<ProAnalysisScreen> {
  bool _isMale = true;
  double _height = 178;
  double _weight = currentWeight;
  int _age = 28;

  double _tdee = 0;
  double _protein = 0;
  double _carbs = 0;
  double _fat = 0;
  String? _goalId;
  final MacroCalculatorService _macroCalculatorService = MacroCalculatorService();

  // Kullanıcının biyometrik verilerine (Cinsiyet, Boy, Kilo, Yaş) göre
  // Bazal Metabolizma Hızı (BMR) ve Günlük Kalori İhtiyacını (TDEE) hesaplayan matematiksel algoritma.
  void _calculateMacros() {
    if (_goalId == null) return;
    try {
      final MacroResult result = _macroCalculatorService.calculate(
        isMale: _isMale,
        weightKg: _weight,
        heightCm: _height,
        age: _age,
        goalId: _goalId!,
      );

      currentWeight = _weight; // Hesaplanan son ağırlığı global ekrana (State) gönderir.

      setState(() {
        _tdee = result.tdee;
        _protein = result.protein;
        _carbs = result.carbs;
        _fat = result.fat;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Hesaplama hatasi: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('NEURAL BIOMETRICS', style: TextStyle(color: Colors.tealAccent, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.bold)),
          const Text('Vücut Mimari', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w100)),
          const SizedBox(height: 32),

          _buildGoalTile("YAĞ KAYBET", "fat"),
          _buildGoalTile("KAS KÜTLESİ", "bulk"),
          _buildGoalTile("REKOMPOZİSYON", "recomp"),

          const SizedBox(height: 32),
          Row(
            children: [
              _buildGenderBtn(true, Icons.male),
              const SizedBox(width: 16),
              _buildGenderBtn(false, Icons.female),
            ],
          ),

          const SizedBox(height: 32),
          _buildHeightSlider(), // BOY SLIDER EN ÜSTTE

          const SizedBox(height: 24),
          Row(
            children: [
              _buildCounter("KİLO", _weight, () => setState(() => _weight--), () => setState(() => _weight++)),
              const SizedBox(width: 16),
              _buildCounter("YAŞ", _age.toDouble(), () => setState(() => _age--), () => setState(() => _age++)),
            ],
          ),

          const SizedBox(height: 48),
          GestureDetector(
            onTap: _calculateMacros,
            child: Container(
              height: 65,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.tealAccent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text("HESAPLA", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
              ),
            ),
          ),

          if (_tdee > 0) _buildResultCard(),
        ],
      ),
    );
  }

  // Modüler bileşen: Hedef seçim kutularını oluşturan fonksiyon (DRY Prensibi).
  Widget _buildGoalTile(String title, String id) {
    bool isSelected = _goalId == id;
    return GestureDetector(
      onTap: () => setState(() => _goalId = id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.tealAccent.withOpacity(0.05) : const Color(0xFF0A0A0E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? Colors.tealAccent : Colors.white10),
        ),
        child: Row(
          children: [
            Text(title, style: TextStyle(color: isSelected ? Colors.tealAccent : Colors.white, fontWeight: FontWeight.bold)),
            const Spacer(),
            if (isSelected) const Icon(Icons.check_circle, color: Colors.tealAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderBtn(bool isMale, IconData icon) {
    bool isSelected = _isMale == isMale;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _isMale = isMale),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0E),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? Colors.tealAccent : Colors.white10),
          ),
          child: Icon(icon, color: isSelected ? Colors.tealAccent : Colors.white10, size: 32),
        ),
      ),
    );
  }

  Widget _buildHeightSlider() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('BOY', style: TextStyle(color: Colors.white24, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text("${_height.round()} cm", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w100)),
          Slider(
            value: _height,
            min: 100,
            max: 230,
            activeColor: Colors.tealAccent,
            inactiveColor: Colors.white10,
            onChanged: (v) => setState(() => _height = v),
          ),
        ],
      ),
    );
  }

  Widget _buildCounter(String label, double value, VoidCallback onMinus, VoidCallback onPlus) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0A0E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: Colors.white24, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("${value.round()}", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(onPressed: onMinus, icon: const Icon(Icons.remove, size: 24, color: Colors.white54)),
                IconButton(onPressed: onPlus, icon: const Icon(Icons.add, color: Colors.tealAccent, size: 24)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Container(
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0A0E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.tealAccent.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.tealAccent.withOpacity(0.05), blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Column(
        children: [
          Text("${_tdee.round()}", style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w100)),
          const Text("GÜNLÜK KCAL HEDEFİ", style: TextStyle(color: Colors.tealAccent, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMacroItem("PRO", _protein, Colors.orangeAccent),
              _buildMacroItem("CARB", _carbs, Colors.blueAccent),
              _buildMacroItem("FAT", _fat, Colors.redAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroItem(String label, double value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 8),
        Text("${value.round()}g", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}