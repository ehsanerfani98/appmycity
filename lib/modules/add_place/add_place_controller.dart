import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../../app/config/app_config.dart';
import '../../data/models/category_model.dart';
import '../../data/models/city_model.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/city_repository.dart';
import '../../data/repositories/place_repository.dart';
import '../auth/auth_controller.dart';
import '../city/city_controller.dart';
import '../home/home_controller.dart';
import '../map/map_controller.dart';

class AddPlaceController extends GetxController {
  final CategoryRepository _catRepo = CategoryRepository();
  final CityRepository _cityRepo = CityRepository();
  final PlaceRepository _placeRepo = PlaceRepository();
  final ImagePicker _picker = ImagePicker();

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final districtCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final websiteCtrl = TextEditingController();
  final hoursCtrl = TextEditingController();
  final extraInfoCtrl = TextEditingController();

  final RxList<CityModel> cities = <CityModel>[].obs;
  final RxList<CategoryModel> mainCategories = <CategoryModel>[].obs;
  final RxList<CategoryModel> subCategories = <CategoryModel>[].obs;

  final Rx<CityModel?> selectedCity = Rx<CityModel?>(null);
  final Rx<CategoryModel?> selectedMainCategory = Rx<CategoryModel?>(null);
  final Rx<CategoryModel?> selectedSubCategory = Rx<CategoryModel?>(null);

  final Rx<LatLng> pickedLocation = const LatLng(35.6892, 51.3890).obs;
  final RxList<String> imagePaths = <String>[].obs;
  final RxBool autoApproveOffline = true.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isGettingGps = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initFormData();
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    districtCtrl.dispose();
    addressCtrl.dispose();
    descCtrl.dispose();
    phoneCtrl.dispose();
    websiteCtrl.dispose();
    hoursCtrl.dispose();
    extraInfoCtrl.dispose();
    super.onClose();
  }

  Future<void> _initFormData() async {
    cities.value = await _cityRepo.getCities();
    final activeCity = Get.find<CityController>().selectedCity.value;
    if (activeCity != null) {
      selectedCity.value = cities.firstWhereOrNull((c) => c.id == activeCity.id) ?? activeCity;
      pickedLocation.value = LatLng(activeCity.latitude, activeCity.longitude);
    } else if (cities.isNotEmpty) {
      selectedCity.value = cities.first;
      pickedLocation.value = LatLng(cities.first.latitude, cities.first.longitude);
    }

    mainCategories.value = await _catRepo.getMainCategories();
    if (mainCategories.isNotEmpty) {
      await onMainCategoryChanged(mainCategories.first);
    }
  }

  Future<void> onMainCategoryChanged(CategoryModel? cat) async {
    selectedMainCategory.value = cat;
    if (cat != null) {
      subCategories.value = await _catRepo.getSubCategories(cat.id);
      selectedSubCategory.value = subCategories.isNotEmpty ? subCategories.first : null;
    } else {
      subCategories.clear();
      selectedSubCategory.value = null;
    }
  }

  void onCityChanged(CityModel? city) {
    selectedCity.value = city;
    if (city != null) {
      pickedLocation.value = LatLng(city.latitude, city.longitude);
    }
  }

  void setPickedLocation(LatLng point) {
    pickedLocation.value = point;
  }

  Future<void> useCurrentGps() async {
    isGettingGps.value = true;
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        Get.snackbar('موقعیت مکانی', 'سرویس GPS دستگاه خاموش است');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        Get.snackbar('دسترسی موقعیت', 'مجوز دسترسی به GPS صادر نشد');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      pickedLocation.value = LatLng(pos.latitude, pos.longitude);
      Get.snackbar('موقعیت دریافت شد', 'مختصات فعلی شما روی نقشه ثبت شد');
    } catch (_) {
      Get.snackbar('خطا', 'امکان دریافت موقعیت GPS وجود نداشت');
    } finally {
      isGettingGps.value = false;
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(source: source, imageQuality: 80);
      if (file != null) {
        imagePaths.add(file.path);
      }
    } catch (_) {
      Get.snackbar('خطا', 'انتخاب تصویر با مشکل مواجه شد');
    }
  }

  void removeImage(int index) {
    imagePaths.removeAt(index);
  }

  Future<void> submitPlace() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final user = Get.find<AuthController>().currentUser.value;
    final city = selectedCity.value;
    final category = selectedSubCategory.value ?? selectedMainCategory.value;

    if (user == null || city == null || category == null) {
      Get.snackbar('اطلاعات ناقص', 'لطفاً شهر و دسته‌بندی را مشخص کنید');
      return;
    }

    isSubmitting.value = true;
    try {
      // بررسی مکان تکراری قبل از ثبت (بخش ۸ پروپوزال)
      final duplicate = await _placeRepo.findPotentialDuplicate(
        cityId: city.id,
        name: nameCtrl.text.trim(),
        latitude: pickedLocation.value.latitude,
        longitude: pickedLocation.value.longitude,
      );

      if (duplicate != null) {
        isSubmitting.value = false;
        final confirm = await Get.dialog<bool>(
          AlertDialog(
            title: const Text('احتمال ثبت مکان تکراری'),
            content: Text(
              'مکان مشابهی با نام «${duplicate.name}» در همین محدوده جغرافیایی قبلاً ثبت شده است. آیا مطمئن هستید که می‌خواهید این مکان جدید را ثبت کنید؟',
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('انصراف'),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                child: const Text('ادامه و ثبت'),
              ),
            ],
          ),
        );
        if (confirm != true) return;
        isSubmitting.value = true;
      }

      await _placeRepo.createPlace(
        userId: user.id,
        cityId: city.id,
        categoryId: category.id,
        name: nameCtrl.text.trim(),
        district: districtCtrl.text.trim(),
        address: addressCtrl.text.trim(),
        latitude: pickedLocation.value.latitude,
        longitude: pickedLocation.value.longitude,
        description: descCtrl.text.trim(),
        phone: phoneCtrl.text.trim().isEmpty ? null : phoneCtrl.text.trim(),
        website: websiteCtrl.text.trim().isEmpty ? null : websiteCtrl.text.trim(),
        workingHours: hoursCtrl.text.trim().isEmpty ? null : hoursCtrl.text.trim(),
        extraInfo: extraInfoCtrl.text.trim().isEmpty ? null : extraInfoCtrl.text.trim(),
        imagePaths: imagePaths.toList(),
        autoApproveOffline: AppConfig.isOffline && autoApproveOffline.value,
      );

      _resetForm();

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().loadData();
      }
      if (Get.isRegistered<PlaceMapController>()) {
        Get.find<PlaceMapController>().loadMapData();
      }
      Get.find<CityController>().loadInitialData();

      Get.snackbar(
        'مکان ثبت شد',
        AppConfig.isOffline && autoApproveOffline.value
            ? 'مکان جدید در دیتابیس آفلاین ذخیره و منتشر شد'
            : 'مکان شما با موفقیت ثبت شد و پس از بررسی مدیر منتشر می‌شود',
      );
    } catch (e) {
      Get.snackbar('خطا در ثبت مکان', e.toString());
    } finally {
      isSubmitting.value = false;
    }
  }

  void _resetForm() {
    nameCtrl.clear();
    districtCtrl.clear();
    addressCtrl.clear();
    descCtrl.clear();
    phoneCtrl.clear();
    websiteCtrl.clear();
    hoursCtrl.clear();
    extraInfoCtrl.clear();
    imagePaths.clear();
  }
}
