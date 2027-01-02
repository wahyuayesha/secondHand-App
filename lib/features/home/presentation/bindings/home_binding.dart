import 'package:get/get.dart';

import '../../data/datasources/activity_remote_data_source.dart';
import '../../data/repositories/activity_repository_impl.dart';
import '../../domain/usecases/get_activities.dart';
import '../controllers/collection_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    final repository = ActivityRepositoryImpl(
      ActivityRemoteDataSource(Get.find()),
    );
    final getActivities = GetActivities(repository);
    Get.put(HomeController(getActivities));
    Get.put(CollectionController(getActivities));
  }
}
