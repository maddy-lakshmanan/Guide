import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Lesson Detail page with content display, video player, quiz interface
class LessonDetailPage extends StatefulWidget {
  final String lessonId;

  const LessonDetailPage({
    super.key,
    required this.lessonId,
  });

  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}

class _LessonDetailPageState extends State<LessonDetailPage> {
  int _currentSection = 0;
  bool _isPlaying = false;
  double _videoProgress = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lesson ${widget.lessonId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Video player section
          _buildVideoPlayer(),

          // Progress indicator
          LinearProgressIndicator(value: _currentSection / 5),

          // Content sections
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      height: 220,
      color: Colors.black,
      child: Stack(
        children: [
          // Video placeholder
          Center(
            child: _isPlaying
                ? const Text(
                    'Video Playing...',
                    style: TextStyle(color: Colors.white),
                  )
                : const Icon(
                    Icons.play_circle_outline,
                    size: 64,
                    color: Colors.white,
                  ),
          ),

          // Play/Pause button
          Center(
            child: IconButton(
              icon: Icon(
                _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                size: 64,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  _isPlaying = !_isPlaying;
                });
              },
            ),
          ),

          // Video controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Column(
                children: [
                  Slider(
                    value: _videoProgress,
                    onChanged: (value) {
                      setState(() {
                        _videoProgress = value;
                      });
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(_videoProgress * 300).toInt()}s / 300s',
                        style: const TextStyle(color: Colors.white),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.speed, color: Colors.white),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: const Icon(Icons.closed_caption, color: Colors.white),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: const Icon(Icons.fullscreen, color: Colors.white),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Attention indicator
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.visibility, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Focused',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Lesson info
          Text(
            'Introduction to Algebra',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Chip(label: Text('Mathematics')),
              SizedBox(width: 8),
              Chip(label: Text('Medium')),
              SizedBox(width: 8),
              Chip(label: Text('100 XP')),
            ],
          ),

          const SizedBox(height: 24),

          // Section tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSectionTab(0, 'Video', Icons.play_circle_outline),
                _buildSectionTab(1, 'Notes', Icons.description),
                _buildSectionTab(2, 'Quiz', Icons.quiz),
                _buildSectionTab(3, 'Practice', Icons.edit),
                _buildSectionTab(4, 'Summary', Icons.summarize),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section content
          _buildSectionContent(),
        ],
      ),
    );
  }

  Widget _buildSectionTab(int index, String label, IconData icon) {
    final isSelected = _currentSection == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 4),
            Text(label),
          ],
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _currentSection = index;
          });
        },
      ),
    );
  }

  Widget _buildSectionContent() {
    switch (_currentSection) {
      case 0:
        return _buildVideoSection();
      case 1:
        return _buildNotesSection();
      case 2:
        return _buildQuizSection();
      case 3:
        return _buildPracticeSection();
      case 4:
        return _buildSummarySection();
      default:
        return const SizedBox();
    }
  }

  Widget _buildVideoSection() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this video',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Text(
          'In this lesson, you will learn the fundamentals of algebra including variables, expressions, and basic equations.',
        ),
        SizedBox(height: 24),
        Text(
          'Key Concepts',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        Text('• Variables and constants'),
        Text('• Algebraic expressions'),
        Text('• Solving simple equations'),
        Text('• Order of operations'),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lesson Notes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'What is Algebra?',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Algebra is a branch of mathematics that uses symbols and letters to represent numbers and quantities in formulas and equations.',
                ),
                const SizedBox(height: 16),
                const Text(
                  'Variables',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Variables are symbols (usually letters) that represent unknown values. Common variables include x, y, and z.',
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download),
                  label: const Text('Download Notes'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quiz',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Question 1 of 5',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('What is the value of x in: 2x + 5 = 11?'),
                const SizedBox(height: 16),
                _buildQuizOption('A', '2'),
                _buildQuizOption('B', '3'),
                _buildQuizOption('C', '4'),
                _buildQuizOption('D', '5'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {},
                  child: const Text('Submit Answer'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuizOption(String letter, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: RadioListTile<String>(
        title: Text('$letter. $answer'),
        value: answer,
        groupValue: null,
        onChanged: (value) {},
      ),
    );
  }

  Widget _buildPracticeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Practice Problems',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _buildPracticeCard('Solve: x + 7 = 15', 'Easy'),
        _buildPracticeCard('Solve: 3x - 4 = 11', 'Medium'),
        _buildPracticeCard('Solve: 2(x + 3) = 14', 'Medium'),
        _buildPracticeCard('Solve: 4x - 2 = 2x + 10', 'Hard'),
      ],
    );
  }

  Widget _buildPracticeCard(String problem, String difficulty) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(problem),
        subtitle: Text(difficulty),
        trailing: const Icon(Icons.arrow_forward),
        onTap: () {},
      ),
    );
  }

  Widget _buildSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lesson Summary',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryItem('Watched', '5 min video', true),
                _buildSummaryItem('Read', '3 pages of notes', true),
                _buildSummaryItem('Completed', '5 quiz questions', false),
                _buildSummaryItem('Practiced', '4 problems', false),
                const Divider(height: 32),
                Row(
                  children: [
                    const Text('Progress: '),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LinearProgressIndicator(value: 0.4),
                    ),
                    const SizedBox(width: 8),
                    const Text('40%'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryItem(String label, String value, bool completed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            completed ? Icons.check_circle : Icons.circle_outlined,
            color: completed ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(value, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => context.pop(),
              child: const Text('Previous'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('Next'),
            ),
          ),
        ],
      ),
    );
  }
}
