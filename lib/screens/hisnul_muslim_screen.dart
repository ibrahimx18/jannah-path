import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../services/dua_service.dart';

class HisnulMuslimScreen extends StatefulWidget {
  const HisnulMuslimScreen({super.key});

  @override
  State<HisnulMuslimScreen> createState() => _HisnulMuslimScreenState();
}

class _HisnulMuslimScreenState extends State<HisnulMuslimScreen> {
  final DuaService _duaService = DuaService();
  late List<String> _categories;
  late List<Map<String, dynamic>> _allDuas;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _showFavorites = false;
  Set<String> _favorites = {};

  // Category icons mapping
  static const Map<String, IconData> _categoryIcons = {
    'Morning & Evening': Iconsax.sun_1,
    'Protection': Iconsax.shield,
    'Anxiety & Distress': Iconsax.personalcard,
    'Provision (Rizq)': Iconsax.briefcase,
    'Forgiveness & Repentance': Iconsax.heart,
    'Gratitude & Praise': Iconsax.like,
    'Debt & Financial': Iconsax.wallet,
    'Food & Drink': Iconsax.cup,
    'Sleep & Night': Iconsax.moon,
    'Family & Children': Iconsax.people,
    'Anger & Character': Iconsax.magic_star,
    'Prayer & Worship': Iconsax.building_3,
    'Knowledge & Guidance': Iconsax.book_1,
    'Health & Sickness': Iconsax.heart,
    'Travel': Iconsax.car,
  };

  // Category colors
  static const Map<String, Color> _categoryColors = {
    'Morning & Evening': Color(0xFF1565C0),
    'Protection': Color(0xFF1B5E20),
    'Anxiety & Distress': Color(0xFF6A1B9A),
    'Provision (Rizq)': Color(0xFFE65100),
    'Forgiveness & Repentance': Color(0xFFC62828),
    'Gratitude & Praise': Color(0xFFF9A825),
    'Debt & Financial': Color(0xFF455A64),
    'Food & Drink': Color(0xFF795548),
    'Sleep & Night': Color(0xFF283593),
    'Family & Children': Color(0xFF00838F),
    'Anger & Character': Color(0xFFAD1457),
    'Prayer & Worship': Color(0xFF1B5E20),
    'Knowledge & Guidance': Color(0xFF0277BD),
    'Health & Sickness': Color(0xFF2E7D32),
    'Travel': Color(0xFF558B2F),
  };

  @override
  void initState() {
    super.initState();
    _categories = _duaService.getCategories();
    _allDuas = _duaService.allDuas;
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    // Favorites stored via SharedPreferences key pattern
    // For simplicity, we keep them in memory for this session
    // In production, we'd use SharedPreferences
  }

