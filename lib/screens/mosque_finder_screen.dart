import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class MosqueFinderScreen extends StatefulWidget {
  const MosqueFinderScreen({super.key});

  @override
  State<MosqueFinderScreen> createState() => _MosqueFinderScreenState();
}

class _MosqueFinderScreenState extends State<MosqueFinderScreen> {
  bool _loading = false;
  bool _searching = false;
  String _status = '';
  Position? _position;
  List<Map<String, dynamic>> _mosques = [];
  double _searchRadius = 5.0; // km

  Future<void> _getLocation() async {
    setState(() {
      _loading = true;
      _status = 'Getting your location...';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _status = 'Location services are disabled. Enable GPS to find mosques.';
          _loading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _status = 'Location permission denied';
            _loading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _status = 'Location permission permanently denied. Enable in settings.';
          _loading = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      setState(() {
        _position = position;
        _status = 'Location found! Searching for nearby mosques...';
        _loading = false;
      });

      // Auto-search once we have location
      _searchMosques();
    } catch (e) {
      setState(() {
        _status = 'Unable to get location: $e';
        _loading = false;
      });
    }
  }

  /// Query Overpass API (OpenStreetMap) for mosques worldwide near the user's location.
  /// No API key required. Free, open data.
  Future<void> _searchMosques() async {
    if (_position == null) return;

    setState(() {
      _searching = true;
      _status = 'Searching for mosques nearby...';
    });

    try {
      final lat = _position!.latitude;
      final lng = _position!.longitude;
      final radiusM = (_searchRadius * 1000).round();

      // Overpass QL query: find amenity=place_of_worship with religion=muslim
      // Also catches nodes tagged building=mosque
      final query = '''
[out:json][timeout:25];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusM,$lat,$lng);
  way["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusM,$lat,$lng);
  node["building"="mosque"](around:$radiusM,$lat,$lng);
  way["building"="mosque"](around:$radiusM,$lat,$lng);
);
out center 40;
''';

      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'data': query},
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw Exception('Overpass API returned ${response.statusCode}');
      }

      final data = json.decode(response.body);
      final elements = data['elements'] as List? ?? [];

      final mosques = <Map<String, dynamic>>[];
      for (final el in elements) {
        final tags = el['tags'] as Map<String, dynamic>? ?? {};
        final name = tags['name'] ?? tags['name:en'] ?? 'Mosque';
        final mLat = (el['lat'] ?? el['center']?['lat'])?.toDouble();
        final mLng = (el['lon'] ?? el['center']?['lon'])?.toDouble();

        if (mLat == null || mLng == null) continue;

        // Build address from available tags
        final parts = <String>[];
        if (tags['addr:street'] != null) parts.add(tags['addr:street']);
        if (tags['addr:city'] != null) parts.add(tags['addr:city']);
        if (tags['addr:suburb'] != null) parts.add(tags['addr:suburb']);
        final address = parts.isNotEmpty ? parts.join(', ') : (tags['addr:full'] ?? 'Address not available');

        mosques.add({
          'name': name,
          'address': address,
          'lat': mLat,
          'lng': mLng,
          'distance': Geolocator.distanceBetween(lat, lng, mLat, mLng) / 1000,
        });
      }

      // Sort by distance
      mosques.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));

      setState(() {
        _mosques = mosques;
        _searching = false;
        _status = mosques.isEmpty
            ? 'No mosques found within ${_searchRadius.toStringAsFixed(0)} km. Try increasing the radius.'
            : 'Found ${mosques.length} mosque${mosques.length == 1 ? '' : 's'} within ${_searchRadius.toStringAsFixed(0)} km';
      });
    } catch (e) {
      // Fallback to known Nigerian mosques if API fails
      setState(() {
        _mosques = _fallbackMosques;
        _searching = false;
        _status = 'Could not reach mosque database (offline). Showing known mosques in Nigeria.';
      });
    }
  }

  // Fallback: known Nigerian mosques (used when Overpass API is unreachable)
  static const List<Map<String, dynamic>> _fallbackMosques = [
    {'name': 'Abuja National Mosque', 'address': 'Independence Avenue, Abuja', 'lat': 9.0250, 'lng': 7.4881, 'distance': 0.0},
    {'name': 'Lagos Central Mosque', 'address': 'Nnamdi Azikiwe St, Lagos Island', 'lat': 6.4540, 'lng': 3.3949, 'distance': 0.0},
    {'name': 'Kano Central Mosque', 'address': "Emir's Palace Rd, Kano", 'lat': 12.0022, 'lng': 8.5919, 'distance': 0.0},
    {'name': 'University of Abuja Mosque', 'address': 'Main Campus, Gwagwalada', 'lat': 8.9489, 'lng': 7.0776, 'distance': 0.0},
    {'name': 'Anambra Central Mosque', 'address': 'Awka, Anambra State', 'lat': 6.2104, 'lng': 7.0657, 'distance': 0.0},
    {'name': 'Kubwa Central Mosque', 'address': 'Kubwa, Bwari Area Council, Abuja', 'lat': 9.1667, 'lng': 7.3333, 'distance': 0.0},
    {'name': 'Garki Mosque', 'address': 'Garki, Abuja', 'lat': 9.0250, 'lng': 7.4833, 'distance': 0.0},
    {'name': 'Wuse Market Mosque', 'address': 'Wuse 2, Abuja', 'lat': 9.0820, 'lng': 7.4720, 'distance': 0.0},
    {'name': 'Maitama Mosque', 'address': 'Maitama, Abuja', 'lat': 9.0800, 'lng': 7.4900, 'distance': 0.0},
    {'name': 'Gwarinpa Mosque', 'address': 'Gwarinpa, Abuja', 'lat': 9.1000, 'lng': 7.4300, 'distance': 0.0},
    {'name': 'Nyanya Market Mosque', 'address': 'Nyanya, Abuja', 'lat': 8.9833, 'lng': 7.5333, 'distance': 0.0},
    {'name': 'Mararaba Mosque', 'address': 'Mararaba, Nasarawa', 'lat': 8.9833, 'lng': 7.5500, 'distance': 0.0},
    {'name': 'Lekki Central Mosque', 'address': 'Lekki Phase 1, Lagos', 'lat': 6.4540, 'lng': 3.5300, 'distance': 0.0},
    {'name': 'Ikeja Central Mosque', 'address': 'Ikeja, Lagos', 'lat': 6.6018, 'lng': 3.3515, 'distance': 0.0},
  ];

  double _calculateDistance(double lat, double lng) {
    if (_position == null) return 0;
    return Geolocator.distanceBetween(_position!.latitude, _position!.longitude, lat, lng) / 1000;
  }

  Future<void> _openInMaps(double lat, double lng, String name) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$name\nLat: $lat, Lng: $lng')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Mosque Finder')),
      body: Column(
        children: [
          // Location status
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFF1B5E20).withValues(alpha: 0.2), const Color(0xFF1B5E20).withValues(alpha: 0.05)],
              ),
            ),
            child: Column(
              children: [
                if (_loading || _searching)
                  const CircularProgressIndicator(color: Color(0xFF1B5E20))
                else
                  Icon(_position != null ? Icons.location_on : Icons.location_searching,
                      size: 32, color: const Color(0xFF1B5E20)),
                const SizedBox(height: 8),
                if (_status.isNotEmpty)
                  Text(_status, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: (_loading || _searching) ? null : _getLocation,
                      icon: const Icon(Icons.my_location),
                      label: Text(_position != null ? 'Refresh Location' : 'Find My Location'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (_position != null) ...[
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _searching ? null : _searchMosques,
                        icon: const Icon(Icons.search),
                        label: const Text('Search'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF1B5E20),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ],
                ),
                if (_position != null) ...[
                  const SizedBox(height: 8),
                  // Radius slider
                  Row(
                    children: [
                      const Text('Radius:', style: TextStyle(fontSize: 13)),
                      Expanded(
                        child: Slider(
                          value: _searchRadius,
                          min: 1.0,
                          max: 50.0,
                          divisions: 49,
                          label: '${_searchRadius.round()} km',
                          activeColor: const Color(0xFF1B5E20),
                          onChanged: (v) => setState(() => _searchRadius = v),
                        ),
                      ),
                      Text('${_searchRadius.round()} km', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Mosque list
          Expanded(
            child: _mosques.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.mosque, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 12),
                        Text(
                          _position == null
                              ? 'Tap "Find My Location" to search for mosques worldwide'
                              : 'No mosques found. Try increasing the radius.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _mosques.length,
                    itemBuilder: (context, index) {
                      final mosque = _mosques[index];
                      final distance = mosque['distance'] != null
                          ? (mosque['distance'] as double)
                          : _calculateDistance(mosque['lat'], mosque['lng']);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B5E20).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.mosque, color: Color(0xFF1B5E20), size: 24),
                          ),
                          title: Text(mosque['name'], style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(mosque['address'], style: theme.textTheme.bodySmall),
                              if (_position != null && distance > 0)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    distance < 1 ? '${(distance * 1000).round()} m away' : '${distance.toStringAsFixed(1)} km away',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: distance < 5 ? const Color(0xFF1B5E20) : Colors.grey[600],
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.directions, color: Color(0xFF1B5E20)),
                            onPressed: () => _openInMaps(
                              mosque['lat'] as double,
                              mosque['lng'] as double,
                              mosque['name'] as String,
                            ),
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
}
