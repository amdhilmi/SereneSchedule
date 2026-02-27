part of 'summary_controller.dart';

class _SummaryView extends GetView<SummaryController> {
  const _SummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const sageColor = Color(0xFFD1E8E2);
    const slateColor = Color(0xFF4A4E69);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF1A1C1E) : const Color(0xFFF8FAF9),
      body: RefreshIndicator(
        color: slateColor,
        onRefresh: controller.generateSummary,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // --- HEADER WITH GRADIENT MIST ---
            SliverToBoxAdapter(
              child: _buildAestheticHeader(theme, isDark, sageColor, slateColor),
            ),

            // --- CONTENT SECTION ---
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 30, 20, 120),
              sliver: SliverToBoxAdapter(
                child: Obx(() => _buildContent(theme, sageColor, slateColor)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= AI HEADER SECTION =================

  Widget _buildAestheticHeader(ThemeData theme, bool isDark, Color sage, Color slate) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark 
            ? [slate, const Color(0xFF2D3142)] 
            : [sage, const Color(0xFFE8F3F1)],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
            color: slate.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white.withOpacity(0.5)),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Color(0xFF4A4E69), size: 26),
              ),
              const SizedBox(width: 15),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("AI INSIGHTS", 
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2, color: Color(0xFF4A4E69))),
                  Text("Plan Summary", 
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF4A4E69))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          Obx(() => SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: controller.isLoading.value ? null : controller.generateSummary,
              style: ElevatedButton.styleFrom(
                backgroundColor: slate,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: controller.isLoading.value
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(controller.summary.value.isEmpty ? "Magic Generate" : "Regenerate Magic", 
                    style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            ),
          )),
        ],
      ),
    );
  }

  // ================= CONTENT LOGIC =================

  Widget _buildContent(ThemeData theme, Color sage, Color slate) {
    if (controller.isLoading.value) return _buildLoadingState(slate);
    if (controller.hasError.value) return _buildErrorState(slate);
    if (controller.summary.value.isEmpty) return _buildEmptyState(sage, slate);

    return _buildSummaryCard(theme, sage, slate);
  }

  // ================= STATES (EMPTY, ERROR, LOADING) =================

  Widget _buildEmptyState(Color sage, Color slate) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 50),
        // ICON DIGANTI KE YANG PASTI AMAN
        Icon(Icons.psychology_alt_rounded, size: 80, color: slate.withOpacity(0.1)),
        const SizedBox(height: 20),
        Text("Your AI Brain is Ready", 
          style: TextStyle(fontWeight: FontWeight.bold, color: slate.withOpacity(0.5))),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10),
          child: Text("Generate summary to see how productive your days are.", 
            textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ),
      ],
    );
  }

  Widget _buildLoadingState(Color slate) {
    return Column(
      children: List.generate(5, (index) => Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Shimmer.fromColors(
          baseColor: slate.withOpacity(0.05),
          highlightColor: slate.withOpacity(0.01),
          child: Container(
            height: 20, 
            width: double.infinity, 
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10))
          ),
        ),
      )),
    );
  }

  Widget _buildErrorState(Color slate) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.05), borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: Colors.redAccent),
          const SizedBox(width: 15),
          Expanded(child: Text(controller.errorMessage.value, style: const TextStyle(color: Colors.redAccent, fontSize: 13))),
        ],
      ),
    );
  }

  // ================= THE MAGIC CARD =================

  Widget _buildSummaryCard(ThemeData theme, Color sage, Color slate) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: slate.withOpacity(0.05), blurRadius: 30, offset: const Offset(0, 10))],
        border: Border.all(color: sage.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("ANALYSIS RESULT", 
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: slate.withOpacity(0.4), letterSpacing: 1)),
              Icon(Icons.auto_awesome_rounded, size: 16, color: sage),
            ],
          ),
          const Divider(height: 30),
          MarkdownBody(
            data: controller.summary.value,
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: TextStyle(height: 1.6, color: slate.withOpacity(0.8), fontSize: 14),
              h2: TextStyle(fontWeight: FontWeight.bold, color: slate, fontSize: 18),
              listBullet: TextStyle(color: slate),
              blockquoteDecoration: BoxDecoration(
                color: sage.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border(left: BorderSide(color: slate, width: 4)),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text("Generated at ${controller.formattedLastUpdated}", 
              style: const TextStyle(fontSize: 10, color: Colors.grey)),
          )
        ],
      ),
    );
  }
}