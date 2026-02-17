
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/features/customer/screens/history_screen.dart';
import 'package:tryde/features/customer/screens/home/home_dashboard_screen.dart';
import 'package:tryde/features/settings/screens/profile_screen.dart';

/// ---------------- PROVIDER ----------------
class HomeBottomNavScreenProvider extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}

/// ---------------- SCREENS ----------------
final List<Widget> screens = [
  HomeDashboard(),
  HistoryScreen(),
  ProfileScreen(),
  ProfileScreen(),
];

/// ---------------- MAIN SCREEN ----------------
class HomeMainScreen extends StatelessWidget {
  const HomeMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => HomeBottomNavScreenProvider(),
      child: Consumer<HomeBottomNavScreenProvider>(
        builder: (context, provider, _) {
          return Scaffold(
            backgroundColor: Colors.white,

            /// ---------------- BODY ----------------
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: KeyedSubtree(
                key: ValueKey(provider.currentIndex),
                child: screens[provider.currentIndex],
              ),
            ),

            /// ---------------- GOOGLE NAV BAR ----------------
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: AppColors.grey300,
                boxShadow: [
                  BoxShadow(blurRadius: 20, color: Colors.black.withAlpha(1)),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: GNav(
                    gap: 8,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    tabBorderRadius: 30,
                    backgroundColor: AppColors.grey300,
                    color: Colors.black,
                    activeColor: Colors.white,
                    tabBackgroundColor: AppColors.primary,
                    selectedIndex: provider.currentIndex,
                    onTabChange: provider.setIndex,
                    tabs: const [
                      GButton(icon: Icons.home, text: 'Home'),
                      GButton(icon: Icons.receipt, text: 'Bookings'),
                      GButton(
                        icon: Icons.account_balance_wallet,
                        text: 'Wallet',
                      ),
                      GButton(icon: Icons.person, text: 'Profile'),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}