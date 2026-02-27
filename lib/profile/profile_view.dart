part of 'profile_controller.dart';

class _ProfileView extends GetView<ProfileController> {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const sageColor = Color(0xFFD1E8E2);
    const slateColor = Color(0xFF4A4E69);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1C1E) : const Color(0xFFF8FAF9),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- HERO SECTION WITH CUSTOM SHAPE ---
          SliverToBoxAdapter(
            child: _buildAestheticHero(isDark, sageColor, slateColor),
          ),

          // --- CONTENT SECTION ---
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSectionLabel("YOUR PROGRESS"),
                const SizedBox(height: 15),
                _buildStatsGrid(controller, sageColor, slateColor),
                
                const SizedBox(height: 35),
                _buildSectionLabel("PREFERENCES"),
                const SizedBox(height: 15),
                _buildModernSettingCard(
                  icon: Icons.palette_outlined,
                  title: "Theme Mode",
                  subtitle: Obx(() => Text(_getThemeModeText(ProfileController.themeMode.value))),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showThemePicker(theme),
                ),

                const SizedBox(height: 35),
                _buildSectionLabel("DANGER ZONE"),
                const SizedBox(height: 15),
                _buildModernSettingCard(
                  icon: Icons.delete_sweep_outlined,
                  title: "Clear All Data",
                  subtitle: const Text("Permanent action, be careful"),
                  iconColor: Colors.redAccent,
                  onTap: controller.clearAllData,
                ),

                const SizedBox(height: 50),
                _buildAppInfo(slateColor),
                const SizedBox(height: 100), // Spacer buat Navbar
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ================= HERO BUILDER =================

  Widget _buildAestheticHero(bool isDark, Color sage, Color slate) {
    return Container(
      height: 280,
      width: double.infinity,
      child: Stack(
        children: [
          // Background Gradient Mesh
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark 
                  ? [slate, const Color(0xFF2D3142)] 
                  : [sage, const Color(0xFFE8F3F1)],
              ),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(50)),
            ),
          ),
          // Profile Info
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: slate.withOpacity(0.1),
                    child: Icon(Icons.person_rounded, size: 50, color: slate),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Schedule User",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                Text(
                  "Level: Productivity Master",
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= STATS GRID =================

  Widget _buildStatsGrid(ProfileController controller, Color sage, Color slate) {
    return Obx(() => Row(
      children: [
        _StatItem(label: "Total", value: "${controller.totalAgendas}", icon: Icons.book_rounded, color: sage, textColor: slate),
        const SizedBox(width: 12),
        _StatItem(label: "Next", value: "${controller.upcomingAgendas}", icon: Icons.bolt_rounded, color: slate, textColor: Colors.white),
        const SizedBox(width: 12),
        _StatItem(label: "Done", value: "${controller.pastAgendas}", icon: Icons.check_circle_rounded, color: Colors.white, textColor: slate),
      ],
    ));
  }

  // ================= UTILS =================

  Widget _buildSectionLabel(String text) {
    return Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5));
  }

  Widget _buildModernSettingCard({
    required IconData icon,
    required String title,
    required Widget subtitle,
    Widget? trailing,
    Color? iconColor,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: (iconColor ?? const Color(0xFF4A4E69)).withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: iconColor ?? const Color(0xFF4A4E69), size: 22),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: DefaultTextStyle(
          style: const TextStyle(fontSize: 12, color: Colors.grey),
          child: subtitle,
        ),
        trailing: trailing,
      ),
    );
  }

  Widget _buildAppInfo(Color slate) {
    return Column(
      children: [
        Text("Schedule App", style: TextStyle(fontWeight: FontWeight.w900, color: slate.withOpacity(0.3), fontSize: 16)),
        const SizedBox(height: 5),
        const Text("Version 1.0.4 - Build Stable", style: TextStyle(color: Colors.grey, fontSize: 10)),
      ],
    );
  }

  void _showThemePicker(ThemeData theme) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(25),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(35))),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 25),
            const Text("Switch Atmosphere", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 20),
            _themeTile("System Default", ThemeMode.system, Icons.settings_suggest_rounded),
            _themeTile("Light Morning", ThemeMode.light, Icons.wb_sunny_rounded),
            _themeTile("Midnight Calm", ThemeMode.dark, Icons.nightlight_round),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _themeTile(String title, ThemeMode mode, IconData icon) {
    final isSelected = ProfileController.themeMode.value == mode;
    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFF4A4E69) : Colors.grey),
      title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      onTap: () {
        Get.find<ProfileController>().setThemeMode(mode);
        Get.back();
      },
      trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFFD1E8E2)) : null,
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    if (mode == ThemeMode.light) return "Light Morning";
    if (mode == ThemeMode.dark) return "Midnight Calm";
    return "System Default";
  }
}

// ================= STAT ITEM WIDGET =================

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color textColor;

  const _StatItem({required this.label, required this.value, required this.icon, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.black.withOpacity(0.05)),
          boxShadow: [
            if (color == Colors.white) BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))
          ]
        ),
        child: Column(
          children: [
            Icon(icon, color: textColor.withOpacity(0.7), size: 20),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
            Text(label, style: TextStyle(fontSize: 10, color: textColor.withOpacity(0.6), fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}