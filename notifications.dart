import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _meetingTitleController = TextEditingController();
  final TextEditingController _meetingLocationController = TextEditingController();
  final TextEditingController _meetingTimeController = TextEditingController();
  final List<Map<String, String>> _comments = [];
  final List<Map<String, String>> _meetings = [];
  List<Map<String, String>> _weatherAlerts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadSampleData();
  }

  void _loadSampleData() {
    _comments.addAll([
      {'user': 'John Farmer', 'message': 'Heavy rains expected next week. Prepare your crops!', 'time': '2 hours ago'},
      {'user': 'Mary Agriculture', 'message': 'Best time to plant maize is now. Good soil moisture.', 'time': '5 hours ago'},
    ]);
    
    _meetings.addAll([
      {'title': 'Crop Planning Meeting', 'location': 'Community Hall', 'time': 'Tomorrow 2:00 PM', 'description': 'Discuss next season planting strategies'},
      {'title': 'Irrigation Workshop', 'location': 'Agricultural Center', 'time': 'Friday 10:00 AM', 'description': 'Learn modern irrigation techniques'},
    ]);
    
    _loadWeatherAlerts();
  }

  void _loadWeatherAlerts() async {
    setState(() {
      _weatherAlerts = [
        {'title': '🌡️ Temperature Alert', 'message': 'Current temperature: 26°C. Good conditions for farming.', 'time': 'Now'},
        {'title': '🌤️ Weather Update', 'message': 'Clear sky conditions. Perfect for outdoor activities.', 'time': '1 hour ago'},
        {'title': '💧 Humidity Alert', 'message': 'Humidity at 68%. Monitor crop moisture levels.', 'time': '2 hours ago'},
        {'title': '🌬️ Wind Conditions', 'message': 'Light winds at 3.8 m/s. Safe for spraying operations.', 'time': '3 hours ago'},
      ];
    });
  }

  void _addComment() {
    if (_commentController.text.trim().isNotEmpty) {
      setState(() {
        _comments.insert(0, {
          'user': 'You',
          'message': _commentController.text.trim(),
          'time': 'Just now'
        });
      });
      _commentController.clear();
    }
  }

  void _addMeeting() {
    if (_meetingTitleController.text.trim().isNotEmpty) {
      setState(() {
        _meetings.insert(0, {
          'title': _meetingTitleController.text.trim(),
          'location': _meetingLocationController.text.trim().isEmpty ? 'TBD' : _meetingLocationController.text.trim(),
          'time': _meetingTimeController.text.trim().isEmpty ? 'TBD' : _meetingTimeController.text.trim(),
          'description': 'Scheduled by You'
        });
      });
      _meetingTitleController.clear();
      _meetingLocationController.clear();
      _meetingTimeController.clear();
      Navigator.pop(context);
    }
  }

  void _showAddMeetingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Meeting'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _meetingTitleController,
              decoration: const InputDecoration(labelText: 'Meeting Title'),
            ),
            TextField(
              controller: _meetingLocationController,
              decoration: const InputDecoration(labelText: 'Location'),
            ),
            TextField(
              controller: _meetingTimeController,
              decoration: const InputDecoration(labelText: 'Date & Time'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(onPressed: _addMeeting, child: const Text('Schedule')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.cloud), text: 'Weather'),
            Tab(icon: Icon(Icons.group), text: 'Meetings'),
            Tab(icon: Icon(Icons.forum), text: 'Community'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildWeatherAlerts(),
          _buildMeetings(),
          _buildCommunity(),
        ],
      ),
    );
  }

  Widget _buildWeatherAlerts() {
    return RefreshIndicator(
      onRefresh: () async => _loadWeatherAlerts(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _weatherAlerts.length,
        itemBuilder: (context, index) {
          final alert = _weatherAlerts[index];
          return _buildAlertCard(
            alert['title']!,
            alert['message']!,
            alert['time']!,
            _getAlertColor(alert['title']!),
          );
        },
      ),
    );
  }

  Color _getAlertColor(String title) {
    if (title.contains('Rain')) return Colors.blue;
    if (title.contains('Temperature') || title.contains('Cold')) return Colors.purple;
    if (title.contains('High')) return Colors.red;
    return Colors.orange;
  }

  Widget _buildMeetings() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _showAddMeetingDialog,
            icon: const Icon(Icons.add),
            label: const Text('Schedule New Meeting'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _meetings.length,
            itemBuilder: (context, index) {
              final meeting = _meetings[index];
              return _buildMeetingCard(
                meeting['title']!,
                meeting['location']!,
                meeting['time']!,
                meeting['description']!,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCommunity() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: const InputDecoration(
                    hintText: 'Share farming tips or alerts...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: _addComment,
                icon: const Icon(Icons.send),
                style: IconButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _comments.length,
            itemBuilder: (context, index) {
              final comment = _comments[index];
              return _buildCommentCard(
                comment['user']!,
                comment['message']!,
                comment['time']!,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAlertCard(String title, String message, String time, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color, child: const Icon(Icons.warning, color: Colors.white)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 4),
            Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildMeetingCard(String title, String location, String time, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Colors.green, child: Icon(Icons.event, color: Colors.white)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📍 $location'),
            Text('🕐 $time'),
            Text(description, style: const TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildCommentCard(String user, String message, String time) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue,
          child: Text(user[0], style: const TextStyle(color: Colors.white)),
        ),
        title: Text(user, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 4),
            Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentController.dispose();
    _meetingTitleController.dispose();
    _meetingLocationController.dispose();
    _meetingTimeController.dispose();
    super.dispose();
  }
}