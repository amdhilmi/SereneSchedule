import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../agenda/agenda_controller.dart';
import '../mediator/i_mediator.dart';
import '../profile/profile_controller.dart';
import '../summary/summary_controller.dart';
import 'home_view.dart';

class HomeController extends GetxController {
  final RxInt currentIndex = 0.obs;

  // REVISI: Pakai getter supaya AgendaController diakses setelah di-inject
  List<Widget> get pages => [
        AgendaController.build(),
        SummaryController.build(),
        ProfileController.build(),
      ];

  void changeTab(int index) {
    currentIndex.value = index;
  }

  static Widget build() => const HomeView();

  static Bindings bindings(IMediator mediator) => BindingsBuilder(() {
        Get.lazyPut(() => HomeController());
        // Pakai fenix true supaya controller tetap 'standby'
        Get.lazyPut(() => AgendaController(mediator), fenix: true);
        Get.lazyPut(() => SummaryController(mediator), fenix: true);
        Get.lazyPut(() => ProfileController(mediator), fenix: true);
      });
}