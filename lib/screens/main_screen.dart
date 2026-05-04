import 'package:flutter/material.dart';
import 'package:skill_finder/screens/categories_screen.dart';
import 'package:skill_finder/screens/near_me_screen.dart';
import 'package:skill_finder/components/custom_bottom_nav_bar.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CategoriesScreen(),
    const NearMeScreen(),
    const Center(child: Text("Bookings Screen Placeholder")), // Replace with real screen if available
    const Center(child: Text("Profile Screen Placeholder")), // Replace with real screen if available
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