  List<Map<String, dynamic>> get _filteredDuas {
    var duas = _allDuas;

    if (_selectedCategory != 'All') {
      duas = duas.where((d) => d['category'] == _selectedCategory).toList();
    }

    if (_showFavorites) {
      duas = duas.where((d) => _favorites.contains(d['arabic'])).toList();
    }

    if (_searchQuery.isNotEmpty) {
      duas = duas.where((d) {
        final translation = (d['translation'] ?? '').toString().toLowerCase();
        final category = (d['category'] ?? '').toString().toLowerCase();
        final source = (d['source'] ?? '').toString().toLowerCase();
        final benefit = (d['benefit'] ?? '').toString().toLowerCase();
        final q = _searchQuery.toLowerCase();
        return translation.contains(q) || category.contains(q) || source.contains(q) || benefit.contains(q);
      }).toList();
    }

    return duas;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hisnul Muslim'),
              Text('Fortress of the Muslim', style: TextStyle(fontSize: 12)),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(110),
            child: Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search duas...',
                      prefixIcon: const Icon(Iconsax.search_normal, size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Iconsax.close_circle, size: 20),
                              onPressed: () => setState(() => _searchQuery = ''),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      isDense: true,
                    ),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  ),
                ),
                // Tabs
                TabBar(
                  tabs: [
                    Tab(
                      icon: Icon(_showFavorites ? Iconsax.heart : Iconsax.category, size: 18),
                      text: _showFavorites ? 'Favorites' : 'Categories',
                    ),
                    const Tab(
                      icon: Icon(Iconsax.category, size: 18),
                      text: 'All Duas',
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                _showFavorites ? Iconsax.heart : Iconsax.heart,
                color: _showFavorites ? Colors.red : null,
              ),
              onPressed: () => setState(() => _showFavorites = !_showFavorites),
              tooltip: 'Toggle favorites',
            ),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Categories
            _buildCategoriesView(theme),
            // Tab 2: All Duas
            _buildAllDuasView(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesView(ThemeData theme) {
    if (_showFavorites) {
      final favDuas = _allDuas.where((d) => _favorites.contains(d['arabic'])).toList();
      if (favDuas.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.heart, size: 64, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3)),
              const SizedBox(height: 16),
              Text('No favorites yet', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('Tap the heart icon on any dua to save it here',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }
      return _buildDuaList(favDuas, theme);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        final count = _allDuas.where((d) => d['category'] == category).length;
        final icon = _categoryIcons[category] ?? Iconsax.bookmark;
        final color = _categoryColors[category] ?? theme.colorScheme.primary;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color),
            ),
            title: Text(
              category,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text('$count dua${count > 1 ? 's' : ''}'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 13,
                ),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _CategoryDetailScreen(
                    category: category,
                    duas: _allDuas.where((d) => d['category'] == category).toList(),
                    color: color,
                    icon: icon,
                    favorites: _favorites,
                    onFavoriteToggle: (arabic) => setState(() {
                      if (_favorites.contains(arabic)) {
                        _favorites.remove(arabic);
                      } else {
                        _favorites.add(arabic);
                      }
                    }),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildAllDuasView(ThemeData theme) {
    final duas = _filteredDuas;
    if (duas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.search_normal, size: 64, color: theme.colorScheme.onSurfaceVariant.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('No duas found', style: theme.textTheme.titleMedium),
          ],
        ),
      );
    }
    return _buildDuaList(duas, theme);
  }

  Widget _buildDuaList(List<Map<String, dynamic>> duas, ThemeData theme) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: duas.length,
      itemBuilder: (context, index) {
        final dua = duas[index];
        final category = dua['category'] as String;
        final color = _categoryColors[category] ?? theme.colorScheme.primary;
        final isFavorite = _favorites.contains(dua['arabic']);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Category badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_categoryIcons[category] ?? Iconsax.bookmark, size: 14, color: color),
                          const SizedBox(width: 4),
                          Text(
                            category,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        isFavorite ? Iconsax.heart : Iconsax.heart,
                        size: 20,
                        color: isFavorite ? Colors.red : theme.colorScheme.onSurfaceVariant,
                      ),
                      onPressed: () {
                        setState(() {
                          if (isFavorite) {
                            _favorites.remove(dua['arabic']);
                          } else {
                            _favorites.add(dua['arabic']);
                          }
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    IconButton(
                      icon: const Icon(Iconsax.share, size: 18),
                      onPressed: () {
                        final shareText = '${dua['arabic']}\n\n${dua['translation']}\n\n— ${dua['source']}\n\nShared from Jannah Path';
                        Share.share(shareText);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Arabic text
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    dua['arabic'] as String,
                    style: GoogleFonts.amiri(
                      fontSize: 24,
                      height: 2.0,
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                ),
                const SizedBox(height: 12),
                // Translation
                Text(
                  dua['translation'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 8),
                // Source
                Row(
                  children: [
                    Icon(Iconsax.book_1, size: 14, color: theme.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        dua['source'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
                // Benefit
                if (dua['benefit'] != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withOpacity(0.15)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Iconsax.lamp, size: 16, color: color),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dua['benefit'] as String,
                            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// Category detail screen
class _CategoryDetailScreen extends StatelessWidget {
  final String category;
  final List<Map<String, dynamic>> duas;
  final Color color;
  final IconData icon;
  final Set<String> favorites;
  final Function(String) onFavoriteToggle;

  const _CategoryDetailScreen({
    required this.category,
    required this.duas,
    required this.color,
    required this.icon,
    required this.favorites,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(category),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.share),
            onPressed: () {
              final allDuasText = duas.map((d) =>
                '${d['arabic']}\n${d['translation']}\n— ${d['source']}'
              ).join('\n\n---\n\n');
              Share.share('$category\n\n$allDuasText\n\nShared from Jannah Path');
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: duas.length,
        itemBuilder: (context, index) {
          final dua = duas[index];
          final isFavorite = favorites.contains(dua['arabic']);

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Dua number
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withOpacity(0.15),
                        ),
                        child: Center(
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(
                          isFavorite ? Iconsax.heart : Iconsax.heart,
                          size: 20,
                          color: isFavorite ? Colors.red : theme.colorScheme.onSurfaceVariant,
                        ),
                        onPressed: () => onFavoriteToggle(dua['arabic']),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      IconButton(
                        icon: const Icon(Iconsax.share, size: 18),
                        onPressed: () {
                          final shareText = '${dua['arabic']}\n\n${dua['translation']}\n\n— ${dua['source']}\n\nShared from Jannah Path';
                          Share.share(shareText);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Arabic
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      dua['arabic'] as String,
                      style: GoogleFonts.amiri(
                        fontSize: 24,
                        height: 2.0,
                      ),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Translation
                  Text(
                    dua['translation'] as String,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 8),
                  // Source
                  Row(
                    children: [
                      Icon(Iconsax.book_1, size: 14, color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        dua['source'] as String,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  // Benefit
                  if (dua['benefit'] != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withOpacity(0.15)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Iconsax.lamp, size: 16, color: color),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              dua['benefit'] as String,
                              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
