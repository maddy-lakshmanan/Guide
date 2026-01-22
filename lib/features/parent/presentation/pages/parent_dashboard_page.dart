import 'package:flutter/material.dart';

/// Parent Dashboard page with child overview, screen time, and controls
class ParentDashboardPage extends StatefulWidget {
  const ParentDashboardPage({super.key});

  @override
  State<ParentDashboardPage> createState() => _ParentDashboardPageState();
}

class _ParentDashboardPageState extends State<ParentDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedChild = 'John';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
        title: const Text('Parent Dashboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Progress', icon: Icon(Icons.trending_up)),
            Tab(text: 'Controls', icon: Icon(Icons.settings)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildProgressTab(),
          _buildControlsTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Child selector
          _buildChildSelector(),
          const SizedBox(height: 24),

          // Quick stats
          _buildQuickStats(),
          const SizedBox(height: 24),

          // Today's activity
          _buildTodayActivity(),
          const SizedBox(height: 24),

          // Screen time
          _buildScreenTimeCard(),
          const SizedBox(height: 24),

          // Recent achievements
          _buildRecentAchievements(),
        ],
      ),
    );
  }

  Widget _buildChildSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 30,
              child: Icon(Icons.person, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButton<String>(
                    value: _selectedChild,
                    isExpanded: true,
                    underline: Container(),
                    items: ['John', 'Emily', 'Michael']
                        .map((name) => DropdownMenuItem(
                              value: name,
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedChild = value!;
                      });
                    },
                  ),
                  const Text('Level 12 • 5-day streak'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Today',
            '45 min',
            Icons.access_time,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Lessons',
            '3',
            Icons.school,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Attention',
            '87%',
            Icons.visibility,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayActivity() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Activity',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildActivityItem(
              'Mathematics',
              'Completed Algebra lesson',
              '10:30 AM',
              Icons.check_circle,
              Colors.green,
            ),
            const Divider(),
            _buildActivityItem(
              'Science',
              'Started Water Cycle lesson',
              '2:15 PM',
              Icons.play_circle,
              Colors.blue,
            ),
            const Divider(),
            _buildActivityItem(
              'Quiz',
              'Scored 90% on Math quiz',
              '3:45 PM',
              Icons.stars,
              Colors.amber,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    String time,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withOpacity(0.2),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Text(time, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildScreenTimeCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Screen Time',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton(
                  onPressed: () => _tabController.animateTo(2),
                  child: const Text('Manage'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Today'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: 0.45,
                        minHeight: 8,
                        backgroundColor: Colors.grey[300],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '45 min / 100 min',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This Week', style: TextStyle(fontSize: 12)),
                    Text('5h 30m', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Daily Average', style: TextStyle(fontSize: 12)),
                    Text('47 min', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentAchievements() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Achievements',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.amber,
              child: Icon(Icons.emoji_events, color: Colors.white),
            ),
            title: const Text('Perfect Score'),
            subtitle: const Text('Scored 100% on Math quiz'),
            trailing: const Text('Today'),
          ),
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.orange,
              child: Icon(Icons.local_fire_department, color: Colors.white),
            ),
            title: const Text('5-Day Streak'),
            subtitle: const Text('Learned 5 days in a row'),
            trailing: const Text('Today'),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weekly progress
          _buildWeeklyProgress(),
          const SizedBox(height: 24),

          // Subject breakdown
          _buildSubjectBreakdown(),
          const SizedBox(height: 24),

          // Strengths and weaknesses
          _buildStrengthsWeaknesses(),
          const SizedBox(height: 24),

          // Weekly report
          _buildWeeklyReport(),
        ],
      ),
    );
  }

  Widget _buildWeeklyProgress() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This Week',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildWeekStat('Lessons', '18'),
                _buildWeekStat('Time', '5h 30m'),
                _buildWeekStat('Score', '87%'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildSubjectBreakdown() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Subject Progress',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildSubjectProgress('Mathematics', 0.85, 8, Colors.blue),
            const SizedBox(height: 12),
            _buildSubjectProgress('Science', 0.67, 5, Colors.green),
            const SizedBox(height: 12),
            _buildSubjectProgress('English', 0.73, 3, Colors.orange),
            const SizedBox(height: 12),
            _buildSubjectProgress('History', 0.45, 2, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectProgress(String subject, double progress, int lessons, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(subject, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('$lessons lessons', style: const TextStyle(fontSize: 12)),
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

  Widget _buildStrengthsWeaknesses() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Insights',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildInsightItem(
              Icons.thumb_up,
              'Strengths',
              'Excels in problem-solving and algebra',
              Colors.green,
            ),
            const SizedBox(height: 12),
            _buildInsightItem(
              Icons.trending_down,
              'Needs Improvement',
              'Attention drops during longer lessons',
              Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildInsightItem(
              Icons.lightbulb,
              'Recommendation',
              'Break study sessions into 20-minute intervals',
              Colors.blue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(IconData icon, String title, String subtitle, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(subtitle, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyReport() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Report',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download),
              label: const Text('Download Report'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Get detailed insights about your child\'s learning progress, achievements, and areas for improvement.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Screen time limits
        _buildScreenTimeLimits(),
        const SizedBox(height: 16),

        // Quiet hours
        _buildQuietHours(),
        const SizedBox(height: 16),

        // Content restrictions
        _buildContentRestrictions(),
        const SizedBox(height: 16),

        // Notifications
        _buildNotificationSettings(),
      ],
    );
  }

  Widget _buildScreenTimeLimits() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Screen Time Limit',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daily Limit'),
                Text(
                  '100 minutes',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: 100,
              min: 0,
              max: 240,
              divisions: 24,
              label: '100 min',
              onChanged: (value) {},
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable Screen Time Limit'),
              value: true,
              onChanged: (value) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuietHours() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quiet Hours',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Start Time'),
              trailing: const Text('9:00 PM'),
              onTap: () {},
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('End Time'),
              trailing: const Text('7:00 AM'),
              onTap: () {},
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable Quiet Hours'),
              subtitle: const Text('No notifications during this time'),
              value: true,
              onChanged: (value) {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentRestrictions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Content Restrictions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Block Mature Content'),
              value: true,
              onChanged: (value) {},
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Maximum Difficulty'),
              trailing: const Text('Medium'),
              onTap: () {},
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Blocked Subjects'),
              trailing: const Text('None'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Achievement Notifications'),
              subtitle: const Text('Get notified when your child earns an achievement'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Weekly Reports'),
              subtitle: const Text('Receive weekly progress reports'),
              value: true,
              onChanged: (value) {},
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Attention Alerts'),
              subtitle: const Text('Alert when attention drops below 60%'),
              value: false,
              onChanged: (value) {},
            ),
          ],
        ),
      ),
    );
  }
}
