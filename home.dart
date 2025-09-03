// ignore: duplicate_ignore
// ignore: file_names, duplicate_ignore
// ignore: file_names, duplicate_ignore
// ignore: file_names, duplicate_ignore
// ignore: file_names, duplicate_ignore
// ignore: file_names
// This is my Welcome page for the EMASA Climate Connect app
// In This Page/file I'll write a code for the Welcome page of the app
// I'll use a simple layout with a title, blank space for image(logo), Drawer on the left, and navigation buttons (Home, Notifications, Settings).
// I'll use main dart for calling this page

// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'main.dart';
import 'chatbot_page.dart';
import 'notifications.dart';
// This is the code for this First page of the app with 3 BOTTOM navigation (Climate forecasts, ChatBot, and Notifications) and a drawer on the left side with 3 options (Home, Settings, About Us).

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = <Widget>[
    const WeatherScreen(),
    const ChatbotPage(),
    const NotificationsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMASA Climate Workers'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              child: Text('EMASA Climate Workers'),
            ),
            ListTile(
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Settings'),
              onTap: () {
                // Navigate to Settings page
              },
            ),
            ListTile(
              title: const Text('About Us'),
              onTap: () {
                // Navigate to About Us page
              },
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.cloud_circle_rounded),
            label: 'Forecast',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'ChatBot',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notification',
          ),
        ],
      ),
    ); 
  }
}