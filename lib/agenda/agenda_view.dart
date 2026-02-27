part of 'agenda_controller.dart';

class _AgendaView extends GetView<AgendaController> {
  const _AgendaView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const slateColor = Color(0xFF4A4E69);

    return Scaffold(
      backgroundColor: Colors.transparent, 
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // --- SEARCH BAR SECTION ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.white10 : const Color(0xFFD1E8E2).withOpacity(0.3),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  controller: controller.searchController,
                  onChanged: (v) => controller.searchQuery.value = v,
                  style: const TextStyle(color: slateColor, fontWeight: FontWeight.w500),
                  decoration: const InputDecoration(
                    hintText: "Search your plans...",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                    prefixIcon: Icon(Icons.search_rounded, color: slateColor),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
          ),

          // --- AGENDA LIST SECTION ---
          Obx(() {
            final groups = controller.groupedAgendas;
            if (groups.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ICON SUDAH DIGANTI BIAR GAK ERROR
                      Icon(Icons.event_note_rounded, size: 80, color: slateColor.withOpacity(0.1)),
                      const SizedBox(height: 10),
                      Text("No plans yet, take a rest!", 
                        style: TextStyle(color: slateColor.withOpacity(0.4), fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final dateKey = groups.keys.elementAt(index);
                final items = groups[dateKey]!;
                final dateDisplay = DateFormat('EEEE, dd MMM').format(DateTime.parse(dateKey));

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(25, 20, 20, 10),
                      child: Text(
                        dateDisplay.toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    ...items.map((agenda) => _AgendaCard(
                          agenda: agenda,
                          onTap: () => controller.showEditAgendaSheet(context, agenda),
                        )),
                  ],
                );
              }, childCount: groups.length),
            );
          }),
          
          const SliverToBoxAdapter(child: SizedBox(height: 150)),
        ],
      ),
    );
  }
}

class _AgendaCard extends StatelessWidget {
  final Map<String, dynamic> agenda;
  final VoidCallback onTap;

  const _AgendaCard({required this.agenda, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AgendaController>();
    final isDone = agenda['isDone'] ?? false;
    const sageColor = Color(0xFFD1E8E2);
    const slateColor = Color(0xFF4A4E69);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: slateColor.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
        border: Border.all(
          color: isDone ? sageColor : Colors.white.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Tombol Ceklis (Interaktif)
                GestureDetector(
                  onTap: () => controller.toggleDone(agenda['id']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: isDone ? sageColor : Colors.transparent,
                      shape: BoxShape.circle,
                      border: Border.all(color: sageColor, width: 2),
                    ),
                    child: isDone 
                      ? const Icon(Icons.check_rounded, size: 16, color: slateColor) 
                      : null,
                  ),
                ),
                const SizedBox(width: 16),

                // Konten: Judul & Deskripsi
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agenda['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: slateColor,
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${controller.formatTime(agenda['dateTime'])} • ${agenda['description'] ?? 'No notes'}",
                        style: TextStyle(
                          fontSize: 12, 
                          color: slateColor.withOpacity(0.5),
                          decoration: isDone ? TextDecoration.lineThrough : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Tombol Silang Minimalis
                IconButton(
                  icon: Icon(Icons.close_rounded, color: Colors.redAccent.withOpacity(0.3), size: 18),
                  onPressed: () => controller.deleteAgenda(agenda['id']),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AgendaFormSheet extends GetView<AgendaController> {
  final bool isEdit;
  const _AgendaFormSheet({required this.isEdit});

  @override
  Widget build(BuildContext context) {
    const slateColor = Color(0xFF4A4E69);
    const sageColor = Color(0xFFD1E8E2);

    return Container(
      padding: EdgeInsets.fromLTRB(25, 20, 25, MediaQuery.of(context).viewInsets.bottom + 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 25),
          Text(isEdit ? "Refine Your Plan" : "Draft a New Plan", 
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: slateColor)),
          const SizedBox(height: 25),
          
          // Field 1: Judul
          _buildFieldLabel("WHAT'S THE PLAN?"),
          TextField(
            controller: controller.titleController,
            style: const TextStyle(fontWeight: FontWeight.bold, color: slateColor),
            decoration: InputDecoration(
              hintText: "Meeting with client...",
              filled: true,
              fillColor: sageColor.withOpacity(0.2),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 20),

          // Field 2: Deskripsi (Disamakan dengan nama di Controller: descriptionController)
          _buildFieldLabel("ANY DETAILS?"),
          TextField(
            controller: controller.descriptionController, 
            maxLines: 3,
            style: const TextStyle(fontSize: 14, color: slateColor),
            decoration: InputDecoration(
              hintText: "Add some context here...",
              filled: true,
              fillColor: Colors.black.withOpacity(0.03),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 30),
          
          // Action Button
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: slateColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              onPressed: controller.saveAgenda,
              child: Text(isEdit ? "UPDATE JOURNAL" : "SAVE TO JOURNAL", 
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
    );
  }
}