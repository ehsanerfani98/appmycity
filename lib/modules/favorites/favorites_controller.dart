import 'package:get/get.dart';
import '../../data/models/place_model.dart';
import '../../data/repositories/place_repository.dart';
import '../auth/auth_controller.dart';
import '../home/home_controller.dart';

class FavoritesController extends GetxController {
  final PlaceRepository _placeRepo = PlaceRepository();

  final RxList<PlaceModel> favorites = <PlaceModel>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    isLoading.value = true;
    try {
      favorites.value = await _placeRepo.getFavorites(user.id);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> removeFavorite(PlaceModel place) async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;
    await _placeRepo.toggleFavorite(user.id, place.id);
    favorites.removeWhere((p) => p.id == place.id);
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadData();
    }
  }
}
