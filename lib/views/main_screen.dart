import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/emi_controller.dart';
import 'calculator_page.dart';
import 'history_page.dart';

class MainScreen extends GetView<EmiController> {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      const CalculatorPage(),
      const HistoryPage(),
    ];

    return Obx(() {
      return Scaffold(
        body: pages[controller.currentTab.value],
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.currentTab.value,
          onDestinationSelected: controller.setTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'Calculator',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
          ],
        ),
      );
    });
  }
}