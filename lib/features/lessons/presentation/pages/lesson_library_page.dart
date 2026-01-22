import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Lesson Library page with list, filters, search, and categories
class LessonLibraryPage extends StatefulWidget {
  const LessonLibraryPage({super.key});

  @override
  State<LessonLibraryPage> createState() => _LessonLibraryPageState();
}

class _LessonLibraryPageState extends State<LessonLibraryPage> {
  String _selectedSubject = 'All';
  String _selectedDifficulty = 'All';
  bool _isGridView = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lesson Library'),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search lessons...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('Subject'),
                const SizedBox(width: 8),
                _buildFilterChip('Difficulty'),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Completed'),
                  selected: false,
                  onSelected: (selected) {},
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('In Progress'),
                  selected: false,
                  onSelected: (selected) {},
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Lesson list/grid
          Expanded(
            child: _isGridView
                ? _buildGridView()
                : _buildListView(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return FilterChip(
      label: Text(label),
      selected: false,
      onSelected: (selected) {
        _showFilterDialog(label);
      },
    );
  }

  void _showFilterDialog(String filterType) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filter by $filterType'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (filterType == 'Subject') ...[
              _buildFilterOption('All'),
              _buildFilterOption('Mathematics'),
              _buildFilterOption('Science'),
              _buildFilterOption('English'),
              _buildFilterOption('History'),
            ] else ...[
              _buildFilterOption('All'),
              _buildFilterOption('Easy'),
              _buildFilterOption('Medium'),
              _buildFilterOption('Hard'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterOption(String option) {
    return RadioListTile<String>(
      title: Text(option),
      value: option,
      groupValue: _selectedSubject,
      onChanged: (value) {
        setState(() {
          _selectedSubject = value!;
        });
        Navigator.pop(context);
      },
    );
  }

  Widget _buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 10, // Mock data
      itemBuilder: (context, index) {
        return _buildLessonCard(
          'Lesson ${index + 1}',
          'Mathematics',
          'Introduction to topic ${index + 1}',
          '25 min',
          '100 XP',
          0.5 + (index % 5) / 10,
          Colors.blue,
        );
      },
    );
  }

  Widget _buildListView() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10, // Mock data
      itemBuilder: (context, index) {
        return _buildLessonListTile(
          'Lesson ${index + 1}',
          'Mathematics',
          'Introduction to topic ${index + 1}',
          '25 min',
          '100 XP',
          0.5 + (index % 5) / 10,
          Colors.blue,
        );
      },
    );
  }

  Widget _buildLessonCard(
    String title,
    String subject,
    String description,
    String duration,
    String xp,
    double progress,
    Color color,
  ) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/lessons/lesson_${title.split(' ').last}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Container(
              height: 120,
              color: color.withOpacity(0.2),
              child: Center(
                child: Icon(
                  Icons.play_circle_outline,
                  size: 48,
                  color: color,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subject badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      subject,
                      style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Title
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Duration and XP
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 14),
                      const SizedBox(width: 4),
                      Text(duration, style: const TextStyle(fontSize: 12)),
                      const Spacer(),
                      const Icon(Icons.stars, size: 14),
                      const SizedBox(width: 4),
                      Text(xp, style: const TextStyle(fontSize: 12)),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Progress bar
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 4),
                  Text(
                    '${(progress * 100).toInt()}% Complete',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonListTile(
    String title,
    String subject,
    String description,
    String duration,
    String xp,
    double progress,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.play_circle_outline,
            size: 32,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(description),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    subject,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.access_time, size: 14),
                const SizedBox(width: 4),
                Text(duration, style: const TextStyle(fontSize: 12)),
                const SizedBox(width: 12),
                const Icon(Icons.stars, size: 14),
                const SizedBox(width: 4),
                Text(xp, style: const TextStyle(fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress),
            const SizedBox(height: 4),
            Text(
              '${(progress * 100).toInt()}% Complete',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/lessons/lesson_${title.split(' ').last}'),
      ),
    );
  }
}
