import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  int _count = 0;
  int _target = 33;
  int _todayTotal = 0;
  int _allTimeTotal = 0;
  String _selectedDhikr = 'SubhanAllah';

  final List<String> _dhikrOptions = [
    'SubhanAllah',
    'Alhamdulillah',
    'Allahu Akbar',
    'La ilaha illa Allah',
    'Astaghfirullah',
    'SubhanAllah wa bihamdihi',
    'La hawla wa la quwwata illa billah',
  ];

  final Map<String, String> _dhikrArabic = {
    'SubhanAllah': 'سُبْحَانَ اللَّه',
    'Alhamdulillah': 'الْحَمْدُ لِلَّه',
    'Allahu Akbar': 'اللَّهُ أَكْبَر',
    'La ilaha illa Allah': 'لَا إِلَهَ إِلَّا اللَّه',
    'Astaghfirullah': 'أَسْتَغْفِرُ اللَّه',
    'SubhanAllah wa bihamdihi': 'سُبْحَانَ اللَّهِ وَبِحَمْدِه',
    'La hawla wa la quwwata illa billah': 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّه',
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    setState(() {
      _todayTotal = prefs.getInt('tasbih_$today') ?? 0;
      _allTimeTotal = prefs.getInt('tasbih_alltime') ?? 0;
      _selectedDhikr = prefs.getString('tasbih_dhikr') ?? 'SubhanAllah';
      _target = prefs.getInt('tasbih_target') ?? 33;
    });
  }

  Future<void> _increment() async {
    HapticFeedback.lightImpact();
    setState(() {
      _count++;
      _todayTotal++;
      _allTimeTotal++;
    });

    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setInt('tasbih_$today', _todayTotal);
    await prefs.setInt('tasbih_alltime', _allTimeTotal);

    if (_count >= _target) {
      HapticFeedback.heavyImpact();
      _showCompletionDialog();
    }
  }

  Future<void> _reset() async {
    HapticFeedback.mediumImpact();
    setState(() => _count = 0);
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mashallah! ★'),
        content: Text('You completed $_target $_selectedDhikr. May Allah accept your dhikr.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _reset();
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = _target > 0 ? _count / _target : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbih Counter'),
      ),
      body: Column(
        children: [
          // Dhikr selector
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: _selectedDhikr,
                isExpanded: true,
                underline: const SizedBox(),
                items: _dhikrOptions.map((dhikr) {
                  return DropdownMenuItem(
                    value: dhikr,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(dhikr, style: const TextStyle(fontWeight: FontWeight.w500)),
                              Text(
                                _dhikrArabic[dhikr] ?? '',
                                style: const TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) async {
                  if (value != null) {
                    setState(() => _selectedDhikr = value);
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('tasbih_dhikr', value);
                  }
                },
              ),
            ),
          ),

          // Target selector
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Text('Target:'),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('33'), selected: _target == 33, onSelected: (_) async {
                  setState(() => _target = 33);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('tasbih_target', 33);
                }),
                const SizedBox(width: 4),
                ChoiceChip(label: const Text('99'), selected: _target == 99, onSelected: (_) async {
                  setState(() => _target = 99);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('tasbih_target', 99);
                }),
                const SizedBox(width: 4),
                ChoiceChip(label: const Text('1000'), selected: _target == 1000, onSelected: (_) async {
                  setState(() => _target = 1000);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setInt('tasbih_target', 1000);
                }),
              ],
            ),
          ),

          // Circular progress + count
          Expanded(
            child: GestureDetector(
              onTap: _increment,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Progress ring
                            SizedBox(
                              width: 200,
                              height: 200,
                              child: CircularProgressIndicator(
                                value: progress,
                                strokeWidth: 8,
                                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation(theme.colorScheme.primary),
                              ),
                            ),
                            // Count
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '$_count',
                                  style: TextStyle(
                                    fontSize: 64,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                Text(
                                  '/ $_target',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tap to count',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Iconsax.refresh, size: 18),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _statCard('Today', _todayTotal, theme),
                _statCard('All Time', _allTimeTotal, theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, int value, ThemeData theme) {
    return Column(
      children: [
        Text(
          '$value',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
