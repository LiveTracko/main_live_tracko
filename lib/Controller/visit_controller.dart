import 'package:get/get.dart';

class VisitController extends GetxController {
  var selectedVisitType = 'General Visit'.obs;

  void updateVisitType(String type) {
    selectedVisitType.value = type;
  }

  bool get isGeneralVisit => selectedVisitType.value == 'General Visit';
}
