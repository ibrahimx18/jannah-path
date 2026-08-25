import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/prayer_time_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _qiblaAngle;
  double _lat = 0;
  double _lng = 0;
  String _cityName = '';
  double _currentHeading = 0;
  bool _sensorAvailable = false;
  bool _sensorChecked = false;
  StreamSubscription? _compassSubscription;

  // Kaaba coordinates
  static const double _kaabaLat = 21.4225;
  static const double _kaabaLng = 39.8262;

  @override
  void initState() {
    super.initState();
    _loadCoordinates();
    _initCompass();
  }

  @override
  void dispose() {
    _compassSubscription?.cancel();
    super.dispose();
  }

  void _initCompass() {
    FlutterCompass.events?.listen((event) {
      if (event.heading != null && mounted) {
        setState(() {
          _currentHeading = event.heading!;
          _sensorAvailable = true;
          _sensorChecked = true;
        });
      }
    }, onError: (e) {
      if (mounted) {
        setState(() {
          _sensorChecked = true;
          _sensorAvailable = false;
        });
      }
    }, onDone: () {
      if (mounted) {
        setState(() {
          _sensorChecked = true;
          _sensorAvailable = false;
        });
      }
    });

    // If no event in 2 seconds, mark sensor as unavailable
    Timer(const Duration(seconds: 2), () {
      if (mounted && !_sensorChecked) {
        setState(() {
          _sensorChecked = true;
          _sensorAvailable = false;
        });
      }
    });
  }

  Future<void> _loadCoordinates() async {
    final prayerService = PrayerTimeService();
    final city = await prayerService.getSavedCity();

    double lat, lng;
    if (city != null && PrayerTimeService.nigerianStates.containsKey(city)) {
      final coords = PrayerTimeService.nigerianStates[city]!;
      lat = coords['lat']!;
      lng = coords['lng']!;
      _cityName = city;
    } else if (city != null && PrayerTimeService.internationalCities.containsKey(city)) {
      final coords = PrayerTimeService.internationalCities[city]!;
      lat = coords['lat']!;
      lng = coords['lng']!;
      _cityName = city;
    } else {
      final savedCoords = await prayerService.getSavedCoordinates();
      if (savedCoords != null) {
        lat = savedCoords['lat']!;
        lng = savedCoords['lng']!;
        _cityName = 'Your location';
      } else {
        lat = 9.0765;
        lng = 7.3986;
        _cityName = 'FCT (Abuja)';
      }
    }

    setState(() {
      _lat = lat;
      _lng = lng;
      _qiblaAngle = _calculateQibla(lat, lng);
    });
  }

  double _calculateQibla(double lat, double lng) {
    final latRad = lat * pi / 180;
    final lngRad = lng * pi / 180;
    final kaabaLatRad = _kaabaLat * pi / 180;
    final kaabaLngRad = _kaabaLng * pi / 180;

    final dLng = kaabaLngRad - lngRad;
    final y = sin(dLng);
    final x = cos(latRad) * tan(kaabaLatRad) - sin(latRad) * cos(dLng);
    var qibla = atan2(y, x) * 180 / pi;

    qibla = (qibla + 360) % 360;
    return qibla;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Calculate how far from Qibla the phone is pointing
    double qiblaDirection = 0;
    bool isAligned = false;
    if (_qiblaAngle != null && _sensorAvailable) {
      qiblaDirection = (_qiblaAngle! - _currentHeading + 360) % 360;
      double diff = qiblaDirection;
      if (diff > 180) diff = 360 - diff;
      isAligned = diff < 5; // Within 5 degrees
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qibla Direction'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_qiblaAngle == null)
                const CircularProgressIndicator()
              else ...[
                // Compass
                Container(
                  width: 300,
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer ring
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: theme.colorScheme.surfaceContainerHighest,
                          border: Border.all(
                            color: isAligned
                                ? const Color(0xFFFFD700)
                                : theme.colorScheme.primary.withOpacity(0.3),
                            width: isAligned ? 4 : 2,
                          ),
                          boxShadow: isAligned
                              ? [BoxShadow(
                                  color: const Color(0xFFFFD700).withOpacity(0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                )]
                              : null,
                        ),
                      ),

                      // Rotating compass dial (rotates with phone heading)
                      if (_sensorAvailable)
                        Transform.rotate(
                          angle: -_currentHeading * pi / 180,
                          child: SizedBox(
                            width: 280,
                            height: 280,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Cardinal direction labels
                                Positioned(
                                  top: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1B5E20),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'N',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 4,
                                  child: Text(
                                    'S',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 4,
                                  child: Text(
                                    'W',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 4,
                                  child: Text(
                                    'E',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                // Degree tick marks
                                ...List.generate(36, (i) {
                                  final angle = i * 10 * pi / 180;
                                  final isMajor = i % 9 == 0;
                                  return Transform.rotate(
                                    angle: angle,
                                    child: Align(
                                      alignment: Alignment.topCenter,
                                      child: Container(
                                        width: isMajor ? 3 : 1.5,
                                        height: isMajor ? 14 : 8,
                                        margin: const EdgeInsets.only(top: 22),
                                        color: isMajor
                                            ? theme.colorScheme.onSurfaceVariant
                                            : theme.colorScheme.onSurfaceVariant.withOpacity(0.4),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),

                      // Qibla pointer — rotates with compass to always point toward Kaaba
                      Transform.rotate(
                        angle: (_qiblaAngle! - _currentHeading - 90) * pi / 180,
                        child: Container(
                          width: 250,
                          height: 250,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Arrow pointing toward Qibla
                              Positioned(
                                top: 0,
                                child: Icon(
                                  Iconsax.direct,
                                  size: 48,
                                  color: isAligned
                                      ? const Color(0xFFFFD700)
                                      : const Color(0xFF1B5E20),
                                  shadows: [
                                    Shadow(
                                      color: isAligned
                                          ? const Color(0xFFFFD700).withOpacity(0.5)
                                          : Colors.black.withOpacity(0.3),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              // Line from center to Qibla
                              Positioned(
                                top: 30,
                                child: Container(
                                  width: 3,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        isAligned
                                            ? const Color(0xFFFFD700)
                                            : const Color(0xFF1B5E20),
                                        isAligned
                                            ? const Color(0xFFFFD700).withOpacity(0.3)
                                            : const Color(0xFF1B5E20).withOpacity(0.2),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Center dot (Kaaba icon)
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF1B5E20),
                          border: Border.all(
                            color: const Color(0xFFFFD700),
                            width: 2,
                          ),
                          boxShadow: [BoxShadow(
                            color: const Color(0xFF1B5E20).withOpacity(0.3),
                            blurRadius: 8,
                          )],
                        ),
                        child: const Center(
                          child: Text(
                            '🕋',
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Heading & Qibla angle display
                if (_sensorAvailable) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: isAligned
                          ? const Color(0xFFFFD700).withOpacity(0.15)
                          : theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: isAligned
                          ? Border.all(color: const Color(0xFFFFD700), width: 2)
                          : null,
                    ),
                    child: Column(
                      children: [
                        if (isAligned) ...[
                          const Text(
                            '📿 Aligned with Qibla!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFD700),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ] else ...[
                          Text(
                            '${qiblaDirection.toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: isAligned
                                  ? const Color(0xFFFFD700)
                                  : theme.colorScheme.primary,
                            ),
                          ),
                          Text(
                            'from current heading',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Heading: ${_currentHeading.toStringAsFixed(0)}° • Qibla: ${_qiblaAngle!.toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ] else if (_sensorChecked && !_sensorAvailable) ...[
                  // No compass sensor
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Icon(Iconsax.direct, size: 48, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(height: 8),
                        const Text(
                          'Compass sensor not available',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your device doesn\'t have a compass sensor.\nQibla angle is shown below.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${_qiblaAngle!.toStringAsFixed(1)}°',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        Text('from North', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ] else ...[
                  // Waiting for sensor check
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ],

                const SizedBox(height: 16),

                Text(
                  '📍 $_cityName',
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(Iconsax.information, color: theme.colorScheme.primary, size: 20),
                              const SizedBox(width: 8),
                              Text('How to use', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _sensorAvailable
                                ? 'Hold your phone flat. The compass rotates as you turn. When the green arrow and gold Kaaba align, you\'re facing Mecca.'
                                : 'Face North on a separate compass, then rotate ${_qiblaAngle!.toStringAsFixed(0)}° clockwise to face the Kaaba in Mecca.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
