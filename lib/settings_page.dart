import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/material.dart';
import 'services/prayer_time_service.dart';
import 'services/widget_service.dart';
import 'services/prayer_notification_service.dart';

class SettingsPage extends StatefulWidget {
  final PrayerTimeService prayerService;
  final Function(String) onCityChanged;
  final String? selectedCity;
  final Function onColorChanged;

  const SettingsPage({
    super.key,
    required this.prayerService,
    required this.onCityChanged,
    this.selectedCity,
    required this.onColorChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String? _currentCity;
  bool _loading = false;
  List<String> _nigerianStates = [];
  List<String> _internationalCities = [];
  int _selectedColor = 0xFF1B5E20;
  int _selectedTextSize = 1; // 0=Small, 1=Medium, 2=Large, 3=Extra Large
  bool _notificationsEnabled = true;
  bool _testingNotif = false;
  
  // Search state
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _currentCity = widget.selectedCity;
    _nigerianStates = PrayerTimeService.nigerianStates.keys.toList()..sort();
    _internationalCities = PrayerTimeService.internationalCities.keys.toList()..sort();
    _loadColor();
    _loadTextSize();
    _loadNotificationSetting();
  }

  Future<void> _loadNotificationSetting() async {
    final enabled = await PrayerNotificationService.isNotificationEnabled();
    setState(() {
      _notificationsEnabled = enabled;
    });
  }

  Future<void> _loadColor() async {
    _selectedColor = await WidgetService.getWidgetColor();
    setState(() {});
  }

  Future<void> _loadTextSize() async {
    _selectedTextSize = await WidgetService.getWidgetTextSize();
    setState(() {});
  }

  Future<void> _selectTextSize(int size) async {
    await WidgetService.setWidgetTextSize(size);
    setState(() {
      _selectedTextSize = size;
    });
    await WidgetService.refreshWidget();
  }

  Future<void> _selectColor(int colorValue) async {
    await WidgetService.setWidgetColor(colorValue);
    setState(() {
      _selectedColor = colorValue;
    });
    // Lightweight refresh — just tells widget to re-read SharedPreferences
    await WidgetService.refreshWidget();
    widget.onColorChanged();
  }

  Future<void> _selectNigerianState(String stateName) async {
    setState(() => _loading = true);
    
    await widget.prayerService.saveCity(stateName);
    final times = await widget.prayerService.getPrayerTimesForState(stateName);
    await widget.onCityChanged(stateName);
    
    setState(() {
      _currentCity = stateName;
      _loading = false;
    });
  }

  Future<void> _selectInternationalCity(String cityLabel) async {
    setState(() => _loading = true);
    
    final coords = PrayerTimeService.internationalCities[cityLabel];
    if (coords != null) {
      await widget.prayerService.getPrayerTimesForCustomCity(cityLabel, coords['lat']!, coords['lng']!);
      await widget.onCityChanged(cityLabel);
    }
    
    setState(() {
      _currentCity = cityLabel;
      _loading = false;
    });
  }

  Future<void> _searchCity(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _searching = false;
      });
      return;
    }
    
    setState(() => _searching = true);
    
    final results = await widget.prayerService.searchCity(query);
    
    setState(() {
      _searchResults = results;
      _searching = false;
    });
  }

  Future<void> _selectSearchResult(Map<String, dynamic> result) async {
    setState(() => _loading = true);
    
    final city = result['city'] as String;
    final country = result['country'] as String;
    final lat = result['lat'] as double;
    final lng = result['lng'] as double;
    
    String label = city;
    if (country.isNotEmpty) label = '$city, $country';
    
    await widget.prayerService.getPrayerTimesForCustomCity(label, lat, lng);
    await widget.onCityChanged(label);
    
    setState(() {
      _currentCity = label;
      _loading = false;
      _searchResults = [];
      _searchController.clear();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : DefaultTabController(
              length: 6,
              child: Column(
                children: [
                  // Current city banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: theme.colorScheme.primaryContainer,
                    child: Row(
                      children: [
                        Icon(Iconsax.location, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Current: ${_currentCity ?? "Not selected"}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Tabs
                  TabBar(
                    isScrollable: true,
                    tabs: [
                      Tab(icon: Icon(Iconsax.notification, size: 18), text: 'Alerts'),
                      Tab(icon: Icon(Iconsax.text, size: 18), text: 'Text Size'),
                      Tab(icon: Icon(Iconsax.color_swatch, size: 18), text: 'Color'),
                      Tab(icon: Icon(Iconsax.search_normal, size: 18), text: 'Search'),
                      Tab(icon: Icon(Iconsax.global, size: 18), text: 'World'),
                      Tab(icon: Icon(Iconsax.flag, size: 18), text: 'Nigeria'),
                    ],
                  ),
                  
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildAlertsTab(theme),
                        _buildTextSizeTab(theme),
                        _buildColorTab(theme),
                        _buildSearchTab(theme),
                        _buildInternationalTab(theme),
                        _buildNigeriaTab(theme),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAlertsTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Prayer Notifications',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Get a notification with vibration when each prayer time arrives',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        
        Card(
          child: SwitchListTile(
            secondary: Icon(
              _notificationsEnabled ? Iconsax.notification_1 : Iconsax.notification,
              color: _notificationsEnabled ? theme.colorScheme.primary : null,
            ),
            title: const Text('Prayer Alerts'),
            subtitle: Text(
              _notificationsEnabled 
                ? 'On — your phone will vibrate at each prayer time' 
                : 'Off — no notifications',
            ),
            value: _notificationsEnabled,
            onChanged: (value) async {
              await PrayerNotificationService.setNotificationEnabled(value);
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
        ),
        
        const SizedBox(height: 16),
        
        if (_notificationsEnabled) ...[
          Card(
            child: ListTile(
              leading: const Icon(Iconsax.vibe_vibe),
              title: const Text('Vibration Pattern'),
              subtitle: const Text('Vibrate-pause-vibrate-pause-vibrate'),
              trailing: _testingNotif
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton(
                      onPressed: () async {
                        setState(() => _testingNotif = true);
                        await PrayerNotificationService.sendTestNotification();
                        setState(() => _testingNotif = false);
                        if (theme == theme) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Test notification sent! Check your notifications.'),
                              duration: Duration(seconds: 3),
                            ),
                          );
                        }
                      },
                      child: const Text('Test'),
                    ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Iconsax.information, color: theme.colorScheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'How it works',
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '• Prayers are scheduled as exact alarms — they fire even when the app is closed\n'
                  '• When a prayer time arrives, your phone vibrates and shows a notification\n'
                  '• Prayers are re-scheduled automatically each day\n'
                  '• Make sure notifications are allowed in your phone settings',
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextSizeTab(ThemeData theme) {
    final sizeOptions = [
      {'label': 'Small', 'value': 0, 'icon': Iconsax.text, 'desc': 'Compact — good for small widgets'},
      {'label': 'Medium', 'value': 1, 'icon': Iconsax.text, 'desc': 'Balanced — works on most phones'},
      {'label': 'Large', 'value': 2, 'icon': Iconsax.text, 'desc': 'Easy to read — good for Redmi/Samsung'},
      {'label': 'Extra Large', 'value': 3, 'icon': Iconsax.text, 'desc': 'Maximum size — tablets & foldables'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Widget Text Size',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose how big the text appears on your home screen widget',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        ...sizeOptions.map((opt) {
          final isSelected = _selectedTextSize == opt['value'];
          return Card(
            color: isSelected ? theme.colorScheme.primaryContainer : null,
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                opt['icon'] as IconData,
                size: 18 + (opt['value'] as int) * 8.0,
                color: isSelected ? theme.colorScheme.primary : null,
              ),
              title: Text(
                opt['label'] as String,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 14 + (opt['value'] as int) * 2.0,
                ),
              ),
              subtitle: Text(opt['desc'] as String),
              trailing: isSelected
                  ? Icon(Iconsax.tick_circle, color: theme.colorScheme.primary)
                  : null,
              onTap: () => _selectTextSize(opt['value'] as int),
            ),
          );
        }),
        const SizedBox(height: 20),
        // Live preview
        Text(
          'Preview',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Color(_selectedColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _buildTextSizePreview(),
        ),
      ],
    );
  }

  Widget _buildTextSizePreview() {
    // Scale factors for preview based on selected size
    final scales = [0.7, 1.0, 1.4, 1.8];
    final s = scales[_selectedTextSize];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Daily Quran', style: TextStyle(color: Colors.white, fontSize: 12 * s, fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('الفجر · 5:30 AM', style: TextStyle(color: Colors.green[100], fontSize: 10 * s, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        Container(height: 1, color: Colors.white24),
        const SizedBox(height: 6),
        Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', style: TextStyle(color: Colors.white, fontSize: 9 * s)),
        const SizedBox(height: 3),
        Text('In the name of Allah, the Most Gracious', style: TextStyle(color: Colors.green[100], fontSize: 7 * s)),
        const SizedBox(height: 2),
        Text('Al-Fatiha 1:1', style: TextStyle(color: Colors.green[200], fontSize: 6 * s)),
        const SizedBox(height: 6),
        Text('رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً', style: TextStyle(color: Colors.green[50], fontSize: 8 * s)),
        const SizedBox(height: 2),
        Text('Our Lord, give us good in this world...', style: TextStyle(color: Colors.green[100], fontSize: 6 * s)),
        Text('Quran 2:201', style: TextStyle(color: Colors.green[200], fontSize: 5 * s)),
      ],
    );
  }

  Widget _buildColorTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Widget Background Color',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Pick a color for your home screen widget',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: WidgetService.widgetColors.length,
          itemBuilder: (context, index) {
            final entry = WidgetService.widgetColors.entries.elementAt(index);
            final name = entry.key;
            final color = entry.value;
            final isSelected = _selectedColor == color;
            
            return GestureDetector(
              onTap: () => _selectColor(color),
              child: Container(
                decoration: BoxDecoration(
                  color: Color(color),
                  borderRadius: BorderRadius.circular(12),
                  border: isSelected 
                      ? Border.all(color: Colors.white, width: 3)
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isSelected)
                      const Icon(Iconsax.tick_circle, color: Colors.white, size: 28),
                    const SizedBox(height: 4),
                    Text(
                      name.replaceAll(' (Default)', ''),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        // Preview
        Text(
          'Preview',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Color(_selectedColor),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Daily Quran', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('الفجر · 5:30 AM', style: TextStyle(color: Colors.green[100], fontSize: 14, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              Container(height: 1, color: Colors.white24),
              const SizedBox(height: 8),
              Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', style: TextStyle(color: Colors.white, fontSize: 16)),
              const SizedBox(height: 4),
              Text('In the name of Allah, the Most Gracious', style: TextStyle(color: Colors.green[100], fontSize: 13)),
              const SizedBox(height: 2),
              Text('Al-Fatiha 1:1', style: TextStyle(color: Colors.green[200], fontSize: 12)),
              const SizedBox(height: 8),
              Text('Actions are judged by intentions.', style: TextStyle(color: Colors.green[50], fontSize: 13)),
              Text('Sahih Bukhari', style: TextStyle(color: Colors.green[100], fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildSearchTab(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Search any city worldwide',
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Type a city name — e.g. Mecca, Medina, Istanbul, London',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Enter city name...',
              prefixIcon: const Icon(Iconsax.search_normal),
              border: const OutlineInputBorder(),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Iconsax.close_circle),
                      onPressed: () {
                        _searchController.clear();
                        _searchCity('');
                      },
                    )
                  : null,
            ),
            onChanged: (value) {
              Future.delayed(const Duration(milliseconds: 800), () {
                if (_searchController.text == value) {
                  _searchCity(value);
                }
              });
            },
            onSubmitted: _searchCity,
          ),
          
          const SizedBox(height: 16),
          
          if (_searching)
            const Center(child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ))
          else if (_searchResults.isEmpty && _searchController.text.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No results. Try a different spelling.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _searchResults.length,
                itemBuilder: (context, index) {
                  final result = _searchResults[index];
                  final city = result['city'] as String;
                  final country = result['country'] as String;
                  final state = result['state'] as String;
                  
                  String subtitle = country;
                  if (state.isNotEmpty && state != city) {
                    subtitle = '$state, $country';
                  }
                  
                  final isSelected = _currentCity == '$city, $country';
                  
                  return Card(
                    color: isSelected ? theme.colorScheme.primaryContainer : null,
                    child: ListTile(
                      leading: Icon(
                        isSelected ? Iconsax.tick_circle : Iconsax.global,
                        color: isSelected ? theme.colorScheme.primary : null,
                      ),
                      title: Text(city),
                      subtitle: Text(subtitle),
                      onTap: () => _selectSearchResult(result),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildInternationalTab(ThemeData theme) {
    // Group by region
    final regions = <String, List<String>>{};
    for (final city in _internationalCities) {
      final parts = city.split(', ');
      final country = parts.length > 1 ? parts.last : 'Other';
      regions.putIfAbsent(country, () => []);
      regions[country]!.add(city);
    }
    final sortedCountries = regions.keys.toList()..sort();
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Popular Cities Worldwide',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          'Quick-select major cities across the world',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...sortedCountries.map((country) {
          final cities = regions[country]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Text(
                  country,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              ...cities.map((cityLabel) {
                final isSelected = cityLabel == _currentCity;
                return Card(
                  color: isSelected ? theme.colorScheme.primaryContainer : null,
                  margin: const EdgeInsets.only(bottom: 4),
                  child: ListTile(
                    dense: true,
                    leading: Icon(
                      isSelected ? Iconsax.tick_circle : Iconsax.building,
                      color: isSelected ? theme.colorScheme.primary : null,
                      size: 20,
                    ),
                    title: Text(cityLabel.split(', ').first),
                    onTap: () => _selectInternationalCity(cityLabel),
                  ),
                );
              }),
            ],
          );
        }),
      ],
    );
  }
  
  Widget _buildNigeriaTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Select your state (capital city)',
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ..._nigerianStates.map((stateName) {
          final isSelected = stateName == _currentCity;
          return Card(
            color: isSelected ? theme.colorScheme.primaryContainer : null,
            child: ListTile(
              leading: Icon(
                isSelected ? Iconsax.tick_circle : Iconsax.building,
                color: isSelected ? theme.colorScheme.primary : null,
              ),
              title: Text(stateName),
              onTap: () => _selectNigerianState(stateName),
            ),
          );
        }).toList(),
      ],
    );
  }
}
