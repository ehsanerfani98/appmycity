import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';

/// داده اولیه دیتابیس آفلاین.
///
/// استان‌ها و شهرها از فایل asset
/// [assets/data/iran_provinces_cities.json]
/// بارگذاری می‌شوند؛ شامل کل تقسیمات کشوری ایران تا سال ۱۴۰۴
/// (۳۱ استان و ۱۴۸۱ شهر با مختصات جغرافیایی).
class SeedData {
  static const String _datasetAsset = 'assets/data/iran_provinces_cities.json';

  /// خواندن فهرست استان‌ها و شهرهای ایران از asset
  static Future<List<dynamic>> _loadDataset() async {
    final raw = await rootBundle.loadString(_datasetAsset);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['provinces'] as List<dynamic>? ?? const []);
  }

  /// seed کامل برای نصب‌های جدید (onCreate)
  static Future<void> seed(Database db) async {
    final now = DateTime.now().toIso8601String();

    // 1. استان‌ها و شهرهای کامل ایران
    await refreshProvincesAndCities(db);

    // 2. کاربران و مکان‌های نمونه برای تست آفلاین
    final cityTehran = await _cityIdByProvince(db, 'تهران', 'تهران');
    final cityEsfahan =
        await _cityIdByProvince(db, 'اصفهان', 'اصفهان') ?? cityTehran;
    final cityShiraz = await _cityIdByProvince(db, 'شیراز', 'فارس') ?? cityTehran;
    final cityMashhad =
        await _cityIdByProvince(db, 'مشهد', 'خراسان رضوی') ?? cityTehran;
    final cityTabriz =
        await _cityIdByProvince(db, 'تبریز', 'آذربایجان شرقی') ?? cityTehran;
    final cityRasht = await _cityIdByProvince(db, 'رشت', 'گیلان') ?? cityTehran;

    // دسته‌بندی‌های اصلی و زیرمجموعه‌ها مطابق بخش ۴.۴ پروپوزال
    final categories = [
      // اصلی‌ها (1..5)
      {'id': 1, 'parent_id': null, 'name': 'خوراکی و نوشیدنی', 'icon_name': 'restaurant', 'color_hex': '#EA580C'},
      {'id': 2, 'parent_id': null, 'name': 'تفریح و گردشگری', 'icon_name': 'park', 'color_hex': '#0D9488'},
      {'id': 3, 'parent_id': null, 'name': 'خدمات خودرو', 'icon_name': 'car_repair', 'color_hex': '#2563EB'},
      {'id': 4, 'parent_id': null, 'name': 'خرید و بازار', 'icon_name': 'shopping_bag', 'color_hex': '#9333EA'},
      {'id': 5, 'parent_id': null, 'name': 'خدمات عمومی', 'icon_name': 'local_hospital', 'color_hex': '#DC2626'},

      // زیرمجموعه خوراکی و نوشیدنی
      {'id': 101, 'parent_id': 1, 'name': 'رستوران', 'icon_name': 'restaurant', 'color_hex': '#EA580C'},
      {'id': 102, 'parent_id': 1, 'name': 'فست‌فود', 'icon_name': 'fastfood', 'color_hex': '#EA580C'},
      {'id': 103, 'parent_id': 1, 'name': 'کافه', 'icon_name': 'cafe', 'color_hex': '#C2410C'},
      {'id': 104, 'parent_id': 1, 'name': 'بستنی‌فروشی', 'icon_name': 'icecream', 'color_hex': '#F97316'},
      {'id': 105, 'parent_id': 1, 'name': 'آبمیوه و بستنی', 'icon_name': 'icecream', 'color_hex': '#F97316'},
      {'id': 106, 'parent_id': 1, 'name': 'قنادی', 'icon_name': 'bakery', 'color_hex': '#EA580C'},
      {'id': 107, 'parent_id': 1, 'name': 'نانوایی', 'icon_name': 'bakery', 'color_hex': '#D97706'},
      {'id': 108, 'parent_id': 1, 'name': 'سفره‌خانه', 'icon_name': 'restaurant', 'color_hex': '#B45309'},

      // زیرمجموعه تفریح و گردشگری
      {'id': 201, 'parent_id': 2, 'name': 'باغ', 'icon_name': 'park', 'color_hex': '#0D9488'},
      {'id': 202, 'parent_id': 2, 'name': 'پارک', 'icon_name': 'park', 'color_hex': '#059669'},
      {'id': 203, 'parent_id': 2, 'name': 'مکان تاریخی', 'icon_name': 'museum', 'color_hex': '#0F766E'},
      {'id': 204, 'parent_id': 2, 'name': 'جاذبه گردشگری', 'icon_name': 'attractions', 'color_hex': '#0D9488'},
      {'id': 205, 'parent_id': 2, 'name': 'منطقه طبیعی', 'icon_name': 'landscape', 'color_hex': '#16A34A'},
      {'id': 206, 'parent_id': 2, 'name': 'آبشار', 'icon_name': 'landscape', 'color_hex': '#0284C7'},
      {'id': 207, 'parent_id': 2, 'name': 'کوه و طبیعت‌گردی', 'icon_name': 'landscape', 'color_hex': '#15803D'},
      {'id': 208, 'parent_id': 2, 'name': 'شهربازی', 'icon_name': 'attractions', 'color_hex': '#0D9488'},
      {'id': 209, 'parent_id': 2, 'name': 'مراکز تفریحی', 'icon_name': 'attractions', 'color_hex': '#0D9488'},

      // زیرمجموعه خدمات خودرو
      {'id': 301, 'parent_id': 3, 'name': 'مکانیکی', 'icon_name': 'car_repair', 'color_hex': '#2563EB'},
      {'id': 302, 'parent_id': 3, 'name': 'برق خودرو', 'icon_name': 'car_repair', 'color_hex': '#1D4ED8'},
      {'id': 303, 'parent_id': 3, 'name': 'تعویض روغنی', 'icon_name': 'car_repair', 'color_hex': '#2563EB'},
      {'id': 304, 'parent_id': 3, 'name': 'پنچرگیری', 'icon_name': 'car_repair', 'color_hex': '#3B82F6'},
      {'id': 305, 'parent_id': 3, 'name': 'کارواش', 'icon_name': 'local_car_wash', 'color_hex': '#0284C7'},
      {'id': 306, 'parent_id': 3, 'name': 'صافکاری و نقاشی', 'icon_name': 'car_repair', 'color_hex': '#1E40AF'},
      {'id': 307, 'parent_id': 3, 'name': 'باتری‌سازی', 'icon_name': 'car_repair', 'color_hex': '#2563EB'},

      // زیرمجموعه خرید و بازار
      {'id': 401, 'parent_id': 4, 'name': 'فروشگاه', 'icon_name': 'storefront', 'color_hex': '#9333EA'},
      {'id': 402, 'parent_id': 4, 'name': 'مرکز خرید', 'icon_name': 'shopping_bag', 'color_hex': '#7E22CE'},
      {'id': 403, 'parent_id': 4, 'name': 'بازار سنتی', 'icon_name': 'storefront', 'color_hex': '#A855F7'},
      {'id': 404, 'parent_id': 4, 'name': 'فروشگاه محلی', 'icon_name': 'storefront', 'color_hex': '#9333EA'},
      {'id': 405, 'parent_id': 4, 'name': 'صنایع دستی', 'icon_name': 'shopping_bag', 'color_hex': '#7E22CE'},

      // زیرمجموعه خدمات عمومی
      {'id': 501, 'parent_id': 5, 'name': 'درمانگاه', 'icon_name': 'local_hospital', 'color_hex': '#DC2626'},
      {'id': 502, 'parent_id': 5, 'name': 'داروخانه', 'icon_name': 'local_pharmacy', 'color_hex': '#EF4444'},
      {'id': 503, 'parent_id': 5, 'name': 'آرایشگاه', 'icon_name': 'content_cut', 'color_hex': '#E11D48'},
      {'id': 504, 'parent_id': 5, 'name': 'تعمیرات لوازم خانگی', 'icon_name': 'build', 'color_hex': '#B91C1C'},
      {'id': 505, 'parent_id': 5, 'name': 'خدمات کامپیوتری', 'icon_name': 'build', 'color_hex': '#DC2626'},
      {'id': 506, 'parent_id': 5, 'name': 'مراکز ورزشی', 'icon_name': 'fitness_center', 'color_hex': '#E11D48'},
    ];
    for (final cat in categories) {
      await db.insert('categories', cat);
    }

    if (cityTehran != null) {
      final users = [
        {'id': 1, 'phone': '09120000001', 'display_name': 'احسان عرفانی', 'city_id': cityTehran, 'created_at': now},
        {'id': 2, 'phone': '09120000002', 'display_name': 'سارا محمدی', 'city_id': cityTehran, 'created_at': now},
        {'id': 3, 'phone': '09130000003', 'display_name': 'امیرحسین رضایی', 'city_id': cityEsfahan, 'created_at': now},
      ];
      for (final u in users) {
        await db.insert('users', u);
      }

      final places = [
        {
          'id': 1,
          'user_id': 1,
          'city_id': cityTehran,
          'category_id': 103,
          'name': 'کافه باغ فردوس',
          'district': 'تجریش',
          'address': 'تهران، خیابان ولیعصر، باغ فردوس، محوطه موزه سینما',
          'latitude': 35.8027,
          'longitude': 51.4235,
          'description': 'فضای آرام و سرسبز با قهوه‌های تخصصی و کیک‌های خانگی در دل باغ تاریخی فردوس.',
          'phone': '02122705005',
          'website': 'https://instagram.com/cafebagheferdows',
          'working_hours': 'هر روز ۹:۰۰ تا ۲۳:۰۰',
          'extra_info': 'دارای فضای باز، اینترنت رایگان، مناسب مطالعه و دورهمی',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 4.8,
          'review_count': 2,
          'views_count': 340,
          'created_at': now,
        },
        {
          'id': 2,
          'user_id': 2,
          'city_id': cityTehran,
          'category_id': 202,
          'name': 'پل طبیعت و بوستان آب و آتش',
          'district': 'ونک',
          'address': 'تهران، بزرگراه حقانی، بعد از چهارراه جهان کودک',
          'latitude': 35.7540,
          'longitude': 51.4202,
          'description': 'بزرگ‌ترین پل پیاده‌راه غیرخودرویی ایران با چشم‌انداز بی‌نظیر به کوه‌های البرز و فضای تفریحی.',
          'phone': null,
          'website': null,
          'working_hours': '۲۴ ساعته',
          'extra_info': 'مناسب پیاده‌روی، عکاسی و گردش خانوادگی',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 4.9,
          'review_count': 1,
          'views_count': 520,
          'created_at': now,
        },
        {
          'id': 3,
          'user_id': 1,
          'city_id': cityTehran,
          'category_id': 101,
          'name': 'رستوران سنتی شرف‌الاسلامی',
          'district': 'بازار بزرگ',
          'address': 'تهران، بازار بزرگ، حیاط مسجد شاه، پلاک ۱۲',
          'latitude': 35.6762,
          'longitude': 51.4204,
          'description': 'یکی از قدیمی‌ترین رستوران‌های تهران با ته‌چین و کباب‌های اصیل ایرانی.',
          'phone': '02155620957',
          'website': null,
          'working_hours': '۱۱:۳۰ تا ۱۶:۰۰',
          'extra_info': 'پیشنهاد ویژه: ته‌چین مرغ و باقالی‌پلو با ماهیچه',
          'status': 'approved',
          'is_featured': 0,
          'is_hidden_gem': 1,
          'avg_rating': 4.6,
          'review_count': 1,
          'views_count': 210,
          'created_at': now,
        },
        {
          'id': 4,
          'user_id': 2,
          'city_id': cityTehran,
          'category_id': 301,
          'name': 'تعمیرگاه تخصصی خودرو پارس',
          'district': 'ستارخان',
          'address': 'تهران، خیابان ستارخان، بعد از برق آلستوم، پلاک ۱۴۲',
          'latitude': 35.7165,
          'longitude': 51.3562,
          'description': 'خدمات تخصصی مکانیکی، دیاگ، جلوبندی و تعویض روغن با قیمت منصفانه و ضمانت کار.',
          'phone': '02144218890',
          'website': null,
          'working_hours': 'شنبه تا پنجشنبه ۸:۳۰ تا ۲۰:۰۰',
          'extra_info': 'پذیرش خودروهای داخلی و خارجی',
          'status': 'approved',
          'is_featured': 0,
          'is_hidden_gem': 1,
          'avg_rating': 4.5,
          'review_count': 1,
          'views_count': 145,
          'created_at': now,
        },
        {
          'id': 5,
          'user_id': 1,
          'city_id': cityTehran,
          'category_id': 403,
          'name': 'بازار سنتی تجریش',
          'district': 'تجریش',
          'address': 'تهران، میدان تجریش، ابتدای خیابان شهرداری',
          'latitude': 35.8065,
          'longitude': 51.4292,
          'description': 'بازار پرجنب‌وجوش و سنتی شمال تهران با میوه‌های تازه، ادویه‌جات، صنایع دستی و خوراکی‌های محلی.',
          'phone': null,
          'website': null,
          'working_hours': '۹:۰۰ تا ۲۱:۳۰',
          'extra_info': 'دسترسی آسان با مترو تجریش',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 4.7,
          'review_count': 1,
          'views_count': 290,
          'created_at': now,
        },
        {
          'id': 6,
          'user_id': 2,
          'city_id': cityTehran,
          'category_id': 502,
          'name': 'داروخانه شبانه‌روزی ۱۳ آبان',
          'district': 'کریمخان',
          'address': 'تهران، خیابان کریمخان زند، نرسیده به میدان هفت‌تیر',
          'latitude': 35.7134,
          'longitude': 51.4245,
          'description': 'داروخانه معتبر شبانه‌روزی با موجودی کامل داروهای تخصصی و مشاوره دارویی.',
          'phone': '02188849011',
          'website': null,
          'working_hours': 'شبانه‌روزی (۲۴ ساعته)',
          'extra_info': 'طرف قرارداد با تمام بیمه‌های پایه و تکمیلی',
          'status': 'approved',
          'is_featured': 0,
          'is_hidden_gem': 0,
          'avg_rating': 4.4,
          'review_count': 1,
          'views_count': 195,
          'created_at': now,
        },
        {
          'id': 7,
          'user_id': 3,
          'city_id': cityEsfahan,
          'category_id': 203,
          'name': 'میدان نقش جهان',
          'district': 'مرکز شهر',
          'address': 'اصفهان، خیابان سپه، میدان نقش جهان',
          'latitude': 32.6572,
          'longitude': 51.6775,
          'description': 'یکی از زیباترین میادین تاریخی جهان ثبت‌شده در یونسکو با مسجد امام، عالی‌قاپو و بازار قیصریه.',
          'phone': null,
          'website': null,
          'working_hours': '۲۴ ساعته',
          'extra_info': 'بهترین زمان بازدید: عصر و غروب آفتاب',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 5.0,
          'review_count': 1,
          'views_count': 610,
          'created_at': now,
        },
        {
          'id': 8,
          'user_id': 3,
          'city_id': cityEsfahan,
          'category_id': 108,
          'name': 'چایخانه سنتی آزادگان (چاه حاج میرزا)',
          'district': 'نقش جهان',
          'address': 'اصفهان، میدان نقش جهان، بازار قیصریه، کوچه چاه حاج میرزا',
          'latitude': 32.6602,
          'longitude': 51.6779,
          'description': 'چایخانه تاریخی و موزه‌مانند با دکوراسیون عتیقه، چای زغالی و دوغ و گوشفیل اصیل اصفهان.',
          'phone': '03132211225',
          'website': null,
          'working_hours': '۹:۰۰ تا ۲۲:۰۰',
          'extra_info': 'یک مکان کمترشناخته‌شده اما فوق‌العاده جذاب در قلب بازار',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 1,
          'avg_rating': 4.9,
          'review_count': 1,
          'views_count': 320,
          'created_at': now,
        },
        {
          'id': 9,
          'user_id': 1,
          'city_id': cityShiraz,
          'category_id': 201,
          'name': 'باغ ارم شیراز',
          'district': 'ارم',
          'address': 'شیراز، خیابان ارم، نزدیک میدان ارم',
          'latitude': 29.6361,
          'longitude': 52.5254,
          'description': 'باغ تاریخی و گیاه‌شناسی مشهور شیراز با عمارت قاجاری و درختان سرو کهنسال.',
          'phone': '07132272538',
          'website': null,
          'working_hours': '۸:۰۰ تا ۲۰:۳۰',
          'extra_info': 'فصل بهار با عطر بهارنارنج بی‌نظیر است',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 4.8,
          'review_count': 1,
          'views_count': 410,
          'created_at': now,
        },
        {
          'id': 10,
          'user_id': 2,
          'city_id': cityMashhad,
          'category_id': 202,
          'name': 'بوستان کوهسنگی مشهد',
          'district': 'کوهسنگی',
          'address': 'مشهد، انتهای خیابان کوهسنگی',
          'latitude': 36.2806,
          'longitude': 59.5666,
          'description': 'پارک کوهستانی محبوب مشهد با چشم‌انداز شهر، موزه خراسان و مسیرهای پیاده‌روی.',
          'phone': null,
          'website': null,
          'working_hours': '۲۴ ساعته',
          'extra_info': 'دارای پارکینگ، کافه و رستوران در محوطه',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 4.7,
          'review_count': 1,
          'views_count': 280,
          'created_at': now,
        },
        {
          'id': 11,
          'user_id': 1,
          'city_id': cityTabriz,
          'category_id': 403,
          'name': 'بازار تاریخی تبریز',
          'district': 'مرکز شهر',
          'address': 'تبریز، خیابان جمهوری اسلامی',
          'latitude': 38.0811,
          'longitude': 46.2923,
          'description': 'بزرگ‌ترین بازار سرپوشیده آجری جهان با تیمچه‌ها و سراهای فرش و صنایع دستی.',
          'phone': null,
          'website': null,
          'working_hours': '۹:۰۰ تا ۲۰:۰۰',
          'extra_info': 'ثبت‌شده در فهرست میراث جهانی یونسکو',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 0,
          'avg_rating': 4.9,
          'review_count': 1,
          'views_count': 305,
          'created_at': now,
        },
        {
          'id': 12,
          'user_id': 2,
          'city_id': cityRasht,
          'category_id': 101,
          'name': 'رستوران محلی شورکولی رشت',
          'district': 'گلسار',
          'address': 'رشت، بلوار گلسار، ابتدای خیابان توحید',
          'latitude': 37.2953,
          'longitude': 49.5798,
          'description': 'غذاهای اصیل گیلانی مثل باقالی‌قاتق، میرزاقاسمی و کباب ترش در خانه‌ای با حیاط سنتی.',
          'phone': '01333121710',
          'website': null,
          'working_hours': '۱۲:۰۰ تا ۲۳:۰۰',
          'extra_info': 'پیشنهاد می‌شود قبل از مراجعه میز رزرو کنید',
          'status': 'approved',
          'is_featured': 1,
          'is_hidden_gem': 1,
          'avg_rating': 4.8,
          'review_count': 1,
          'views_count': 275,
          'created_at': now,
        },
      ];
      for (final place in places) {
        await db.insert('places', place);
      }

      final reviews = [
        {'place_id': 1, 'user_id': 2, 'rating': 5, 'comment': 'محیط فوق‌العاده آرام و دلنشینی دارد. قهوه دمی و کیک هویج عالی بود.', 'helpful_count': 6, 'created_at': now},
        {'place_id': 1, 'user_id': 3, 'rating': 5, 'comment': 'یکی از بهترین کافه‌های شمال تهران برای قرارهای دوستانه.', 'helpful_count': 3, 'created_at': now},
        {'place_id': 2, 'user_id': 1, 'rating': 5, 'comment': 'شب‌های پل طبیعت با نورپردازی و منظره شهر بی‌نظیر است.', 'helpful_count': 9, 'created_at': now},
        {'place_id': 3, 'user_id': 2, 'rating': 5, 'comment': 'ته‌چینش واقعاً خوش‌طعم و اصیل است. کمی شلوغ است ولی ارزشش را دارد.', 'helpful_count': 4, 'created_at': now},
        {'place_id': 4, 'user_id': 1, 'rating': 4, 'comment': 'برخورد محترمانه و کار دقیق، مشکل برق خودرو را سریع پیدا کردند.', 'helpful_count': 2, 'created_at': now},
        {'place_id': 5, 'user_id': 2, 'rating': 5, 'comment': 'حس و حال سنتی بازار تجریش همیشه جذاب است.', 'helpful_count': 5, 'created_at': now},
        {'place_id': 6, 'user_id': 1, 'rating': 4, 'comment': 'نصف شب هم باز است و اکثر داروهای کمیاب را دارد.', 'helpful_count': 7, 'created_at': now},
        {'place_id': 7, 'user_id': 1, 'rating': 5, 'comment': 'شاهکار معماری ایرانی! حتماً هنگام غروب سر بزنید.', 'helpful_count': 12, 'created_at': now},
        {'place_id': 8, 'user_id': 2, 'rating': 5, 'comment': 'دوغ و گوشفیل و فضای پر از اشیای قدیمی تجربه‌ای فراموش‌نشدنی بود.', 'helpful_count': 8, 'created_at': now},
        {'place_id': 9, 'user_id': 1, 'rating': 5, 'comment': 'بسیار تمیز و دیدنی با درختان سرسبز و عمارت تاریخی زیبا.', 'helpful_count': 4, 'created_at': now},
        {'place_id': 10, 'user_id': 1, 'rating': 5, 'comment': 'هوای عالی و چشم‌انداز فوق‌العاده روی شهر مشهد.', 'helpful_count': 3, 'created_at': now},
        {'place_id': 11, 'user_id': 2, 'rating': 5, 'comment': 'تیمچه مظفریه واقعاً چشم‌نواز است.', 'helpful_count': 5, 'created_at': now},
        {'place_id': 12, 'user_id': 1, 'rating': 5, 'comment': 'بهترین غذای گیلانی که تا به حال امتحان کرده‌ام.', 'helpful_count': 6, 'created_at': now},
      ];
      for (final r in reviews) {
        await db.insert('reviews', r);
      }
    }
  }

  /// درج کامل استان‌ها و شهرهای ایران (هم برای نصب جدید و هم به‌عنوان
  /// مهاجرت نسخه‌های قبلی در onUpgrade).
  ///
  /// استانی/شهری که از قبل با همان نام موجود باشد دوباره درج نمی‌شود تا
  /// ارجاع id رکوردهای کاربران و مکان‌های قدیمی حفظ شود؛ شهرهای نمونه
  /// قدیمی که در فهرست رسمی نیستند غیرفعال (is_active = 0) می‌شوند.
  static Future<void> refreshProvincesAndCities(Database db) async {
    final dataset = await _loadDataset();

    // استان‌های موجود در دیتابیس
    final provinceIdByName = <String, int>{};
    final provRows = await db.query('provinces', columns: ['id', 'name']);
    for (final row in provRows) {
      provinceIdByName[row['name'].toString()] = (row['id'] as num).toInt();
    }

    // شهرهای موجود در دیتابیس (قبل از درج‌های جدید)
    final existingCityKeys = <String>{};
    final cityRows = await db.query('cities', columns: ['province_id', 'name']);
    for (final row in cityRows) {
      existingCityKeys.add('${row['province_id']}|${row['name']}');
    }

    final validKeys = <String>{};
    final newCities = <Map<String, dynamic>>[];

    for (final p in dataset) {
      final provName = (p['name'] ?? '').toString().trim();
      if (provName.isEmpty) continue;

      int provinceId;
      if (provinceIdByName.containsKey(provName)) {
        provinceId = provinceIdByName[provName]!;
      } else {
        provinceId = await db.insert('provinces', {'name': provName});
        provinceIdByName[provName] = provinceId;
      }

      final citiesRaw = (p['cities'] as List<dynamic>? ?? const []);
      for (final c in citiesRaw) {
        final cityName = (c['name'] ?? '').toString().trim();
        if (cityName.isEmpty) continue;

        final key = '$provinceId|$cityName';
        if (validKeys.contains(key)) continue; // نام تکراری در همان استان
        validKeys.add(key);

        if (existingCityKeys.contains(key)) continue; // از قبل موجود است

        newCities.add({
          'province_id': provinceId,
          'name': cityName,
          'latitude': (c['lat'] as num).toDouble(),
          'longitude': (c['lon'] as num).toDouble(),
          'is_active': 1,
        });
      }
    }

    // درج گروهی شهرهای جدید
    if (newCities.isNotEmpty) {
      final insertBatch = db.batch();
      for (final row in newCities) {
        insertBatch.insert('cities', row);
      }
      await insertBatch.commit(noResult: true);
    }

    // غیرفعال‌سازی شهرهای نمونه قدیمی که در فهرست رسمی نیستند
    final deactivateBatch = db.batch();
    for (final row in cityRows) {
      final key = '${row['province_id']}|${row['name']}';
      if (!validKeys.contains(key)) {
        deactivateBatch.rawUpdate(
          'UPDATE cities SET is_active = 0 WHERE province_id = ? AND name = ?',
          [row['province_id'], row['name']],
        );
      }
    }
    await deactivateBatch.commit(noResult: true);
  }

  /// یافتن id شهر بر اساس نام شهر و نام استان
  static Future<int?> _cityIdByProvince(
    Database db,
    String cityName,
    String provinceName,
  ) async {
    final rows = await db.rawQuery('''
      SELECT c.id FROM cities c
      INNER JOIN provinces p ON p.id = c.province_id
      WHERE c.name = ? AND p.name = ? AND c.is_active = 1
      LIMIT 1
    ''', [cityName, provinceName]);
    if (rows.isEmpty) return null;
    return (rows.first['id'] as num).toInt();
  }
}
