import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

class QuranAudioScreen extends StatefulWidget {
  const QuranAudioScreen({super.key});

  @override
  State<QuranAudioScreen> createState() => _QuranAudioScreenState();
}

class _QuranAudioScreenState extends State<QuranAudioScreen> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  int _currentSurah = 1;
  String _currentReciter = 'Alafasy';
  String _currentReciterName = 'Mishary Rashid Alafasy';
  bool _loading = false;

  // Reciter options (using Everyayah API)
  static const List<Map<String, String>> _reciters = [
    {'id': 'Alafasy', 'name': 'Mishary Rashid Alafasy', 'subfolder': '128'},
    {'id': 'Abdul_Basit', 'name': 'Abdul Basit (Mujawwad)', 'subfolder': '128'},
    {'id': 'Husary', 'name': 'Mahmoud Khalil Al-Husary', 'subfolder': '128'},
    {'id': 'Sudais', 'name': 'Abdur-Rahman As-Sudais', 'subfolder': '128'},
    {'id': 'Shuraim', 'name': 'Saud Al-Shuraim', 'subfolder': '128'},
    {'id': 'Ghamadi', 'name': 'Saad Al-Ghamadi', 'subfolder': '128'},
  ];

  // Surah names (first 30 for quick access)
  static const List<Map<String, dynamic>> _surahs = [
    {'number': 1, 'name': 'Al-Fatiha', 'arabic': 'الفاتحة', 'ayahs': 7},
    {'number': 2, 'name': 'Al-Baqarah', 'arabic': 'البقرة', 'ayahs': 286},
    {'number': 3, 'name': 'Al Imran', 'arabic': 'آل عمران', 'ayahs': 200},
    {'number': 4, 'name': 'An-Nisa', 'arabic': 'النساء', 'ayahs': 176},
    {'number': 5, 'name': 'Al-Ma\'idah', 'arabic': 'المائدة', 'ayahs': 120},
    {'number': 6, 'name': 'Al-An\'am', 'arabic': 'الأنعام', 'ayahs': 165},
    {'number': 7, 'name': 'Al-A\'raf', 'arabic': 'الأعراف', 'ayahs': 206},
    {'number': 8, 'name': 'Al-Anfal', 'arabic': 'الأنفال', 'ayahs': 75},
    {'number': 9, 'name': 'At-Tawbah', 'arabic': 'التوبة', 'ayahs': 129},
    {'number': 10, 'name': 'Yunus', 'arabic': 'يونس', 'ayahs': 109},
    {'number': 11, 'name': 'Hud', 'arabic': 'هود', 'ayahs': 123},
    {'number': 12, 'name': 'Yusuf', 'arabic': 'يوسف', 'ayahs': 111},
    {'number': 18, 'name': 'Al-Kahf', 'arabic': 'الكهف', 'ayahs': 110},
    {'number': 19, 'name': 'Maryam', 'arabic': 'مريم', 'ayahs': 98},
    {'number': 20, 'name': 'Ta-Ha', 'arabic': 'طه', 'ayahs': 135},
    {'number': 36, 'name': 'Ya-Sin', 'arabic': 'يس', 'ayahs': 83},
    {'number': 55, 'name': 'Ar-Rahman', 'arabic': 'الرحمن', 'ayahs': 78},
    {'number': 67, 'name': 'Al-Mulk', 'arabic': 'الملك', 'ayahs': 30},
    {'number': 112, 'name': 'Al-Ikhlas', 'arabic': 'الإخلاص', 'ayahs': 4},
    {'number': 113, 'name': 'Al-Falaq', 'arabic': 'الفلق', 'ayahs': 5},
    {'number': 114, 'name': 'An-Nas', 'arabic': 'الناس', 'ayahs': 6},
  ];

  String _getAudioUrl(int surah, String reciterId) {
    return 'https://download.quranicaudio.com/quran/$reciterId/${surah.toString().padLeft(3, '0')}.mp3';
  }

  Future<void> _playSurah(int surah, String reciterId, String reciterName) async {
    setState(() => _loading = true);
    try {
      final url = _getAudioUrl(surah, reciterId);
      await _player.setAudioSource(AudioSource.uri(Uri.parse(url)));
      await _player.play();
      setState(() {
        _isPlaying = true;
        _currentSurah = surah;
        _currentReciter = reciterId;
        _currentReciterName = reciterName;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to load audio. Check connection.')),
        );
      }
    }
  }

  Future<void> _togglePlay() async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      await _player.play();
      setState(() => _isPlaying = true);
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Quran Audio')),
      body: Column(
        children: [
          // Now playing bar
          if (_isPlaying || _loading)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [const Color(0xFF1B5E20), const Color(0xFF2E7D32)],
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _surahs.firstWhere((s) => s['number'] == _currentSurah)['name'] as String,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(_currentReciterName,
                                style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          ],
                        ),
                      ),
                      if (_loading)
                        const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white))
                      else
                        IconButton(
                          icon: Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle,
                              color: Colors.white, size: 40),
                          onPressed: _togglePlay,
                        ),
                    ],
                  ),
                  StreamBuilder<Duration?>(
                    stream: _player.durationStream,
                    builder: (context, durationSnapshot) {
                      return StreamBuilder<Duration>(
                        stream: _player.positionStream,
                        builder: (context, positionSnapshot) {
                          final duration = durationSnapshot.data ?? Duration.zero;
                          final position = positionSnapshot.data ?? Duration.zero;
                          return Column(
                            children: [
                              Slider(
                                value: position.inMilliseconds.toDouble(),
                                max: duration.inMilliseconds.toDouble().clamp(1, double.infinity),
                                onChanged: (value) {
                                  _player.seek(Duration(milliseconds: value.toInt()));
                                },
                                activeColor: Colors.white,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(_formatDuration(position),
                                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                  Text(_formatDuration(duration),
                                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                ],
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          // Reciter selection
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.record_voice_over, color: Color(0xFF1B5E20)),
                const SizedBox(width: 8),
                Text('Reciter:', style: theme.textTheme.bodyLarge),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButton<String>(
                    value: _currentReciter,
                    isExpanded: true,
                    items: _reciters.map((r) => DropdownMenuItem(
                      value: r['id'],
                      child: Text(r['name']!),
                    )).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        final reciter = _reciters.firstWhere((r) => r['id'] == value);
                        setState(() {
                          _currentReciter = value;
                          _currentReciterName = reciter['name']!;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          // Surah list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _surahs.length,
              itemBuilder: (context, index) {
                final surah = _surahs[index];
                final isCurrent = _currentSurah == surah['number'] && (_isPlaying || _loading);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: isCurrent ? const Color(0xFF1B5E20).withOpacity(0.1) : null,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isCurrent ? const Color(0xFF1B5E20) : const Color(0xFF1B5E20).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: isCurrent
                            ? const Icon(Icons.graphic_eq, color: Colors.white, size: 20)
                            : Text(
                                '${surah['number']}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1B5E20),
                                ),
                              ),
                      ),
                    ),
                    title: Text(surah['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${surah['ayahs']} ayahs', style: theme.textTheme.bodySmall),
                    trailing: Text(surah['arabic'], style: GoogleFonts.amiri(fontSize: 20)),
                    onTap: () => _playSurah(
                      surah['number'] as int,
                      _currentReciter,
                      _currentReciterName,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
