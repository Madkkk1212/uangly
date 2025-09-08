import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: Theme.of(context).colorScheme.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(Icons.dashboard,
                color: currentIndex == 0 ? Colors.cyanAccent : Colors.white70),
            onPressed: () => onTap(0),
          ),
          IconButton(
            icon: Icon(Icons.list_alt,
                color: currentIndex == 1 ? Colors.cyanAccent : Colors.white70),
            onPressed: () => onTap(1),
          ),
          IconButton(
            icon: Icon(Icons.analytics,
                color: currentIndex == 2 ? Colors.cyanAccent : Colors.white70),
            onPressed: () => onTap(2),
          ),
        ],
      ),
    );
  }
}
