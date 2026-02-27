import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import '../agenda/agenda_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const Color sageMist = Color(0xFFD1E8E2);
  static const Color slateText = Color(0xFF4A4E69);
  static const Color offWhite = Color(0xFFF8FAFA);
  static const Color softLavender = Color(0xFFE2D1F9);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      backgroundColor: isDark ? const Color(0xFF1A1C22) : offWhite,
      body: Stack(
        children: [
          _buildAmbientGlow(isDark),
          Obx(() => IndexedStack(
                index: controller.currentIndex.value,
                children: controller.pages,
              )),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _buildAddButton(context),
      appBar: _buildAppBar(isDark),
      bottomNavigationBar: Obx(() => _buildBottomNavBar(isDark)),
    );
  }

  Widget _buildAmbientGlow(bool isDark) {
    return Stack(
      children: [
        Positioned(
          top: -100,
          left: -50,
          child: _circleBlur(isDark ? sageMist.withOpacity(0.1) : sageMist.withOpacity(0.4), 350),
        ),
        Positioned(
          bottom: 100,
          right: -50,
          child: _circleBlur(isDark ? softLavender.withOpacity(0.05) : softLavender.withOpacity(0.3), 300),
        ),
      ],
    );
  }

  Widget _circleBlur(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
        child: Container(color: Colors.transparent),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDark) {
    return AppBar(
      title: Obx(() => Text(
            _getTitle(),
            style: TextStyle(
              color: isDark ? Colors.white : slateText,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              fontSize: 16,
            ),
          )),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
    );
  }

  String _getTitle() {
    switch (controller.currentIndex.value) {
      case 0: return 'JOURNAL';
      case 1: return 'INSIGHTS';
      case 2: return 'ME';
      default: return 'HOME';
    }
  }

  Widget _buildBottomNavBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 30),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2D2F36).withOpacity(0.9) : Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.5),
        boxShadow: [BoxShadow(color: slateText.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Theme(
            data: ThemeData(splashColor: Colors.transparent, highlightColor: Colors.transparent),
            child: BottomNavigationBar(
              currentIndex: controller.currentIndex.value,
              onTap: controller.changeTab,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              selectedItemColor: isDark ? sageMist : slateText,
              unselectedItemColor: Colors.grey.withOpacity(0.5),
              showSelectedLabels: false,
              showUnselectedLabels: false,
              elevation: 0,
              items: [
                _navItem(Icons.grid_view_rounded, 0),
                _navItem(Icons.auto_awesome_mosaic_rounded, 1),
                _navItem(Icons.person_2_rounded, 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, int index) {
    final bool isActive = controller.currentIndex.value == index;
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isActive ? sageMist.withOpacity(0.5) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: isActive ? 26 : 24),
        ),
      ),
      label: '',
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      width: 68, // DI-GEDEIN
      height: 68,
      child: FloatingActionButton(
        onPressed: () => Get.find<AgendaController>().showAddAgendaSheet(context),
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          decoration: BoxDecoration(
            color: slateText,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: slateText.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: const Center(
            child: Icon(Icons.add_rounded, color: Colors.white, size: 40), // ICON GEDE
          ),
        ),
      ),
    );
  }
}