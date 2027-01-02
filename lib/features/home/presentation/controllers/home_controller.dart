import 'package:get/get.dart';

import '../../domain/entities/activity.dart';
import '../../domain/entities/activity_query.dart';
import '../../domain/usecases/get_activities.dart';

class HomeController extends GetxController {
  HomeController(this._getActivities);
  final GetActivities _getActivities;

  final activities = <Activity>[].obs;
  final isLoading = false.obs;
  final errorMessage = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  /// Data untuk kartu home: 10 aktivitas terbaru per mode.
  Future<void> load() async {
    if (isLoading.value) return;
    isLoading.value = true;
    errorMessage.value = null;
    final results = await Future.wait([
      _getActivities(const ActivityQuery(isSeller: false)),
      _getActivities(const ActivityQuery(isSeller: true)),
    ]);
    final items = <Activity>[];
    for (final result in results) {
      result.fold(
        (failure) => errorMessage.value = failure.message,
        items.addAll,
      );
    }
    if (errorMessage.value == null) activities.assignAll(items);
    isLoading.value = false;
  }
}
