// HOME SCREEN - Bottom nav: Home, Search, Saved, Add, Profile
// =============================================================================

import 'package:flutter/material.dart';
import 'feed_screen.dart';
import 'search_screen.dart';
import 'saved_screen.dart';
import 'create_post_screen.dart';
import 'my_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    FeedScreen(),
    SearchScreen(),
    SavedScreen(),
    CreatePostScreen(),
    MyProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              unselectedItemColor: Colors.grey.shade600,
              selectedItemColor: Colors.black87,
              showSelectedLabels: false,
              showUnselectedLabels: false,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: ''),
                BottomNavigationBarItem(icon: Icon(Icons.search), label: ''),
                BottomNavigationBarItem(icon: Icon(Icons.bookmark_border), label: ''),
                BottomNavigationBarItem(icon: Icon(Icons.add_box_outlined), label: ''),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: ''),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
