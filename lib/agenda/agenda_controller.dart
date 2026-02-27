import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../mediator/i_mediator.dart';

part 'agenda_view.dart';

class AgendaController extends GetxController {
  final IMediator _mediator;
  AgendaController(this._mediator);

  final RxList<Map<String, dynamic>> agendas = <Map<String, dynamic>>[].obs;
  final RxBool isLoading = false.obs;
  final RxString searchQuery = ''.obs;
  final searchController = TextEditingController();

  // Form controllers
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<TimeOfDay> selectedTime = TimeOfDay.now().obs;

  final RxnInt editingId = RxnInt();

  @override
  void onInit() {
    super.onInit();
    _loadAgendas();
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    searchController.dispose();
    super.onClose();
  }

  // --- LOGIC FILTER & GROUPING ---
  List<Map<String, dynamic>> get filteredAgendas {
    if (searchQuery.value.isEmpty) return agendas;
    return agendas.where((agenda) {
      final title = (agenda['title'] as String).toLowerCase();
      final desc = (agenda['description'] as String?)?.toLowerCase() ?? '';
      final query = searchQuery.value.toLowerCase();
      return title.contains(query) || desc.contains(query);
    }).toList();
  }

  Map<String, List<Map<String, dynamic>>> get groupedAgendas {
    final Map<String, List<Map<String, dynamic>>> groups = {};
    for (var agenda in filteredAgendas) {
      final date = DateTime.parse(agenda['dateTime'] as String);
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      if (groups[dateKey] == null) groups[dateKey] = [];
      groups[dateKey]!.add(agenda);
    }
    return groups;
  }

  // --- ACTIONS ---
  void _loadAgendas() {
    agendas.assignAll(_mediator.data.agendaItems);
    _sortAgendas();
  }

  void _sortAgendas() {
    agendas.sort((a, b) {
      final dateA = DateTime.parse(a['dateTime'] as String);
      final dateB = DateTime.parse(b['dateTime'] as String);
      return dateA.compareTo(dateB);
    });
  }

  void toggleDone(int id) {
    final index = agendas.indexWhere((e) => e['id'] == id);
    if (index != -1) {
      final updatedAgenda = Map<String, dynamic>.from(agendas[index]);
      updatedAgenda['isDone'] = !(updatedAgenda['isDone'] ?? false);
      _mediator.data.updateAgendaItem(updatedAgenda);
      _loadAgendas();
    }
  }

  void saveAgenda() {
    if (titleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Judul nggak boleh kosong, Bang', 
        snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final dateTime = DateTime(
      selectedDate.value.year, selectedDate.value.month, selectedDate.value.day,
      selectedTime.value.hour, selectedTime.value.minute,
    );

    final agenda = {
      'id': editingId.value ?? DateTime.now().millisecondsSinceEpoch,
      'title': titleController.text.trim(),
      'description': descriptionController.text.trim(),
      'dateTime': dateTime.toIso8601String(),
      'isDone': editingId.value != null 
          ? (agendas.firstWhere((e) => e['id'] == editingId.value)['isDone'] ?? false)
          : false,
    };

    if (editingId.value != null) {
      _mediator.data.updateAgendaItem(agenda);
    } else {
      _mediator.data.addAgendaItem(agenda);
    }

    _loadAgendas();
    Get.back();
    _resetForm();
  }

  void deleteAgenda(int id) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Hapus Agenda?'),
        content: const Text('Rencana ini bakal ilang dari list lu.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              _mediator.data.removeAgendaItem(id);
              _loadAgendas();
              Get.back();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    editingId.value = null;
    titleController.clear();
    descriptionController.clear();
    selectedDate.value = DateTime.now();
    selectedTime.value = TimeOfDay.now();
  }

  void showAddAgendaSheet(BuildContext context) {
    _resetForm();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AgendaFormSheet(isEdit: false),
    );
  }

  void showEditAgendaSheet(BuildContext context, Map<String, dynamic> agenda) {
    editingId.value = agenda['id'] as int;
    titleController.text = agenda['title'] as String;
    descriptionController.text = agenda['description'] as String? ?? '';
    final dateTime = DateTime.parse(agenda['dateTime'] as String);
    selectedDate.value = dateTime;
    selectedTime.value = TimeOfDay.fromDateTime(dateTime);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _AgendaFormSheet(isEdit: true),
    );
  }

  String formatTime(String isoDate) => DateFormat('HH:mm').format(DateTime.parse(isoDate));

  static Widget build() => const _AgendaView();
  static Bindings bindings(IMediator mediator) => BindingsBuilder(() => Get.lazyPut(() => AgendaController(mediator)));
}