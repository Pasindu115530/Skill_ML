import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skill_finder/providers/user_provider.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final isAdmin = user?.role == "Admin";

    // Define all possible items
    final List<BottomNavigationBarItem> allItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Home',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.search_outlined),
        activeIcon: Icon(Icons.search),
        label: 'Near Me',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.calendar_month_outlined),
        activeIcon: Icon(Icons.calendar_month),
        label: 'Bookings',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Profile',
      ),
    ];

    // Filter items: Hide "Near Me" (index 1) for Admins
    List<BottomNavigationBarItem> filteredItems = List.from(allItems);
    if (isAdmin) {
      filteredItems.removeAt(1);
    }

    // Adjust the currentIndex if items were removed
    int displayIndex = currentIndex;
    if (isAdmin && currentIndex >= 1) {
      displayIndex = currentIndex - 1;
    }

    return BottomNavigationBar(
      backgroundColor: Colors.white,
      selectedItemColor: Colors.teal,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      currentIndex: displayIndex.clamp(0, filteredItems.length - 1),
      onTap: (index) {
        // Map the display index back to the original index
        int originalIndex = index;
        if (isAdmin && index >= 1) {
          originalIndex = index + 1;
        }
        onTap(originalIndex);
      },
      items: filteredItems,
    );
  }
}
