import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'home/home_screen.dart';
import 'appointments/appointments_screen.dart';
import 'medications/medication_list_screen.dart';
import 'home/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    AppointmentsScreen(),
    MedicationListScreen(),
    ProfileScreen(),
  ];

  void switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _buildNav(),
    );
  }

  Widget _buildNav() {
    final items = [
      (Icons.home_outlined, Icons.home, 'Home'),
      (Icons.event_available_outlined, Icons.event_available, 'Bookings'),
      (Icons.medication_outlined, Icons.medication, 'Meds'),
      (Icons.account_circle_outlined, Icons.account_circle, 'Profile'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: AppColors.primary.withAlpha(20), blurRadius: 24, offset: const Offset(0, -8))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((e) {
              final idx = e.key;
              final item = e.value;
              final isSelected = _currentIndex == idx;
              return GestureDetector(
                onTap: () => setState(() => _currentIndex = idx),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  padding: EdgeInsets.symmetric(horizontal: isSelected ? 18 : 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(isSelected ? item.$2 : item.$1, color: isSelected ? AppColors.onPrimary : AppColors.onSurfaceVariant, size: 22),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 250),
                        child: isSelected
                            ? Row(children: [const SizedBox(width: 6), Text(item.$3, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onPrimary))])
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
