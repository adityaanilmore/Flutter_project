import 'package:flutter/material.dart';
import 'package:travel_sync/features/home/home_page.dart';
import 'package:travel_sync/features/search/search_page.dart';
import 'package:travel_sync/features/trip/add_page.dart';
import 'package:travel_sync/features/memory/memory_lane_page.dart';
import 'package:travel_sync/features/profile/profile_page.dart';
import 'package:travel_sync/navigation/bottom_nav_bar.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const SearchPage(),
    const AddPage(),
    const MemoryLanePage(),
    const ProfilePage(),
  ];

  void _onNavTap(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: MainBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
