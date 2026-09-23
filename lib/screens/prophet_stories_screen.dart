import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/prophet_stories_service.dart';

class ProphetStoriesScreen extends StatefulWidget {
  const ProphetStoriesScreen({super.key});

  @override
  State<ProphetStoriesScreen> createState() => _ProphetStoriesScreenState();
}

class _ProphetStoriesScreenState extends State<ProphetStoriesScreen> {
  final ProphetStoriesService _service = ProphetStoriesService();
  List<ProphetStory> _stories = [];
  List<ProphetStory> _filtered = [];
  bool _loading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stories = _service.getAllStories();
    _filtered = _stories;
    setState(() => _loading = false);
  }

  void _filter(String query) {
    setState(() {
      _filtered = query.isEmpty
          ? _stories
          : _stories
              .where((s) =>
                  s.name.toLowerCase().contains(query.toLowerCase()) ||
                  s.title.toLowerCase().contains(query.toLowerCase()))
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stories of the Prophets'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _filter,
              decoration: InputDecoration(
                hintText: 'Search prophets...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final story = _filtered[index];
                return _buildStoryCard(context, theme, story, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCard(
      BuildContext context, ThemeData theme, ProphetStory story, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StoryDetailScreen(story: story),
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
                story.color.withOpacity(0.15),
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
                  color: story.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: story.color,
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
                      story.name,
                      style: GoogleFonts.amiri(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      story.title,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: story.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        story.era,
                        style: TextStyle(
                          fontSize: 11,
                          color: story.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class StoryDetailScreen extends StatelessWidget {
  final ProphetStory story;

  const StoryDetailScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(story.name),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    story.color.withOpacity(0.3),
                    story.color.withOpacity(0.05),
                  ],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: story.color.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: story.color, width: 2),
                    ),
                    child: Center(
                      child: Text(
                        story.arabicName,
                        style: GoogleFonts.amiri(
                          fontSize: 28,
                          color: story.color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    story.name,
                    style: GoogleFonts.amiri(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    story.era,
                    style: TextStyle(
                      fontSize: 14,
                      color: story.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    story.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Key lessons
                  if (story.lessons.isNotEmpty) ...[
                    _buildSectionHeader(theme, 'Key Lessons', Icons.lightbulb),
                    ...story.lessons.map((lesson) => _buildLessonItem(theme, lesson)),
                    const SizedBox(height: 24),
                  ],
                  // Story sections
                  ...story.sections.map((section) => _buildSection(theme, section)),
                  const SizedBox(height: 32),
                  // Quran references
                  if (story.quranReferences.isNotEmpty) ...[
                    _buildSectionHeader(theme, 'Quran References', Icons.book),
                    ...story.quranReferences.map((ref) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer
                                  .withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              ref,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(height: 24),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: story.color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: story.color,
          ),
        ),
      ],
    );
  }

  Widget _buildLessonItem(ThemeData theme, String lesson) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 18, color: story.color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(lesson, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(ThemeData theme, StorySection section) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section.heading,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: story.color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.body,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
          ),
        ],
      ),
    );
  }
}
