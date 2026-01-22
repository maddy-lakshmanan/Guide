import 'package:flutter/material.dart';

/// Teacher Portal page with class management, assignments, and grading
class TeacherPortalPage extends StatefulWidget {
  const TeacherPortalPage({super.key});

  @override
  State<TeacherPortalPage> createState() => _TeacherPortalPageState();
}

class _TeacherPortalPageState extends State<TeacherPortalPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedClass = 'Math 101';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Portal'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Classes', icon: Icon(Icons.class_)),
            Tab(text: 'Students', icon: Icon(Icons.people)),
            Tab(text: 'Assignments', icon: Icon(Icons.assignment)),
            Tab(text: 'Analytics', icon: Icon(Icons.analytics)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildClassesTab(),
          _buildStudentsTab(),
          _buildAssignmentsTab(),
          _buildAnalyticsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildClassesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Active classes
        Text(
          'My Classes',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        _buildClassCard(
          'Mathematics 101',
          'Grade 10',
          32,
          Colors.blue,
        ),
        const SizedBox(height: 12),
        _buildClassCard(
          'Algebra II',
          'Grade 11',
          28,
          Colors.green,
        ),
        const SizedBox(height: 12),
        _buildClassCard(
          'Geometry',
          'Grade 9',
          30,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildClassCard(String name, String grade, int students, Color color) {
    return Card(
      child: InkWell(
        onTap: () => _showClassDetails(name),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withOpacity(0.2),
                    child: Icon(Icons.class_, color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(grade),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildClassStat(Icons.people, '$students students'),
                  const SizedBox(width: 24),
                  _buildClassStat(Icons.assignment, '8 assignments'),
                  const SizedBox(width: 24),
                  _buildClassStat(Icons.trending_up, '87% avg'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildStudentsTab() {
    return Column(
      children: [
        // Class selector
        Padding(
          padding: const EdgeInsets.all(16),
          child: DropdownButtonFormField<String>(
            value: _selectedClass,
            decoration: const InputDecoration(
              labelText: 'Select Class',
              border: OutlineInputBorder(),
            ),
            items: ['Math 101', 'Algebra II', 'Geometry']
                .map((name) => DropdownMenuItem(
                      value: name,
                      child: Text(name),
                    ))
                .toList(),
            onChanged: (value) {
              setState(() {
                _selectedClass = value!;
              });
            },
          ),
        ),

        // Student list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 10,
            itemBuilder: (context, index) {
              return _buildStudentCard(
                'Student ${index + 1}',
                'Level ${12 + index}',
                85 + index,
                index % 2 == 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(String name, String level, int score, bool needsAttention) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: needsAttention ? Colors.orange[100] : Colors.blue[100],
          child: Icon(
            Icons.person,
            color: needsAttention ? Colors.orange : Colors.blue,
          ),
        ),
        title: Text(name),
        subtitle: Text(level),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$score%',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: score >= 80 ? Colors.green : Colors.orange,
              ),
            ),
            if (needsAttention)
              const Text(
                'Needs Attention',
                style: TextStyle(fontSize: 10, color: Colors.orange),
              ),
          ],
        ),
        onTap: () => _showStudentDetails(name),
      ),
    );
  }

  Widget _buildAssignmentsTab() {
    return Column(
      children: [
        // Assignment filters
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedClass,
                  decoration: const InputDecoration(
                    labelText: 'Class',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Math 101', 'Algebra II', 'Geometry']
                      .map((name) => DropdownMenuItem(
                            value: name,
                            child: Text(name),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedClass = value!;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: 'All',
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: ['All', 'Active', 'Draft', 'Closed']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) {},
                ),
              ),
            ],
          ),
        ),

        // Assignment list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 8,
            itemBuilder: (context, index) {
              return _buildAssignmentCard(
                'Assignment ${index + 1}',
                'Due in ${3 + index} days',
                20 + (index * 3),
                32,
                index % 3 == 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAssignmentCard(
    String title,
    String dueDate,
    int submitted,
    int total,
    bool isDraft,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showAssignmentDetails(title),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isDraft)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Draft',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(dueDate, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: submitted / total,
                      backgroundColor: Colors.grey[300],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$submitted/$total',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Class selector
        DropdownButtonFormField<String>(
          value: _selectedClass,
          decoration: const InputDecoration(
            labelText: 'Select Class',
            border: OutlineInputBorder(),
          ),
          items: ['Math 101', 'Algebra II', 'Geometry']
              .map((name) => DropdownMenuItem(
                    value: name,
                    child: Text(name),
                  ))
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedClass = value!;
            });
          },
        ),
        const SizedBox(height: 24),

        // Key metrics
        _buildKeyMetrics(),
        const SizedBox(height: 24),

        // Engagement trends
        _buildEngagementCard(),
        const SizedBox(height: 24),

        // Performance breakdown
        _buildPerformanceCard(),
        const SizedBox(height: 24),

        // Reports
        _buildReportsCard(),
      ],
    );
  }

  Widget _buildKeyMetrics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Key Metrics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetric('Avg Score', '87%', Icons.trending_up, Colors.green),
                _buildMetric('Completion', '92%', Icons.check_circle, Colors.blue),
                _buildMetric('Attention', '79%', Icons.visibility, Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildEngagementCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Engagement Trend',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: Center(
                child: Text(
                  'Chart coming soon',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance by Topic',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildTopicProgress('Algebra', 0.92, Colors.blue),
            const SizedBox(height: 12),
            _buildTopicProgress('Geometry', 0.85, Colors.green),
            const SizedBox(height: 12),
            _buildTopicProgress('Trigonometry', 0.67, Colors.orange),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicProgress(String topic, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(topic, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${(progress * 100).toInt()}%'),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          color: color,
          minHeight: 8,
        ),
      ],
    );
  }

  Widget _buildReportsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generate Reports',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildReportOption('Class Report', 'Weekly progress summary'),
            _buildReportOption('Student Report', 'Individual performance'),
            _buildReportOption('Assignment Report', 'Submission and grading stats'),
          ],
        ),
      ),
    );
  }

  Widget _buildReportOption(String title, String subtitle) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.description),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: ElevatedButton(
        onPressed: () {},
        child: const Text('Generate'),
      ),
    );
  }

  void _showCreateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.class_),
              title: const Text('New Class'),
              onTap: () {
                Navigator.pop(context);
                _showCreateClass();
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('New Assignment'),
              onTap: () {
                Navigator.pop(context);
                _showCreateAssignment();
              },
            ),
            ListTile(
              leading: const Icon(Icons.announcement),
              title: const Text('Send Announcement'),
              onTap: () {
                Navigator.pop(context);
                _showSendAnnouncement();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateClass() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Class'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Class Name',
                hintText: 'e.g., Mathematics 101',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Grade',
                hintText: 'e.g., Grade 10',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Subject',
                hintText: 'e.g., Mathematics',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showCreateAssignment() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Assignment'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Assignment Title',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Due Date',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Max Score',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showSendAnnouncement() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Announcement'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Title',
              ),
            ),
            SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                labelText: 'Message',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showClassDetails(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening $name')),
    );
  }

  void _showStudentDetails(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening $name profile')),
    );
  }

  void _showAssignmentDetails(String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Opening $title')),
    );
  }
}
