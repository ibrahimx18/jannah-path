import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import '../services/hadith_library_service.dart';

class HadithLibraryScreen extends StatefulWidget {
  const HadithLibraryScreen({super.key});

  @override
  State<HadithLibraryScreen> createState() => _HadithLibraryScreenState();
}

class _HadithLibraryScreenState extends State<HadithLibraryScreen> {
  final _service = HadithLibraryService();
  final _searchController = TextEditingController();
  List<HadithEntry> _searchResults = [];
  bool _isSearching = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hadith Library'),
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _isSearching = value.isNotEmpty;
                  _searchResults = value.isNotEmpty
                      ? _service.searchHadiths(value)
                      : [];
                });
              },
              decoration: InputDecoration(
                hintText: 'Search hadiths...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isSearching
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _isSearching = false;
                            _searchResults = [];
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          // Content
          Expanded(
            child: _isSearching
                ? _buildSearchResults(theme)
                : _buildBooksList(theme),
          ),
        ],
      ),
    );
  }

  Widget _buildBooksList(ThemeData theme) {
    final books = _service.getBooks();
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookChaptersScreen(book: book),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    book.color.withOpacity(0.15),
                    theme.colorScheme.surface,
                  ],
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: book.color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        book.arabicName.substring(0, 1),
                        style: GoogleFonts.amiri(
                          fontSize: 24,
                          color: book.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          book.author,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '${book.totalHadiths} hadiths',
                              style: TextStyle(
                                fontSize: 12,
                                color: book.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: book.color),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(ThemeData theme) {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No hadiths found',
                style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('Try different keywords',
                style: theme.textTheme.bodySmall),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final hadith = _searchResults[index];
        return _buildHadithCard(theme, hadith);
      },
    );
  }

  Widget _buildHadithCard(ThemeData theme, HadithEntry hadith) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => HadithDetailScreen(hadith: hadith),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      hadith.bookName,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text('#${hadith.number}',
                      style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                hadith.englishText,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '— ${hadith.narrator}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookChaptersScreen extends StatelessWidget {
  final HadithBook book;
  const BookChaptersScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = HadithLibraryService();
    final chapters = service.getChapters(book.id);

    return Scaffold(
      appBar: AppBar(title: Text(book.name)),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [book.color.withOpacity(0.3), book.color.withOpacity(0.05)],
              ),
            ),
            child: Column(
              children: [
                Text(
                  book.arabicName,
                  style: GoogleFonts.amiri(fontSize: 32, color: book.color),
                ),
                const SizedBox(height: 4),
                Text(book.author, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text('${book.totalHadiths} hadiths',
                    style: TextStyle(color: book.color, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chapters.length,
              itemBuilder: (context, index) {
                final chapter = chapters[index];
                final hadiths = service.getHadithsByChapter(book.id, chapter);
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: book.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('${index + 1}',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: book.color)),
                      ),
                    ),
                    title: Text(chapter),
                    subtitle: hadiths.isNotEmpty
                        ? Text('${hadiths.length} hadiths')
                        : const Text('Browse chapters'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChapterHadithsScreen(
                            book: book,
                            chapter: chapter,
                            hadiths: hadiths,
                          ),
                        ),
                      );
                    },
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

class ChapterHadithsScreen extends StatelessWidget {
  final HadithBook book;
  final String chapter;
  final List<HadithEntry> hadiths;
  const ChapterHadithsScreen({
    super.key,
    required this.book,
    required this.chapter,
    required this.hadiths,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(chapter)),
      body: hadiths.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu_book, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('Full chapter available online', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'This chapter has ${book.totalHadiths} hadiths in the original collection. '
                      'A curated selection is available offline. More content will be added in future updates.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: hadiths.length,
              itemBuilder: (context, index) {
                final hadith = hadiths[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HadithDetailScreen(hadith: hadith),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('#${hadith.number}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: book.color)),
                              const Spacer(),
                              if (hadith.grade.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(hadith.grade,
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.green)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            hadith.englishText,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text('— ${hadith.narrator}',
                              style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class HadithDetailScreen extends StatelessWidget {
  final HadithEntry hadith;
  const HadithDetailScreen({super.key, required this.hadith});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shareText =
        '"${hadith.englishText}"\n\n${hadith.arabicText}\n\n— ${hadith.bookName} #${hadith.number}\nNarrator: ${hadith.narrator}\nGrade: ${hadith.grade}\n\nShared from Jannah Path';

    return Scaffold(
      appBar: AppBar(
        title: Text(hadith.bookName),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => Share.share(shareText),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book and chapter info
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hadith.bookName,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (hadith.chapter.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(hadith.chapter, style: theme.textTheme.bodySmall),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text('Hadith #${hadith.number}',
                          style: theme.textTheme.bodySmall),
                      const SizedBox(width: 12),
                      if (hadith.grade.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(hadith.grade,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.green)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Arabic text
            if (hadith.arabicText.isNotEmpty) ...[
              Text(
                hadith.arabicText,
                style: GoogleFonts.amiri(fontSize: 28, height: 1.8),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
            ],
            // English text
            Text(
              '"${hadith.englishText}"',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 18,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            // Narrator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.person, size: 16),
                  const SizedBox(width: 8),
                  Text('Narrated by: ${hadith.narrator}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
