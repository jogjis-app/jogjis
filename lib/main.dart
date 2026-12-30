import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'batik_background.dart';

/// JOGJIS - prototipe aplikasi panduan wisata Yogyakarta.
/// Seluruh halaman berada dalam satu berkas agar mudah dipelajari.
/// Data destinasi merupakan data contoh untuk prototipe, bukan data resmi terkini.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = JogjisState();
  runApp(JogjisApp(state: appState));
}

// ============================================================================
// PATH ASET LOKAL JOGJIS
// ============================================================================

const String kWelcome1Asset = 'assets/welcome_1.jpeg';
const String kWelcome2Asset = 'assets/welcome_2.jpeg';
const String kWelcome3Asset = 'assets/welcome_3.jpeg';
const String kWelcome4Asset = 'assets/welcome_4.jpeg';
const String kWelcome5Asset = 'assets/gudeg_yu_djum.jpeg';
const String kHeroBannerAsset = 'assets/hero_jogja.jpeg';

// ============================================================================
// BAHASA (INDONESIA & INGGRIS)
// ============================================================================

enum AppLanguage {
  id('id', 'Indonesia', 'ID'),
  en('en', 'English', 'EN');

  const AppLanguage(this.code, this.label, this.shortTag);

  final String code;
  final String label;
  final String shortTag;

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (item) => item.code == code,
      orElse: () => AppLanguage.id,
    );
  }
}

class JogjisStrings {
  const JogjisStrings(this.lang);

  final AppLanguage lang;

  static const Map<AppLanguage, Map<String, String>> _dict = {
    AppLanguage.id: {
      'app_title': 'JOGJIS - Jogja for Journey, Information & Stories',
      'brand_name': 'JOGJIS',
      'tagline': 'Jogja for Journey, Information & Stories',
      'loading_prepare': 'Menyiapkan data & preferensi...',
      'loading_assets': 'Memuat aset visual Yogyakarta...',
      'welcome_desc':
          'Temukan destinasi terbaik,\ncerita menarik, dan kuliner khas\nhanya dalam satu aplikasi.',
      'welcome_slide_2':
          'Nikmati panorama perbukitan\ndan megahnya ukiran tebing kapur\ndi Tebing Breksi.',
      'welcome_slide_3':
          'Menyelami jejak sejarah dan kemegahan\narsitektur candi Hindu kuno\ndi Candi Prambanan.',
      'welcome_slide_4':
          'Rasakan hembusan angin pantai selatan\ndan pesona matahari terbenam\ndi Pantai Parangtritis.',
      'welcome_slide_5':
          'Cicipi kelezatan kuliner khas Yogyakarta,\nmulai dari gudeg legendaris hingga\nkopi dan sajian lokal lainnya.',
      'start': 'Mulai',
      'next': 'Lanjut',
      'skip': 'Lewati',
      'nav_home': 'Beranda',
      'nav_explore': 'Jelajah',
      'nav_favorite': 'Favorit',
      'nav_plan': 'Rencana',
      'nav_profile': 'Profil',
      'greeting': 'Halo, Traveler!',
      'home_subtitle': 'Mau ke mana hari ini?',
      'no_notif': 'Tidak ada notifikasi baru di Yogyakarta.',
      'search_home_hint': 'Cari destinasi, budaya, kuliner...',
      'searching_places_home': 'Mencari rekomendasi di sekitar Jogja...',
      'no_suggestions_home': 'Tidak ada rekomendasi ditemukan.',
      'open_multi_map': 'Peta Multi-Destinasi',
      'hero_title': 'Jelajahi Keindahan\nKota Yogyakarta',
      'see_destinations': 'Lihat Destinasi',
      'cat_destinasi': 'Destinasi',
      'cat_kuliner_home': 'Kuliner',
      'cat_sejarah_home': 'Sejarah &\nBudaya',
      'cat_itinerary_home': 'Rencana\nPerjalanan',
      'stories_title': 'Cerita Jogja',
      'stories_subtitle': 'Kisah sejarah, budaya & kuliner',
      'story_read_time': 'mnt baca',
      'story_counter': 'Cerita',
      'story_copied': 'Tautan cerita disalin.',
      'story_fun_fact': 'Fakta Unik',
      'story_view_dest': 'Lihat Destinasi',
      'story_next': 'Cerita Berikutnya',
      'rec_for_you': 'Rekomendasi Untukmu',
      'see_all': 'Lihat Semua',
      'sub_culture_history': 'Budaya & Sejarah',
      'sub_nature': 'Wisata Alam',
      'popular': 'Populer di Yogyakarta',
      'explore_action': 'Jelajahi',
      'explore_title': 'Jelajahi Yogyakarta',
      'search_explore_hint': 'Cari tempat wisata atau kuliner',
      'cat_all': 'Semua',
      'cat_alam': 'Alam',
      'cat_budaya': 'Budaya',
      'cat_kuliner': 'Kuliner',
      'cat_pantai': 'Pantai',
      'cat_belanja': 'Belanja',
      'cat_petualangan': 'Petualangan',
      'found_places': 'tempat ditemukan',
      'sort_rec': 'Rekomendasi',
      'sort_rating': 'Rating tertinggi',
      'sort_name': 'Nama A-Z',
      'not_found_title': 'Destinasi tidak ditemukan',
      'not_found_msg': 'Coba kata kunci atau kategori yang berbeda.',
      'online_anchor_label': 'Titik acuan pencarian',
      'online_clear_anchor': 'Reset acuan',
      'online_nearby_title': 'Rekomendasi Online (OSM) di Sekitar',
      'online_loading': 'Memuat rekomendasi dari OpenStreetMap...',
      'online_empty': 'Tidak ada rekomendasi untuk filter ini.',
      'online_offline_badge': 'Mode Offline',
      'online_add_plan': '+ Rencana',
      'online_route_section': 'Rekomendasi di Rute Ini',
      'online_mode_around': 'Sekitar Rute',
      'online_mode_along': 'Sepanjang Rute',
      'online_refresh': 'Muat Ulang',
      'multi_map_hint': 'Cari banyak: malioboro, keraton, gudeg',
      'multi_map_searching': 'Mencari destinasi online...',
      'multi_map_empty': 'Belum ada hasil online untuk kata kunci ini.',
      'multi_map_pins': 'pin dipilih',
      'multi_map_route': 'Rute Pin',
      'multi_map_clear_route': 'Hapus Rute',
      'multi_map_add_all_plan': 'Simpan ke Rencana',
      'fav_title': 'Destinasi Favorit',
      'fav_empty_title': 'Belum ada favorit',
      'fav_empty_msg':
          'Tekan ikon hati pada destinasi untuk menyimpannya di sini.',
      'add_fav_tooltip': 'Simpan ke favorit',
      'remove_fav_tooltip': 'Hapus dari favorit',
      'plan_title': 'Rencana & Rute Perjalanan',
      'plan_subtitle': 'Susun dan petakan jalur kunjungan secara berurutan.',
      'plan_empty_title': 'Belum ada rencana',
      'plan_empty_msg':
          'Buka detail destinasi lalu pilih Tambahkan ke Rencana.',
      'delete_plan_tooltip': 'Hapus rencana',
      'plan_added_snack': 'Destinasi ditambahkan ke rencana perjalanan.',
      'open_route_maps': 'Buka Rute di Maps',
      'open_single_stop': 'Rute ke titik ini',
      'optimize_order': 'Urutkan Terdekat',
      'stops_label': 'titik',
      'est_distance': 'Jarak antar-titik',
      'est_time': 'Est. berkendara',
      'route_hint':
          'Urutan rute disusun dari kedekatan koordinat pada hari yang sama. '
          'Buka Rute di Maps untuk navigasi belokan penuh di Google Maps.',
      'my_location_title': 'Mulai dari Lokasi Saya',
      'my_location_tap': 'Ketuk tombol untuk deteksi GPS',
      'my_location_gps_off': 'Layanan lokasi (GPS) belum aktif.',
      'my_location_denied': 'Izin akses lokasi ditolak.',
      'my_location_error': 'Gagal mengambil lokasi saat ini.',
      'detect_btn': 'Deteksi',
      'update_btn': 'Perbarui',
      'reset_tooltip': 'Reset lokasi',
      'nav_start': 'Mulai Navigasi',
      'nav_stop': 'Hentikan',
      'nav_need_gps': 'Aktifkan GPS dan izinkan akses lokasi untuk navigasi.',
      'nav_next_target': 'Target berikutnya',
      'nav_remaining': 'Sisa jarak',
      'nav_eta': 'Est. waktu',
      'nav_bearing': 'Arah',
      'nav_center_me': 'Pusatkan ke posisi saya',
      'nav_fit_all': 'Tampilkan semua titik',
      'nav_fullscreen': 'Layar penuh',
      'nav_next_stop': 'Target berikutnya',
      'route_retry': 'Coba lagi',
      'route_fallback_err':
          'OSRM gagal memuat jalur jalan, tampil garis lurus.',
      'profile_title': 'Profil',
      'profile_role': 'Traveler JOGJIS',
      'profile_desc': 'Jelajahi Yogyakarta dengan lebih mudah',
      'edit_name': 'Ubah Nama',
      'name_hint': 'Masukkan nama traveler',
      'save': 'Simpan',
      'cancel': 'Batal',
      'change_photo': 'Ubah Foto Profil',
      'pick_gallery': 'Pilih dari Galeri',
      'pick_camera': 'Ambil Selfie (Kamera)',
      'remove_photo': 'Hapus Foto',
      'photo_error': 'Gagal memuat foto.',
      'language': 'Bahasa',
      'choose_language': 'Pilih Bahasa',
      'dark_mode': 'Mode gelap',
      'dark_mode_sub': 'Ubah tampilan terang atau gelap',
      'saved_dest': 'Destinasi tersimpan',
      'trip_plans_count': 'Rencana perjalanan',
      'about_jogjis': 'Tentang JOGJIS',
      'about_sub': 'Prototipe panduan wisata Yogyakarta',
      'about_app_name': 'JOGJIS',
      'about_legal':
          'Aplikasi demonstrasi. Pencarian online memakai Nominatim/Photon, cache lokal & OSRM.',
      'back_to_welcome': 'Kembali ke Halaman Judul',
      'profile_note':
          'Catatan: harga tiket, jam operasional, dan fasilitas pada prototipe '
          'perlu diverifikasi sebelum digunakan sebagai informasi publik.',
      'about_dest': 'Tentang destinasi',
      'address': 'Alamat',
      'hours': 'Jam kunjungan',
      'ticket': 'Tiket / biaya',
      'facilities': 'Fasilitas',
      'open_maps': 'Buka lokasi di Google Maps',
      'add_to_plan': 'Tambahkan ke Rencana',
      'maps_error': 'Tidak dapat membuka Google Maps.',
      'detail_note':
          'Informasi pada aplikasi ini merupakan data prototipe. '
          'Pastikan memeriksa harga, jam buka, dan kondisi lokasi '
          'melalui pengelola sebelum berkunjung.',
      'fac_photo': 'Area foto',
      'fac_guide': 'Pemandu lokal',
      'fac_walk': 'Area pejalan kaki',
      'fac_parking': 'Area parkir',
      'fac_stall': 'Warung',
      'fac_stage': 'Area pertunjukan',
      'fac_pedestrian': 'Pedestrian',
      'fac_shopping': 'Area belanja',
      'fac_culinary': 'Kuliner',
      'fac_transit': 'Transportasi umum',
      'fac_museum': 'Museum',
      'fac_guide_short': 'Pemandu',
      'fac_toilet': 'Toilet',
      'fac_food': 'Area makan',
      'fac_atv': 'Penyewaan ATV',
      'fac_resto': 'Restoran',
      'fac_safety': 'Perlengkapan keselamatan',
      'fac_shower': 'Kamar bilas',
      'fac_tour': 'Tur museum',
      'fac_souvenir': 'Toko suvenir',
      'fac_stop': 'Area singgah',
      'fac_view': 'Pemandangan',
      'fac_activity_guide': 'Pemandu aktivitas',
      'fac_takeaway': 'Layanan bawa pulang',
      'fac_digital_pay': 'Pembayaran digital pada sebagian toko',
      'fac_gallery': 'Galeri',
    },
    AppLanguage.en: {
      'app_title': 'JOGJIS - Jogja, Journey Information and Stories',
      'brand_name': 'JOGJIS',
      'tagline': 'Jogja, Journey Information and Stories',
      'loading_prepare': 'Preparing data & preferences...',
      'loading_assets': 'Loading Yogyakarta visual assets...',
      'welcome_desc':
          'Discover top destinations,\nengaging stories, and local cuisine\nall in one app.',
      'welcome_slide_2':
          'Enjoy hillside panoramas\nand carved limestone cliffs\nat Tebing Breksi.',
      'welcome_slide_3':
          'Dive into history and towering\nancient Hindu architecture\nat Prambanan Temple.',
      'welcome_slide_4':
          'Feel the southern sea breeze\nand golden sunset views\nat Parangtritis Beach.',
      'welcome_slide_5':
          'Savor signature Yogyakarta cuisine,\nfrom legendary gudeg to local coffee\nand traditional dishes.',
      'start': 'Get Started',
      'next': 'Next',
      'skip': 'Skip',
      'nav_home': 'Home',
      'nav_explore': 'Explore',
      'nav_favorite': 'Favorites',
      'nav_plan': 'Itinerary',
      'nav_profile': 'Profile',
      'greeting': 'Hello, Traveler!',
      'home_subtitle': 'Where would you like to go today?',
      'no_notif': 'No new notifications in Yogyakarta.',
      'search_home_hint': 'Search destinations, culture, food...',
      'searching_places_home': 'Searching places around Jogja...',
      'no_suggestions_home': 'No matching recommendations found.',
      'open_multi_map': 'Multi-Place Map',
      'hero_title': 'Explore the Beauty\nof Yogyakarta',
      'see_destinations': 'See Destinations',
      'cat_destinasi': 'Destinations',
      'cat_kuliner_home': 'Culinary',
      'cat_sejarah_home': 'History &\nCulture',
      'cat_itinerary_home': 'Itinerary',
      'stories_title': 'Jogja Stories',
      'stories_subtitle': 'History, culture & culinary tales',
      'story_read_time': 'min read',
      'story_counter': 'Story',
      'story_copied': 'Story link copied.',
      'story_fun_fact': 'Fun Fact',
      'story_view_dest': 'View Destination',
      'story_next': 'Next Story',
      'rec_for_you': 'Recommended For You',
      'see_all': 'See All',
      'sub_culture_history': 'Culture & History',
      'sub_nature': 'Nature',
      'popular': 'Popular in Yogyakarta',
      'explore_action': 'Explore',
      'explore_title': 'Explore Yogyakarta',
      'search_explore_hint': 'Search places or culinary spots',
      'cat_all': 'All',
      'cat_alam': 'Nature',
      'cat_budaya': 'Culture',
      'cat_kuliner': 'Culinary',
      'cat_pantai': 'Beach',
      'cat_belanja': 'Shopping',
      'cat_petualangan': 'Adventure',
      'found_places': 'places found',
      'sort_rec': 'Recommended',
      'sort_rating': 'Highest rating',
      'sort_name': 'Name A-Z',
      'not_found_title': 'No destinations found',
      'not_found_msg': 'Try a different keyword or category.',
      'online_anchor_label': 'Search anchor',
      'online_clear_anchor': 'Clear anchor',
      'online_nearby_title': 'Online Recommendations (OSM) Nearby',
      'online_loading': 'Loading places from OpenStreetMap...',
      'online_empty': 'No recommendations for this filter.',
      'online_offline_badge': 'Offline Mode',
      'online_add_plan': '+ Plan',
      'online_route_section': 'Recommendations Along Route',
      'online_mode_around': 'Around Route',
      'online_mode_along': 'Along Route',
      'online_refresh': 'Refresh',
      'multi_map_hint': 'Search multiple: malioboro, keraton, gudeg',
      'multi_map_searching': 'Searching online places...',
      'multi_map_empty': 'No online results for this query.',
      'multi_map_pins': 'pins selected',
      'multi_map_route': 'Route Pins',
      'multi_map_clear_route': 'Clear Route',
      'multi_map_add_all_plan': 'Save to Plan',
      'fav_title': 'Favorite Destinations',
      'fav_empty_title': 'No favorites yet',
      'fav_empty_msg':
          'Tap the heart icon on any destination to save it here.',
      'add_fav_tooltip': 'Save to favorites',
      'remove_fav_tooltip': 'Remove from favorites',
      'plan_title': 'Trip Plans & Route',
      'plan_subtitle': 'Organize and map your daily stops in order.',
      'plan_empty_title': 'No trip plans yet',
      'plan_empty_msg': 'Open a destination and tap Add to Itinerary.',
      'delete_plan_tooltip': 'Remove plan',
      'plan_added_snack': 'Added to your trip itinerary.',
      'open_route_maps': 'Open Route in Maps',
      'open_single_stop': 'Route to stop',
      'optimize_order': 'Order Nearest',
      'stops_label': 'stops',
      'est_distance': 'Point-to-point dist.',
      'est_time': 'Est. drive time',
      'route_hint':
          'Stops on the same day are ordered by coordinate proximity. '
          'Open Route in Maps for full turn-by-turn navigation in Google Maps.',
      'my_location_title': 'Start from My Location',
      'my_location_tap': 'Tap button to detect GPS',
      'my_location_gps_off': 'GPS / Location service is turned off.',
      'my_location_denied': 'Location permission denied.',
      'my_location_error': 'Failed to get current location.',
      'detect_btn': 'Detect',
      'update_btn': 'Update',
      'reset_tooltip': 'Reset location',
      'nav_start': 'Start Navigation',
      'nav_stop': 'Stop',
      'nav_need_gps': 'Enable GPS and grant location permission to navigate.',
      'nav_next_target': 'Next target',
      'nav_remaining': 'Remaining',
      'nav_eta': 'Est. time',
      'nav_bearing': 'Heading',
      'nav_center_me': 'Center on my location',
      'nav_fit_all': 'Fit all stops',
      'nav_fullscreen': 'Full screen',
      'nav_next_stop': 'Next stop',
      'route_retry': 'Retry',
      'route_fallback_err':
          'OSRM failed to load road route; showing straight line.',
      'profile_title': 'Profile',
      'profile_role': 'JOGJIS Traveler',
      'profile_desc': 'Explore Yogyakarta with greater ease',
      'edit_name': 'Edit Name',
      'name_hint': 'Enter traveler name',
      'save': 'Save',
      'cancel': 'Cancel',
      'change_photo': 'Change Profile Photo',
      'pick_gallery': 'Choose from Gallery',
      'pick_camera': 'Take Selfie (Camera)',
      'remove_photo': 'Remove Photo',
      'photo_error': 'Failed to load photo.',
      'language': 'Language',
      'choose_language': 'Choose Language',
      'dark_mode': 'Dark mode',
      'dark_mode_sub': 'Switch between light and dark theme',
      'saved_dest': 'Saved destinations',
      'trip_plans_count': 'Trip plans',
      'about_jogjis': 'About JOGJIS',
      'about_sub': 'Yogyakarta travel guide prototype',
      'about_app_name': 'JOGJIS',
      'about_legal':
          'Demo application. Online search uses Nominatim/Photon, local cache & OSRM.',
      'back_to_welcome': 'Back to Welcome Screen',
      'profile_note':
          'Note: ticket prices, opening hours, and facilities in this prototype '
          'should be verified before publishing.',
      'about_dest': 'About destination',
      'address': 'Address',
      'hours': 'Visiting hours',
      'ticket': 'Tickets / fees',
      'facilities': 'Facilities',
      'open_maps': 'Open in Google Maps',
      'add_to_plan': 'Add to Itinerary',
      'maps_error': 'Unable to open Google Maps.',
      'detail_note':
          'Information in this app is prototype data. Please check prices, '
          'opening hours, and site conditions with operators before visiting.',
      'fac_photo': 'Photo spot',
      'fac_guide': 'Local guide',
      'fac_walk': 'Walking area',
      'fac_parking': 'Parking area',
      'fac_stall': 'Food stall',
      'fac_stage': 'Performance area',
      'fac_pedestrian': 'Pedestrian',
      'fac_shopping': 'Shopping area',
      'fac_culinary': 'Culinary',
      'fac_transit': 'Public transit',
      'fac_museum': 'Museum',
      'fac_guide_short': 'Guide',
      'fac_toilet': 'Restroom',
      'fac_food': 'Dining area',
      'fac_atv': 'ATV rental',
      'fac_resto': 'Restaurant',
      'fac_safety': 'Safety gear',
      'fac_shower': 'Shower room',
      'fac_tour': 'Museum tour',
      'fac_souvenir': 'Souvenir shop',
      'fac_stop': 'Rest area',
      'fac_view': 'Scenic view',
      'fac_activity_guide': 'Activity guide',
      'fac_takeaway': 'Takeaway',
      'fac_digital_pay': 'Digital payment at selected shops',
      'fac_gallery': 'Gallery',
    },
  };

  static const Map<String, String> _categoryKeys = {
    'Semua': 'cat_all',
    'Alam': 'cat_alam',
    'Budaya': 'cat_budaya',
    'Kuliner': 'cat_kuliner',
    'Pantai': 'cat_pantai',
    'Belanja': 'cat_belanja',
    'Petualangan': 'cat_petualangan',
  };

  static const Map<String, String> _facilityKeys = {
    'Area foto': 'fac_photo',
    'Pemandu lokal': 'fac_guide',
    'Area pejalan kaki': 'fac_walk',
    'Area parkir': 'fac_parking',
    'Warung': 'fac_stall',
    'Area pertunjukan': 'fac_stage',
    'Pedestrian': 'fac_pedestrian',
    'Area belanja': 'fac_shopping',
    'Kuliner': 'fac_culinary',
    'Transportasi umum': 'fac_transit',
    'Museum': 'fac_museum',
    'Pemandu': 'fac_guide_short',
    'Toilet': 'fac_toilet',
    'Area makan': 'fac_food',
    'Penyewaan ATV': 'fac_atv',
    'Restoran': 'fac_resto',
    'Perlengkapan keselamatan': 'fac_safety',
    'Kamar bilas': 'fac_shower',
    'Tur museum': 'fac_tour',
    'Toko suvenir': 'fac_souvenir',
    'Area singgah': 'fac_stop',
    'Pemandangan': 'fac_view',
    'Pemandu aktivitas': 'fac_activity_guide',
    'Layanan bawa pulang': 'fac_takeaway',
    'Pembayaran digital pada sebagian toko': 'fac_digital_pay',
    'Galeri': 'fac_gallery',
  };

  String t(String key) =>
      _dict[lang]?[key] ?? _dict[AppLanguage.id]![key] ?? key;

  String categoryLabel(String categoryKey) {
    final key = _categoryKeys[categoryKey];
    return key != null ? t(key) : categoryKey;
  }

  String facilityLabel(String raw) {
    final key = _facilityKeys[raw];
    return key != null ? t(key) : raw;
  }
}

// ============================================================================
// MODEL DATA, PENCARIAN ONLINE MULTI-DESTINASI & HYBRID (OSM + CACHE)
// ============================================================================

class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.category,
    required this.shortDescription,
    required this.description,
    required this.assetPath,
    required this.rating,
    required this.address,
    required this.hours,
    required this.ticketPrice,
    required this.facilities,
    required this.latitude,
    required this.longitude,
    this.isCulinary = false,
    this.tags = const [],
    this.enShortDescription,
    this.enDescription,
    this.enHours,
    this.enTicketPrice,
  });

  final String id;
  final String name;
  final String category;
  final String shortDescription;
  final String description;
  final String assetPath;
  final double rating;
  final String address;
  final String hours;
  final String ticketPrice;
  final List<String> facilities;
  final double latitude;
  final double longitude;
  final bool isCulinary;
  final List<String> tags;

  final String? enShortDescription;
  final String? enDescription;
  final String? enHours;
  final String? enTicketPrice;

  String localizedShortDesc(AppLanguage lang) => lang == AppLanguage.en
      ? (enShortDescription ?? shortDescription)
      : shortDescription;

  String localizedDesc(AppLanguage lang) =>
      lang == AppLanguage.en ? (enDescription ?? description) : description;

  String localizedHours(AppLanguage lang) =>
      lang == AppLanguage.en ? (enHours ?? hours) : hours;

  String localizedTicket(AppLanguage lang) =>
      lang == AppLanguage.en ? (enTicketPrice ?? ticketPrice) : ticketPrice;
}

class JogjaStory {
  const JogjaStory({
    required this.id,
    required this.destinationId,
    required this.titleId,
    required this.titleEn,
    required this.category,
    required this.readMinutes,
    required this.assetPath,
    required this.bodyId,
    required this.bodyEn,
    required this.funFactId,
    required this.funFactEn,
  });

  final String id;
  final String destinationId;
  final String titleId;
  final String titleEn;
  final String category;
  final int readMinutes;
  final String assetPath;
  final List<String> bodyId;
  final List<String> bodyEn;
  final String funFactId;
  final String funFactEn;

  String title(AppLanguage lang) => lang == AppLanguage.en ? titleEn : titleId;
  List<String> body(AppLanguage lang) =>
      lang == AppLanguage.en ? bodyEn : bodyId;
  String funFact(AppLanguage lang) =>
      lang == AppLanguage.en ? funFactEn : funFactId;
}

const List<JogjaStory> jogjaStories = [
  JogjaStory(
    id: 'story-taman-sari',
    destinationId: 'taman-sari',
    titleId: 'Rahasia Lorong Bawah Tanah Taman Sari',
    titleEn: 'Secrets of Taman Sari’s Underground Tunnels',
    category: 'Budaya',
    readMinutes: 2,
    assetPath: 'assets/taman_sari.jpg',
    bodyId: [
      'Dibangun pada masa Sultan Hamengkubuwono I pada abad ke-18, Taman Sari bukan sekadar taman pemandian kerajaan yang indah.',
      'Kompleks ini dirancang juga sebagai benteng pertahanan dengan lorong bawah tanah dan masjid melingkar yang ikonik, yaitu Sumur Gumuling.',
      'Suasana tenang kolam Umbul Pasiraman hingga hari ini masih menyimpan perpaduan arsitektur Jawa dan Portugis yang memukau.',
    ],
    bodyEn: [
      'Built in the 18th century during the reign of Sultan Hamengkubuwono I, Taman Sari was far more than a scenic royal bathing garden.',
      'The complex also functioned as a hidden fortress complete with underground passages and the iconic circular Sumur Gumuling mosque.',
      'Today, the serene Umbul Pasiraman pools still showcase a striking blend of Javanese and Portuguese architectural influences.',
    ],
    funFactId:
        'Akustik di tengah Sumur Gumuling dirancang agar suara imam menggema jernih tanpa pengeras suara.',
    funFactEn:
        'The acoustics at the center of Sumur Gumuling naturally amplify the imam’s voice without microphones.',
  ),
  JogjaStory(
    id: 'story-prambanan',
    destinationId: 'prambanan',
    titleId: 'Legenda Roro Jonggrang & 1.000 Candi',
    titleEn: 'The Legend of Roro Jonggrang & 1,000 Temples',
    category: 'Budaya',
    readMinutes: 3,
    assetPath: 'assets/candi_prambanan.jpg',
    bodyId: [
      'Di balik kemegahan Candi Prambanan, masyarakat Jogja mewarisi legenda cinta dan tantangan membangun seribu candi dalam semalam.',
      'Ketika Bandung Bondowoso hampir selesai membangun, Roro Jonggrang membunyikan lesung agar fajar tampak datang lebih cepat.',
      'Terlepas dari legendanya, Prambanan merupakan salah satu kompleks candi Hindu terbesar di Asia Tenggara yang dibangun abad ke-9.',
    ],
    bodyEn: [
      'Behind Prambanan’s towering spires lives a beloved Javanese legend about building a thousand temples in a single night.',
      'As Bandung Bondowoso neared completion, Roro Jonggrang had villagers pound rice mortars to mimic the sound of dawn.',
      'Beyond folklore, Prambanan stands as one of Southeast Asia’s grandest 9th-century Hindu temple compounds.',
    ],
    funFactId:
        'Relief di dinding Candi Siwa dan Brahma mengisahkan epos Ramayana secara berurutan.',
    funFactEn:
        'The stone reliefs along the Shiva and Brahma temples narrate the Ramayana epic in sequence.',
  ),
  JogjaStory(
    id: 'story-gudeg',
    destinationId: 'gudeg-yu-djum',
    titleId: 'Asal-Usul Gudeg Manis Khas Jogja',
    titleEn: 'The Origin of Yogyakarta’s Sweet Gudeg',
    category: 'Kuliner',
    readMinutes: 2,
    assetPath: 'assets/gudeg_yu_djum.jpg',
    bodyId: [
      'Nama gudeg konon berasal dari istilah Jawa "hangudek" yang berarti mengaduk, merujuk pada proses memasak nangka muda berjam-jam.',
      'Awalnya, gudeg dibuat dari hasil kebun sekitar hutan yang melimpah seperti nangka muda, kelapa, dan gula aren.',
      'Kini kawasan Wijilan menjadi pusat kuliner gudeg legendaris yang selalu diburu wisatawan dari pagi hingga malam.',
    ],
    bodyEn: [
      'The name gudeg is said to come from the Javanese word "hangudek" (to stir), describing the slow-cooking of young jackfruit for hours.',
      'Early recipes relied on abundant local ingredients such as young jackfruit, coconut milk, and palm sugar.',
      'Today, the Wijilan district is famous as the heart of legendary gudeg eateries visited from dawn till night.',
    ],
    funFactId:
        'Daun jati sering digunakan saat memasak gudeg untuk memberi warna cokelat kemerahan alami.',
    funFactEn:
        'Teak leaves are traditionally added during cooking to give gudeg its signature reddish-brown color.',
  ),
  JogjaStory(
    id: 'story-malioboro',
    destinationId: 'malioboro',
    titleId: 'Sumbu Filosofis di Sepanjang Malioboro',
    titleEn: 'The Philosophical Axis Along Malioboro',
    category: 'Belanja',
    readMinutes: 2,
    assetPath: 'assets/malioboro.jpg',
    bodyId: [
      'Jalan Malioboro berada tepat di garis imajiner Sumbu Filosofis yang menghubungkan Gunung Merapi, Tugu, Keraton, hingga Pantai Selatan.',
      'Kawasan ini dulunya menjadi jalur prosesi kerajaan yang kemudian berkembang menjadi pusat perdagangan, budaya, dan ruang publik.',
      'Berjalan kaki di bawah lampu temaram Malioboro selalu memberi rasa akrab bagi siapa pun yang berkunjung ke Yogyakarta.',
    ],
    bodyEn: [
      'Malioboro Street lies along Yogyakarta’s Philosophical Axis linking Mount Merapi, Tugu Monument, the Palace, and the Southern Sea.',
      'Once a royal ceremonial corridor, it gradually evolved into a vibrant hub for trade, arts, and public gatherings.',
      'An evening stroll under Malioboro’s warm street lamps remains one of the most memorable Jogja experiences.',
    ],
    funFactId:
        'Sumbu Filosofis Yogyakarta resmi diakui sebagai Warisan Budaya Dunia UNESCO pada 2023.',
    funFactEn:
        'Yogyakarta’s Cosmological Axis was officially inscribed as a UNESCO World Heritage Site in 2023.',
  ),
];

class OnlineMapsSearchService {
  static const Map<String, String> _headers = {
    'User-Agent': 'JOGJIS-Tourism-App/1.0 (yogyakarta)',
  };

  static final Map<String, List<Destination>> _cache = {};

  static Future<List<Destination>> searchOnline(
    String rawQuery, {
    String languageCode = 'id',
  }) async {
    final terms = rawQuery
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.length >= 2)
        .toList();
    if (terms.isEmpty) return [];

    final merged = <String, Destination>{};
    for (final term in terms) {
      final key = '${term.toLowerCase()}_$languageCode';
      var list = _cache[key];
      if (list == null) {
        list = await _searchSingleTerm(term, languageCode: languageCode);
        if (list.isNotEmpty) {
          _cache[key] = list;
        }
      }
      for (final d in list) {
        final dedupKey =
            '${d.name.toLowerCase()}_${d.latitude.toStringAsFixed(3)}_${d.longitude.toStringAsFixed(3)}';
        merged.putIfAbsent(dedupKey, () => d);
      }
    }
    return merged.values.toList();
  }

  static Future<List<Destination>> _searchSingleTerm(
    String query, {
    String languageCode = 'id',
  }) async {
    final lower = query.toLowerCase();
    final qWithJogja = lower.contains('jogja') || lower.contains('yogyakarta')
        ? query
        : '$query Yogyakarta';

    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': qWithJogja,
        'format': 'jsonv2',
        'limit': '12',
        'addressdetails': '1',
        'accept-language': languageCode,
        'viewbox': '110.0, -7.5, 110.9, -8.25',
        'bounded': '1',
      });

      final resp = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 7));
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body);
        if (decoded is List && decoded.isNotEmpty) {
          return decoded.map((e) {
            final map = e as Map<String, dynamic>;
            final rawName = (map['name'] as String?)?.trim();
            final displayParts = (map['display_name'] as String? ?? 'Yogyakarta')
                .split(',')
                .map((s) => s.trim())
                .where((s) => s.isNotEmpty)
                .toList();
            final name = (rawName != null && rawName.isNotEmpty)
                ? rawName
                : (displayParts.isNotEmpty ? displayParts.first : query);
            final lat =
                double.tryParse(map['lat']?.toString() ?? '') ?? -7.7956;
            final lon =
                double.tryParse(map['lon']?.toString() ?? '') ?? 110.3695;
            final address = displayParts.take(3).join(', ');
            final category = _guessCategory(
              map['type']?.toString() ?? '',
              name,
            );

            return Destination(
              id: 'nom_${map['place_id']}',
              name: name,
              category: category,
              shortDescription: address.isNotEmpty ? address : 'Yogyakarta',
              enShortDescription: address.isNotEmpty ? address : 'Yogyakarta',
              description:
                  '$name ditemukan secara online melalui OpenStreetMap (Nominatim). '
                  'Alamat: $address.',
              enDescription:
                  '$name found online via OpenStreetMap (Nominatim). '
                  'Address: $address.',
              assetPath: 'assets/hero_jogja.jpeg',
              rating: 4.6,
              address: address.isNotEmpty ? address : 'Yogyakarta',
              hours: 'Periksa jam buka di Google Maps.',
              enHours: 'Check opening hours on Google Maps.',
              ticketPrice: 'Periksa biaya di lokasi',
              enTicketPrice: 'Check fees on site',
              facilities: const ['Area parkir', 'Pemandangan'],
              latitude: lat,
              longitude: lon,
              isCulinary: category == 'Kuliner',
            );
          }).toList();
        }
      }
    } catch (_) {}

    try {
      final uri = Uri.https('photon.komoot.io', '/api/', {
        'q': qWithJogja,
        'limit': '12',
        'lat': '-7.7956',
        'lon': '110.3695',
      });
      final resp = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 7));
      if (resp.statusCode == 200) {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        final features = json['features'] as List<dynamic>? ?? const [];
        return features.map((f) {
          final map = f as Map<String, dynamic>;
          final props = map['properties'] as Map<String, dynamic>? ?? const {};
          final geometry = map['geometry'] as Map<String, dynamic>? ?? const {};
          final coords = geometry['coordinates'] as List<dynamic>? ??
              const [110.3695, -7.7956];
          final lon = (coords[0] as num).toDouble();
          final lat = (coords[1] as num).toDouble();
          final name = (props['name'] as String? ?? query).trim();
          final street = props['street'] as String? ?? '';
          final city = props['city'] as String? ??
              props['county'] as String? ??
              'Yogyakarta';
          final addr = [street, city].where((s) => s.isNotEmpty).join(', ');
          final category = _guessCategory(
            props['osm_value']?.toString() ?? '',
            name,
          );

          return Destination(
            id: 'ph_${props['osm_id']}_${lat.toStringAsFixed(3)}',
            name: name.isEmpty ? query : name,
            category: category,
            shortDescription: addr.isNotEmpty ? addr : 'Yogyakarta',
            enShortDescription: addr.isNotEmpty ? addr : 'Yogyakarta',
            description:
                '$name ditemukan secara online melalui Photon. Alamat: $addr.',
            enDescription: '$name found online via Photon. Address: $addr.',
            assetPath: 'assets/hero_jogja.jpeg',
            rating: 4.5,
            address: addr.isNotEmpty ? addr : 'Yogyakarta',
            hours: 'Periksa jam buka di Google Maps.',
            enHours: 'Check opening hours on Google Maps.',
            ticketPrice: 'Periksa biaya di lokasi',
            enTicketPrice: 'Check fees on site',
            facilities: const ['Area parkir', 'Pemandangan'],
            latitude: lat,
            longitude: lon,
            isCulinary: category == 'Kuliner',
          );
        }).toList();
      }
    } catch (_) {}

    return [];
  }

  static String _guessCategory(String osmType, String name) {
    final text = '$osmType $name'.toLowerCase();
    if (RegExp(
      r'restaurant|cafe|kuliner|gudeg|sate|bakmi|warung|kopi|makan|bakery',
    ).hasMatch(text)) {
      return 'Kuliner';
    }
    if (RegExp(r'beach|pantai').hasMatch(text)) return 'Pantai';
    if (RegExp(
      r'museum|candi|temple|keraton|monumen|tugu|sejarah|gallery',
    ).hasMatch(text)) {
      return 'Budaya';
    }
    if (RegExp(r'mall|market|pasar|toko|malioboro|belanja|shop')
        .hasMatch(text)) {
      return 'Belanja';
    }
    return 'Alam';
  }
}
class OnlinePlaceCandidate {
  const OnlinePlaceCandidate({
    required this.id,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.address = '',
    this.rating,
    this.isLocal = false,
  });

  final String id;
  final String name;
  final String category;
  final double latitude;
  final double longitude;
  final String address;
  final double? rating;
  final bool isLocal;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'lat': latitude,
        'lng': longitude,
        'addr': address,
        'rating': rating,
        'isLocal': isLocal,
      };

  factory OnlinePlaceCandidate.fromJson(Map<String, dynamic> json) {
    return OnlinePlaceCandidate(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lng'] as num).toDouble(),
      address: json['addr'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble(),
      isLocal: json['isLocal'] as bool? ?? false,
    );
  }

  Destination toDestination() {
    return Destination(
      id: isLocal ? id : 'osm_$id',
      name: name,
      category: category,
      shortDescription: address.isNotEmpty
          ? address
          : (isLocal
              ? 'Rekomendasi lokal kurasi Yogyakarta.'
              : 'Rekomendasi OpenStreetMap di sekitar Yogyakarta.'),
      enShortDescription: address.isNotEmpty
          ? address
          : (isLocal
              ? 'Curated local Yogyakarta recommendation.'
              : 'OpenStreetMap recommendation around Yogyakarta.'),
      description: isLocal
          ? '$name merupakan rekomendasi kurasi lokal Yogyakarta. '
              '${address.isNotEmpty ? 'Alamat: $address.' : ''}'
          : '$name ditemukan melalui OpenStreetMap (Overpass API). '
              '${address.isNotEmpty ? 'Alamat: $address.' : ''}',
      enDescription: isLocal
          ? '$name is a curated local Yogyakarta recommendation. '
              '${address.isNotEmpty ? 'Address: $address.' : ''}'
          : '$name retrieved via OpenStreetMap (Overpass API). '
              '${address.isNotEmpty ? 'Address: $address.' : ''}',
      assetPath: 'assets/hero_jogja.jpeg',
      rating: rating ?? 4.5,
      address: address.isNotEmpty ? address : 'Yogyakarta',
      hours: 'Periksa jam buka di Google Maps.',
      enHours: 'Check opening hours on Google Maps.',
      ticketPrice: 'Periksa biaya di lokasi',
      enTicketPrice: 'Check fees on site',
      facilities: const ['Area parkir', 'Pemandangan'],
      latitude: latitude,
      longitude: longitude,
      isCulinary: category == 'Kuliner',
    );
  }
}

class OnlinePlacesException implements Exception {
  const OnlinePlacesException(this.message);
  final String message;

  @override
  String toString() => message;
}

class HybridPlacesResult {
  const HybridPlacesResult({
    required this.items,
    required this.isOfflineFallback,
    this.errorDetail,
  });

  final List<OnlinePlaceCandidate> items;
  final bool isOfflineFallback;
  final String? errorDetail;
}

class OnlinePlacesService {
  static const Map<String, String> _categoryToOverpassFilter = {
    'Kuliner': '["amenity"~"restaurant|cafe|fast_food|bakery"]',
    'Alam': '["tourism"~"viewpoint|attraction"]',
    'Budaya': '["tourism"~"museum|gallery|artwork"]',
    'Pantai': '["natural"="beach"]',
    'Belanja': '["shop"~"mall|supermarket|gift|department_store"]',
    'Petualangan': '["tourism"~"attraction|theme_park"]',
  };

  static const List<String> _overpassEndpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
    'https://lz4.overpass-api.de/api/interpreter',
  ];

  static final Map<String, List<OnlinePlaceCandidate>> _memoryCache = {};
  static const String _diskCachePrefix = 'jogjis_osm_cache_v2_';

  static const List<OnlinePlaceCandidate> _localCuratedPois = [
    OnlinePlaceCandidate(
      id: 'local_gudeg_pawon',
      name: 'Gudeg Pawon',
      category: 'Kuliner',
      latitude: -7.8087,
      longitude: 110.3881,
      address: 'Jl. Prof. DR. Soepomo, Warungboto',
      rating: 4.7,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_sate_klathak_pong',
      name: 'Sate Klathak Pak Pong',
      category: 'Kuliner',
      latitude: -7.8685,
      longitude: 110.3858,
      address: 'Jl. Sultan Agung No.18, Pleret, Bantul',
      rating: 4.6,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_kopi_klotok',
      name: 'Warung Kopi Klotok',
      category: 'Kuliner',
      latitude: -7.6811,
      longitude: 110.4222,
      address: 'Jl. Kaliurang KM 16, Pakem, Sleman',
      rating: 4.6,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_bakmi_jawa_m',
      name: 'Bakmi Jawa Mbah Mo',
      category: 'Kuliner',
      latitude: -7.8824,
      longitude: 110.3694,
      address: 'Code, Trirenggo, Bantul',
      rating: 4.7,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_angkringan_lik_man',
      name: 'Angkringan Lik Man',
      category: 'Kuliner',
      latitude: -7.7885,
      longitude: 110.3652,
      address: 'Jl. Wongsodirjan, Sosromenduran',
      rating: 4.5,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_kebun_buah_mangunan',
      name: 'Kebun Buah Mangunan',
      category: 'Alam',
      latitude: -7.9413,
      longitude: 110.4247,
      address: 'Mangunan, Dlingo, Bantul',
      rating: 4.6,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_bukit_bintang',
      name: 'Bukit Bintang Jogja',
      category: 'Alam',
      latitude: -7.8453,
      longitude: 110.4789,
      address: 'Patuk, Gunungkidul',
      rating: 4.5,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_vredeburg',
      name: 'Museum Benteng Vredeburg',
      category: 'Budaya',
      latitude: -7.8003,
      longitude: 110.3662,
      address: 'Jl. Margo Mulyo No.6, Yogyakarta',
      rating: 4.7,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_sonobudoyo',
      name: 'Museum Sonobudoyo',
      category: 'Budaya',
      latitude: -7.8022,
      longitude: 110.3638,
      address: 'Jl. Pangurakan No.6, Yogyakarta',
      rating: 4.8,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_ratu_boko',
      name: 'Candi Ratu Boko',
      category: 'Budaya',
      latitude: -7.7705,
      longitude: 110.4894,
      address: 'Bokoharjo, Prambanan, Sleman',
      rating: 4.7,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_beringharjo',
      name: 'Pasar Beringharjo',
      category: 'Belanja',
      latitude: -7.7988,
      longitude: 110.3658,
      address: 'Jl. Margo Mulyo No.16, Yogyakarta',
      rating: 4.6,
      isLocal: true,
    ),
    OnlinePlaceCandidate(
      id: 'local_prawirotaman',
      name: 'Kawasan Prawirotaman',
      category: 'Belanja',
      latitude: -7.8190,
      longitude: 110.3714,
      address: 'Jl. Prawirotaman, Brontokusuman',
      rating: 4.6,
      isLocal: true,
    ),
  ];

  static String _buildCacheKey({
    required double latitude,
    required double longitude,
    required String category,
    required int radius,
    required String languageCode,
  }) {
    return '${latitude.toStringAsFixed(2)},${longitude.toStringAsFixed(2)}|$category|$radius|$languageCode';
  }

  static Future<HybridPlacesResult> searchNearbyHybrid({
    required double latitude,
    required double longitude,
    required String category,
    double radiusMeters = 4500,
    String languageCode = 'id',
    String? excludeId,
    double fallbackRadiusKm = 15.0,
    bool forceRefresh = false,
  }) async {
    final radius = radiusMeters.clamp(500, 6000).round();
    final cacheKey = _buildCacheKey(
      latitude: latitude,
      longitude: longitude,
      category: category,
      radius: radius,
      languageCode: languageCode,
    );

    final prefs = await SharedPreferences.getInstance();

    if (!forceRefresh) {
      final mem = _memoryCache[cacheKey];
      if (mem != null && mem.isNotEmpty) {
        return HybridPlacesResult(items: mem, isOfflineFallback: false);
      }

      final diskRaw = prefs.getString('$_diskCachePrefix$cacheKey');
      if (diskRaw != null) {
        try {
          final parsedDisk = (jsonDecode(diskRaw) as List<dynamic>)
              .map((e) =>
                  OnlinePlaceCandidate.fromJson(e as Map<String, dynamic>))
              .toList();
          if (parsedDisk.isNotEmpty) {
            _memoryCache[cacheKey] = parsedDisk;
            return HybridPlacesResult(
              items: parsedDisk,
              isOfflineFallback: false,
            );
          }
        } catch (_) {}
      }
    }

    final filter = category == 'Semua'
        ? '["tourism"~"attraction|museum|viewpoint"]'
        : (_categoryToOverpassFilter[category] ?? '["tourism"]');

    final ql = '''
[out:json][timeout:6];
node$filter(around:$radius,$latitude,$longitude);
out 12;
''';

    Object? lastError;

    for (final endpoint in _overpassEndpoints) {
      try {
        final uri = Uri.parse(endpoint);
        final resp = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
                'User-Agent': 'JOGJIS-Tourism-Prototype/1.0',
              },
              body: {'data': ql},
            )
            .timeout(const Duration(seconds: 5));

        if (resp.statusCode != 200) {
          lastError = OnlinePlacesException(
            'Overpass HTTP ${resp.statusCode} ($endpoint)',
          );
          continue;
        }

        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final elements = decoded['elements'] as List<dynamic>? ?? const [];

        final parsed = <OnlinePlaceCandidate>[];
        final seenNames = <String>{};

        for (final el in elements) {
          final map = el as Map<String, dynamic>;
          final tags = map['tags'] as Map<String, dynamic>? ?? const {};
          final rawName =
              (tags['name:$languageCode'] ?? tags['name']) as String?;
          if (rawName == null || rawName.trim().isEmpty) continue;
          final name = rawName.trim();
          if (!seenNames.add(name.toLowerCase())) continue;

          final lat = (map['lat'] as num?)?.toDouble();
          final lon = (map['lon'] as num?)?.toDouble();
          if (lat == null || lon == null) continue;

          final street = tags['addr:street'] as String? ?? '';
          final city = tags['addr:city'] as String? ?? 'Yogyakarta';
          final address = [street, city].where((s) => s.isNotEmpty).join(', ');

          parsed.add(
            OnlinePlaceCandidate(
              id: '${map['type']}_${map['id']}',
              name: name,
              category: category == 'Semua' ? 'Destinasi' : category,
              latitude: lat,
              longitude: lon,
              address: address,
              rating: null,
              isLocal: false,
            ),
          );
        }

        if (parsed.isNotEmpty) {
          _memoryCache[cacheKey] = parsed;
          await prefs.setString(
            '$_diskCachePrefix$cacheKey',
            jsonEncode(parsed.map((p) => p.toJson()).toList()),
          );
          return HybridPlacesResult(items: parsed, isOfflineFallback: false);
        }
      } catch (e) {
        lastError = e;
        debugPrint('Overpass gagal ($endpoint): $e');
      }
    }

    final staleDisk = prefs.getString('$_diskCachePrefix$cacheKey');
    if (staleDisk != null) {
      try {
        final staleList = (jsonDecode(staleDisk) as List<dynamic>)
            .map((e) =>
                OnlinePlaceCandidate.fromJson(e as Map<String, dynamic>))
            .toList();
        if (staleList.isNotEmpty) {
          _memoryCache[cacheKey] = staleList;
          return HybridPlacesResult(
            items: staleList,
            isOfflineFallback: true,
            errorDetail: lastError?.toString(),
          );
        }
      } catch (_) {}
    }

    final fallback = localFallback(
      latitude: latitude,
      longitude: longitude,
      category: category,
      radiusKm: fallbackRadiusKm,
      excludeId: excludeId,
    );

    return HybridPlacesResult(
      items: fallback,
      isOfflineFallback: true,
      errorDetail: lastError?.toString() ?? 'Semua mirror Overpass gagal.',
    );
  }

  static List<OnlinePlaceCandidate> localFallback({
    required double latitude,
    required double longitude,
    required String category,
    double radiusKm = 15.0,
    String? excludeId,
  }) {
    final combined = <OnlinePlaceCandidate>[
      ...destinations.map(
        (d) => OnlinePlaceCandidate(
          id: d.id,
          name: d.name,
          category: d.category,
          latitude: d.latitude,
          longitude: d.longitude,
          address: d.address,
          rating: d.rating,
          isLocal: true,
        ),
      ),
      ..._localCuratedPois,
    ];

    final deduped = <String, OnlinePlaceCandidate>{};
    for (final item in combined) {
      if (item.id == excludeId) continue;
      deduped.putIfAbsent(item.name.toLowerCase(), () => item);
    }

    final filtered = deduped.values
        .where((p) => category == 'Semua' || p.category == category)
        .map((p) {
          final dist = RoutePlanner.haversineKm(
            latitude,
            longitude,
            p.latitude,
            p.longitude,
          );
          return MapEntry(p, dist);
        })
        .toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    final withinRadius =
        filtered.where((e) => e.value <= radiusKm).map((e) => e.key).toList();
    if (withinRadius.isNotEmpty) {
      return withinRadius.take(10).toList();
    }
    return filtered.take(6).map((e) => e.key).toList();
  }
}

class RouteCorridorFilter {
  static List<OnlinePlaceCandidate> filterAlongRoute({
    required List<OnlinePlaceCandidate> candidates,
    required List<LatLng> routePoints,
    double corridorKm = 4.5,
  }) {
    if (routePoints.length < 2) return candidates;

    return candidates.where((place) {
      var minDist = double.infinity;
      for (var i = 0; i < routePoints.length - 1; i++) {
        final a = routePoints[i];
        final b = routePoints[i + 1];
        final d = _pointToSegmentKm(
          place.latitude,
          place.longitude,
          a.latitude,
          a.longitude,
          b.latitude,
          b.longitude,
        );
        if (d < minDist) minDist = d;
      }
      return minDist <= corridorKm;
    }).toList();
  }

  static double _pointToSegmentKm(
    double pLat,
    double pLng,
    double aLat,
    double aLng,
    double bLat,
    double bLng,
  ) {
    final abLat = bLat - aLat;
    final abLng = bLng - aLng;
    final abLenSq = abLat * abLat + abLng * abLng;
    if (abLenSq == 0) {
      return RoutePlanner.haversineKm(pLat, pLng, aLat, aLng);
    }
    final t = (((pLat - aLat) * abLat) + ((pLng - aLng) * abLng)) / abLenSq;
    final clamped = t.clamp(0.0, 1.0);
    final projLat = aLat + clamped * abLat;
    final projLng = aLng + clamped * abLng;
    return RoutePlanner.haversineKm(pLat, pLng, projLat, projLng);
  }
}

class TripPlan {
  const TripPlan({
    required this.destinationId,
    required this.visitDate,
    this.customDestination,
  });

  final String destinationId;
  final DateTime visitDate;
  final Destination? customDestination;

  Map<String, dynamic> toJson() => {
        'destinationId': destinationId,
        'visitDate': visitDate.toIso8601String(),
        if (customDestination != null)
          'customDestination': {
            'id': customDestination!.id,
            'name': customDestination!.name,
            'category': customDestination!.category,
            'address': customDestination!.address,
            'rating': customDestination!.rating,
            'latitude': customDestination!.latitude,
            'longitude': customDestination!.longitude,
          },
      };

  factory TripPlan.fromJson(Map<String, dynamic> json) {
    Destination? custom;
    final customMap = json['customDestination'] as Map<String, dynamic>?;
    if (customMap != null) {
      final name = customMap['name'] as String? ?? 'Tempat Online';
      final addr = customMap['address'] as String? ?? 'Yogyakarta';
      custom = Destination(
        id: customMap['id'] as String? ?? json['destinationId'] as String,
        name: name,
        category: customMap['category'] as String? ?? 'Destinasi',
        shortDescription: addr,
        description: '$name - $addr',
        assetPath: 'assets/hero_jogja.jpeg',
        rating: (customMap['rating'] as num?)?.toDouble() ?? 4.5,
        address: addr,
        hours: 'Periksa jam buka di Google Maps.',
        ticketPrice: 'Periksa biaya di lokasi',
        facilities: const ['Area parkir'],
        latitude: (customMap['latitude'] as num?)?.toDouble() ?? -7.7956,
        longitude: (customMap['longitude'] as num?)?.toDouble() ?? 110.3695,
      );
    }
    return TripPlan(
      destinationId: json['destinationId'] as String,
      visitDate: DateTime.tryParse(json['visitDate'] as String? ?? '') ??
          DateTime.now(),
      customDestination: custom,
    );
  }
}

class PlannedStop {
  const PlannedStop({
    required this.plan,
    required this.destination,
    required this.legKmFromPrev,
  });

  final TripPlan plan;
  final Destination destination;
  final double? legKmFromPrev;
}

class RoutePlanner {
  static double haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final rLat1 = _degToRad(lat1);
    final rLat2 = _degToRad(lat2);

    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rLat1) * math.cos(rLat2) * math.pow(math.sin(dLon / 2), 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double bearingDeg(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final rLat1 = _degToRad(lat1);
    final rLat2 = _degToRad(lat2);
    final dLon = _degToRad(lon2 - lon1);
    final y = math.sin(dLon) * math.cos(rLat2);
    final x = math.cos(rLat1) * math.sin(rLat2) -
        math.sin(rLat1) * math.cos(rLat2) * math.cos(dLon);
    final brng = math.atan2(y, x) * (180.0 / math.pi);
    return (brng + 360.0) % 360.0;
  }

  static String compassLabel(double bearing) {
    const dirs = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final idx = ((bearing + 22.5) % 360.0) ~/ 45;
    return dirs[idx];
  }

  static String formatDistance(double km) =>
      km < 1.0 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';

  static double _degToRad(double deg) => deg * (math.pi / 180.0);

  static List<PlannedStop> orderNearestStops(
    List<TripPlan> dayPlans,
    List<Destination> allDestinations, {
    bool nearestOrder = true,
    double? userLat,
    double? userLng,
  }) {
    if (dayPlans.isEmpty) return [];

    final byId = {for (final d in allDestinations) d.id: d};
    Destination resolve(TripPlan p) =>
        p.customDestination ?? byId[p.destinationId] ?? allDestinations.first;

    final remaining = List<TripPlan>.from(dayPlans);
    final orderedPlans = <TripPlan>[];

    if (!nearestOrder) {
      orderedPlans.addAll(remaining);
    } else {
      if (userLat != null && userLng != null) {
        var startIdx = 0;
        var bestStartDist = double.infinity;
        for (var i = 0; i < remaining.length; i++) {
          final cand = resolve(remaining[i]);
          final d = haversineKm(userLat, userLng, cand.latitude, cand.longitude);
          if (d < bestStartDist) {
            bestStartDist = d;
            startIdx = i;
          }
        }
        orderedPlans.add(remaining.removeAt(startIdx));
      } else {
        orderedPlans.add(remaining.removeAt(0));
      }

      while (remaining.isNotEmpty) {
        final currentDest = resolve(orderedPlans.last);
        var bestIndex = 0;
        var bestDist = double.infinity;

        for (var i = 0; i < remaining.length; i++) {
          final candDest = resolve(remaining[i]);
          final d = haversineKm(
            currentDest.latitude,
            currentDest.longitude,
            candDest.latitude,
            candDest.longitude,
          );
          if (d < bestDist) {
            bestDist = d;
            bestIndex = i;
          }
        }
        orderedPlans.add(remaining.removeAt(bestIndex));
      }
    }

    final result = <PlannedStop>[];
    for (var i = 0; i < orderedPlans.length; i++) {
      final dest = resolve(orderedPlans[i]);
      double? legKm;
      if (i == 0 && userLat != null && userLng != null) {
        legKm = haversineKm(userLat, userLng, dest.latitude, dest.longitude);
      } else if (i > 0) {
        final prevDest = resolve(orderedPlans[i - 1]);
        legKm = haversineKm(
          prevDest.latitude,
          prevDest.longitude,
          dest.latitude,
          dest.longitude,
        );
      }
      result.add(
        PlannedStop(
          plan: orderedPlans[i],
          destination: dest,
          legKmFromPrev: legKm,
        ),
      );
    }
    return result;
  }

  static double totalDistanceKm(List<PlannedStop> stops) {
    var sum = 0.0;
    for (final s in stops) {
      if (s.legKmFromPrev != null) sum += s.legKmFromPrev!;
    }
    return sum;
  }

  static int estimatedMinutes(double totalKm) =>
      totalKm <= 0 ? 0 : ((totalKm / 32.0) * 60).round();

  static Uri buildRouteUri(
    List<Destination> orderedStops, {
    double? userLat,
    double? userLng,
  }) {
    final hasUserLoc = userLat != null && userLng != null;

    if (orderedStops.length == 1) {
      final d = orderedStops.first;
      return Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': '${d.latitude},${d.longitude}',
        'travelmode': 'driving',
        if (hasUserLoc) 'origin': '$userLat,$userLng',
      });
    }

    final origin = hasUserLoc
        ? '$userLat,$userLng'
        : '${orderedStops.first.latitude},${orderedStops.first.longitude}';
    final destination = orderedStops.last;
    final middle = hasUserLoc
        ? orderedStops.sublist(0, orderedStops.length - 1)
        : orderedStops.sublist(1, orderedStops.length - 1);

    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'origin': origin,
      'destination': '${destination.latitude},${destination.longitude}',
      'travelmode': 'driving',
      if (middle.isNotEmpty)
        'waypoints': middle.map((d) => '${d.latitude},${d.longitude}').join('|'),
    });
  }
}

// ============================================================================
// DATA CONTOH DESTINASI (MEMAKAI ASET LOKAL)
// ============================================================================

const List<Destination> destinations = [
  Destination(
    id: 'taman-sari',
    name: 'Taman Sari',
    category: 'Budaya',
    shortDescription: 'Kompleks taman dan pemandian bersejarah Keraton.',
    enShortDescription:
        'Historic royal garden and bathing complex of the Sultanate.',
    description:
        'Taman Sari merupakan kompleks bekas taman kerajaan Kesultanan Yogyakarta.',
    enDescription:
        'Taman Sari is a former royal garden complex of the Yogyakarta Sultanate.',
    assetPath: 'assets/taman_sari.jpg',
    rating: 4.8,
    address: 'Patehan, Kecamatan Kraton, Kota Yogyakarta',
    hours: 'Umumnya pagi hingga sore; periksa jadwal sebelum berkunjung.',
    enHours: 'Generally morning to afternoon; check schedule before visiting.',
    ticketPrice: 'Periksa harga tiket di lokasi',
    enTicketPrice: 'Check ticket prices on site',
    facilities: ['Area foto', 'Pemandu lokal', 'Area pejalan kaki'],
    latitude: -7.8101,
    longitude: 110.3593,
    tags: ['sejarah', 'keraton', 'arsitektur', 'history', 'culture'],
  ),
  Destination(
    id: 'tebing-breksi',
    name: 'Tebing Breksi',
    category: 'Alam',
    shortDescription: 'Tebing batu kapur dengan ukiran dan panorama.',
    enShortDescription: 'Carved limestone cliffs with wide scenic views.',
    description:
        'Tebing Breksi adalah kawasan bekas tambang batu yang dikembangkan menjadi tujuan wisata.',
    enDescription:
        'Tebing Breksi is a former stone quarry transformed into a scenic destination.',
    assetPath: 'assets/tebing_breksi.jpg',
    rating: 4.6,
    address: 'Sambirejo, Prambanan, Kabupaten Sleman',
    hours: 'Pagi hingga sore, dapat berubah sesuai kebijakan pengelola.',
    enHours: 'Morning to afternoon; subject to management updates.',
    ticketPrice: 'Periksa harga tiket di lokasi',
    enTicketPrice: 'Check ticket prices on site',
    facilities: ['Area parkir', 'Area foto', 'Warung', 'Area pertunjukan'],
    latitude: -7.7817,
    longitude: 110.5047,
    tags: ['panorama', 'foto', 'tebing', 'cliff', 'nature'],
  ),
  Destination(
    id: 'malioboro',
    name: 'Jalan Malioboro',
    category: 'Belanja',
    shortDescription: 'Kawasan ikonik untuk berjalan, belanja, dan kuliner.',
    enShortDescription: 'Iconic street for strolling, shopping, and local food.',
    description:
        'Malioboro merupakan kawasan jalan dan perdagangan yang populer di pusat Kota Yogyakarta.',
    enDescription:
        'Malioboro is a lively street and shopping district in central Yogyakarta.',
    assetPath: 'assets/malioboro.jpg',
    rating: 4.9,
    address: 'Jl. Malioboro, Kota Yogyakarta',
    hours: 'Kawasan publik; jam operasional toko berbeda-beda.',
    enHours: 'Public area; individual shop hours vary.',
    ticketPrice: 'Gratis untuk berjalan di kawasan publik',
    enTicketPrice: 'Free to walk along the public street',
    facilities: ['Pedestrian', 'Area belanja', 'Kuliner', 'Transportasi umum'],
    latitude: -7.7926,
    longitude: 110.3657,
    tags: ['belanja', 'pusat kota', 'suvenir', 'shopping', 'street'],
  ),
  Destination(
    id: 'prambanan',
    name: 'Candi Prambanan',
    category: 'Budaya',
    shortDescription: 'Kompleks candi Hindu yang megah dan bersejarah.',
    enShortDescription: 'Grand and historic Hindu temple compound.',
    description:
        'Candi Prambanan merupakan kompleks percandian Hindu yang dikenal dengan arsitektur menjulang.',
    enDescription:
        'Prambanan Temple is a grand Hindu temple compound known for towering architecture.',
    assetPath: 'assets/candi_prambanan.jpg',
    rating: 4.9,
    address: 'Jl. Raya Solo - Yogyakarta, Bokoharjo, Sleman',
    hours: 'Ikuti jam kunjungan resmi pengelola.',
    enHours: 'Follow official operator visiting hours.',
    ticketPrice: 'Periksa tiket dan paket kunjungan resmi',
    enTicketPrice: 'Check official tickets and passes',
    facilities: ['Museum', 'Area parkir', 'Pemandu', 'Toilet', 'Area makan'],
    latitude: -7.7520,
    longitude: 110.4915,
    tags: ['candi', 'sejarah', 'unesco', 'temple', 'heritage'],
  ),
  Destination(
    id: 'parangtritis',
    name: 'Pantai Parangtritis',
    category: 'Pantai',
    shortDescription: 'Pantai selatan dengan hamparan pasir luas.',
    enShortDescription: 'Southern coast beach with wide sandy stretches.',
    description:
        'Pantai Parangtritis dikenal dengan garis pantai yang panjang dan pemandangan matahari terbenam.',
    enDescription:
        'Parangtritis Beach is known for its long shoreline and sunset views.',
    assetPath: 'assets/pantai_parangtritis.jpg',
    rating: 4.5,
    address: 'Parangtritis, Kretek, Kabupaten Bantul',
    hours: 'Kawasan pantai; perhatikan arahan petugas setempat.',
    enHours: 'Coastal area; follow local officer guidance.',
    ticketPrice: 'Periksa retribusi resmi di pintu masuk',
    enTicketPrice: 'Check official entrance fees at the gate',
    facilities: ['Area parkir', 'Warung', 'Toilet', 'Penyewaan ATV'],
    latitude: -8.0256,
    longitude: 110.3292,
    tags: ['pantai', 'senja', 'pasir', 'beach', 'sunset'],
  ),
  Destination(
    id: 'heha-sky-view',
    name: 'HeHa Sky View',
    category: 'Alam',
    shortDescription: 'Tempat menikmati panorama perbukitan dan kota.',
    enShortDescription: 'Hilltop spot for hill and city views.',
    description:
        'HeHa Sky View menawarkan area rekreasi dengan pemandangan dari ketinggian.',
    enDescription:
        'HeHa Sky View offers recreation areas with elevated views.',
    assetPath: 'assets/heha_sky_view.jpg',
    rating: 4.4,
    address: 'Patuk, Kabupaten Gunungkidul',
    hours: 'Periksa jadwal operasional pengelola.',
    enHours: 'Check operator schedule.',
    ticketPrice: 'Periksa tiket dan paket di kanal resmi',
    enTicketPrice: 'Check tickets and packages on official channels',
    facilities: ['Restoran', 'Area foto', 'Area parkir', 'Toilet'],
    latitude: -7.8496,
    longitude: 110.4787,
    tags: ['pemandangan', 'foto', 'senja', 'view', 'sunset'],
  ),
  Destination(
    id: 'keraton',
    name: 'Keraton Yogyakarta',
    category: 'Budaya',
    shortDescription: 'Pusat kebudayaan dan sejarah Kesultanan Yogyakarta.',
    enShortDescription:
        'Cultural and historical center of the Yogyakarta Sultanate.',
    description:
        'Keraton Yogyakarta merupakan istana Kesultanan Yogyakarta yang masih memiliki fungsi budaya.',
    enDescription:
        'Keraton Yogyakarta is the living palace of the Sultanate.',
    assetPath: 'assets/keraton_jogja.jpg',
    rating: 4.8,
    address: 'Jl. Rotowijayan, Panembahan, Kota Yogyakarta',
    hours: 'Periksa jadwal kunjungan dan area yang dibuka.',
    enHours: 'Check visiting hours and open areas.',
    ticketPrice: 'Periksa tiket di loket resmi',
    enTicketPrice: 'Check tickets at the official counter',
    facilities: ['Museum', 'Pemandu'],
    latitude: -7.8053,
    longitude: 110.3642,
    tags: ['keraton', 'budaya', 'sejarah', 'palace', 'culture'],
  ),
  Destination(
    id: 'goa-pindul',
    name: 'Goa Pindul',
    category: 'Petualangan',
    shortDescription: 'Wisata susur gua menggunakan ban pelampung.',
    enShortDescription: 'Cave tubing experience along an underground river.',
    description:
        'Goa Pindul dikenal dengan aktivitas cave tubing menyusuri aliran air di dalam gua.',
    enDescription:
        'Goa Pindul is known for cave tubing along an underground stream.',
    assetPath: 'assets/goa_pindul.jpg',
    rating: 4.5,
    address: 'Bejiharjo, Karangmojo, Kabupaten Gunungkidul',
    hours: 'Sesuai jadwal operator wisata.',
    enHours: 'According to tour operator schedule.',
    ticketPrice: 'Tergantung paket operator',
    enTicketPrice: 'Depends on operator package',
    facilities: ['Pemandu', 'Perlengkapan keselamatan', 'Kamar bilas'],
    latitude: -7.9297,
    longitude: 110.6512,
    tags: ['gua', 'petualangan', 'air', 'cave', 'adventure'],
  ),
  Destination(
    id: 'pinus-pengger',
    name: 'Hutan Pinus Pengger',
    category: 'Alam',
    shortDescription: 'Hutan pinus dan spot foto di kawasan perbukitan.',
    enShortDescription: 'Pine forest and hill viewpoints with photo installations.',
    description:
        'Hutan Pinus Pengger menawarkan suasana hutan pinus dan sejumlah instalasi foto.',
    enDescription:
        'Hutan Pinus Pengger offers cool pine forest air and photo installations.',
    assetPath: 'assets/pinus_pengger.jpg',
    rating: 4.6,
    address: 'Terong, Dlingo, Kabupaten Bantul',
    hours: 'Periksa jam operasional pengelola.',
    enHours: 'Check management operating hours.',
    ticketPrice: 'Periksa tiket di lokasi',
    enTicketPrice: 'Check ticket prices on site',
    facilities: ['Area parkir', 'Area foto', 'Warung'],
    latitude: -7.8835,
    longitude: 110.4534,
    tags: ['hutan', 'foto', 'alam', 'pine', 'forest'],
  ),
  Destination(
    id: 'museum-ulla',
    name: 'Museum Ullen Sentalu',
    category: 'Budaya',
    shortDescription: 'Museum seni dan budaya Jawa di kawasan Kaliurang.',
    enShortDescription: 'Javanese art and culture museum in Kaliurang.',
    description:
        'Museum Ullen Sentalu menyajikan koleksi dan narasi mengenai budaya Jawa.',
    enDescription:
        'Museum Ullen Sentalu presents collections of Javanese heritage.',
    assetPath: 'assets/ullen_sentalu.jpg',
    rating: 4.8,
    address: 'Jl. Boyong, Kaliurang, Kabupaten Sleman',
    hours: 'Periksa jadwal tur resmi museum.',
    enHours: 'Check official museum tour schedule.',
    ticketPrice: 'Periksa kategori tiket resmi',
    enTicketPrice: 'Check official ticket categories',
    facilities: ['Tur museum', 'Area parkir', 'Toko suvenir'],
    latitude: -7.5966,
    longitude: 110.4235,
    tags: ['museum', 'seni', 'budaya', 'art', 'culture'],
  ),
  Destination(
    id: 'gudeg-yu-djum',
    name: 'Gudeg Yu Djum',
    category: 'Kuliner',
    shortDescription: 'Salah satu tempat populer untuk mencicipi gudeg.',
    enShortDescription: 'Well-known spot to try Yogyakarta gudeg.',
    description:
        'Gudeg adalah kuliner khas Yogyakarta berbahan nangka muda.',
    enDescription:
        'Gudeg is a Yogyakarta specialty made from young jackfruit.',
    assetPath: 'assets/gudeg_yu_djum.jpg',
    rating: 4.5,
    address: 'Kawasan Wijilan, Kota Yogyakarta',
    hours: 'Jam buka tiap cabang dapat berbeda.',
    enHours: 'Opening hours may vary by branch.',
    ticketPrice: 'Harga menu mengikuti daftar terbaru restoran',
    enTicketPrice: 'Menu prices follow current eatery listing',
    facilities: ['Area makan', 'Layanan bawa pulang'],
    latitude: -7.8050,
    longitude: 110.3670,
    isCulinary: true,
    tags: ['gudeg', 'makanan khas', 'nangka', 'food', 'culinary'],
  ),
];

// ============================================================================
// STATE, LOKASI GPS, NAVIGASI & PENYIMPANAN LOKAL
// ============================================================================

class JogjisState extends ChangeNotifier {
  static const String _favoritesKey = 'jogjis_favorites';
  static const String _plansKey = 'jogjis_plans';
  static const String _darkModeKey = 'jogjis_dark_mode';
  static const String _languageKey = 'jogjis_language';
  static const String _profileNameKey = 'jogjis_profile_name';
  static const String _profilePhotoKey = 'jogjis_profile_photo';

  Set<String> favoriteIds = {};
  List<TripPlan> plans = [];
  bool darkMode = false;
  AppLanguage language = AppLanguage.id;
  String profileName = '';
  String? profilePhotoPath;
  Uint8List? profilePhotoBytes;
  bool isLoaded = false;
  String searchQuery = '';
  String selectedCategoryFilter = 'Semua';
  Destination? searchAnchorDestination;

  Position? currentPosition;
  bool isLocating = false;
  String? locationError;
  StreamSubscription<Position>? _positionSubscription;
  String? activeNavigatingDayKey;

  JogjisStrings get strings => JogjisStrings(language);

  void setSearchQuery(String value) {
    if (searchQuery == value) return;
    searchQuery = value;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    if (selectedCategoryFilter == category) return;
    selectedCategoryFilter = category;
    notifyListeners();
  }

  void setSearchAnchor(Destination? anchor) {
    searchAnchorDestination = anchor;
    notifyListeners();
  }

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      locationError = strings.t('my_location_gps_off');
      notifyListeners();
      return false;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      locationError = strings.t('my_location_denied');
      notifyListeners();
      return false;
    }
    return true;
  }

  Future<bool> fetchCurrentLocation() async {
    isLocating = true;
    locationError = null;
    notifyListeners();

    try {
      final ok = await _ensureLocationPermission();
      if (!ok) {
        isLocating = false;
        notifyListeners();
        return false;
      }

      currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      isLocating = false;
      notifyListeners();
      return true;
    } catch (_) {
      locationError = strings.t('my_location_error');
      isLocating = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> startNavigation(String dayKey) async {
    locationError = null;
    final ok = await _ensureLocationPermission();
    if (!ok) return false;

    await _positionSubscription?.cancel();
    activeNavigatingDayKey = dayKey;
    notifyListeners();

    if (currentPosition == null) {
      try {
        currentPosition = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
          ),
        );
        notifyListeners();
      } catch (_) {}
    }

    _positionSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen(
      (pos) {
        currentPosition = pos;
        notifyListeners();
      },
      onError: (_) {
        locationError = strings.t('my_location_error');
        notifyListeners();
      },
    );
    return true;
  }

  Future<void> stopNavigation() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    activeNavigatingDayKey = null;
    notifyListeners();
  }

  void clearCurrentLocation() {
    stopNavigation();
    currentPosition = null;
    locationError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    favoriteIds = (prefs.getStringList(_favoritesKey) ?? []).toSet();
    darkMode = prefs.getBool(_darkModeKey) ?? false;
    language = AppLanguage.fromCode(prefs.getString(_languageKey));
    profileName = prefs.getString(_profileNameKey) ?? '';

    final savedPhoto = prefs.getString(_profilePhotoKey);
    if (savedPhoto != null &&
        savedPhoto.isNotEmpty &&
        File(savedPhoto).existsSync()) {
      try {
        profilePhotoPath = savedPhoto;
        profilePhotoBytes = File(savedPhoto).readAsBytesSync();
      } catch (_) {
        profilePhotoPath = null;
        profilePhotoBytes = null;
      }
    } else {
      profilePhotoPath = null;
      profilePhotoBytes = null;
    }

    final rawPlans = prefs.getStringList(_plansKey) ?? [];
    plans = rawPlans
        .map((value) {
          try {
            if (value.startsWith('{')) {
              return TripPlan.fromJson(
                jsonDecode(value) as Map<String, dynamic>,
              );
            }
            final decoded = Uri.decodeComponent(value);
            final parts = decoded.split('|');
            if (parts.isEmpty) return null;
            return TripPlan(
              destinationId: parts.first,
              visitDate: DateTime.tryParse(parts.last) ?? DateTime.now(),
            );
          } catch (_) {
            return null;
          }
        })
        .whereType<TripPlan>()
        .toList();

    isLoaded = true;
    notifyListeners();
  }

  Future<void> setProfileName(String value) async {
    final trimmed = value.trim();
    if (profileName == trimmed) return;
    profileName = trimmed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileNameKey, trimmed);
    notifyListeners();
  }

  Future<void> setProfilePhotoPath(String? path, {Uint8List? bytes}) async {
    profilePhotoPath = path;
    profilePhotoBytes = bytes;
    final prefs = await SharedPreferences.getInstance();
    if (path == null || path.isEmpty) {
      await prefs.remove(_profilePhotoKey);
    } else {
      await prefs.setString(_profilePhotoKey, path);
    }
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (language == value) return;
    language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, value.code);
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    if (favoriteIds.contains(id)) {
      favoriteIds.remove(id);
    } else {
      favoriteIds.add(id);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, favoriteIds.toList());
    notifyListeners();
  }

  bool isFavorite(String id) => favoriteIds.contains(id);

  Future<void> addPlan(
    String id,
    DateTime date, {
    Destination? customDestination,
  }) async {
    plans.removeWhere((plan) =>
        plan.destinationId == id &&
        plan.visitDate.year == date.year &&
        plan.visitDate.month == date.month &&
        plan.visitDate.day == date.day);
    plans.add(
      TripPlan(
        destinationId: id,
        visitDate: date,
        customDestination: customDestination,
      ),
    );
    await _savePlans();
    notifyListeners();
  }

  Future<void> removePlan(TripPlan plan) async {
    plans.remove(plan);
    await _savePlans();
    notifyListeners();
  }

  Future<void> _savePlans() async {
    final prefs = await SharedPreferences.getInstance();
    final values = plans.map((plan) => jsonEncode(plan.toJson())).toList();
    await prefs.setStringList(_plansKey, values);
  }

  Future<void> setDarkMode(bool value) async {
    if (darkMode == value) return;
    darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
    notifyListeners();
  }
}

Widget _buildProfileAvatar(JogjisState state, {required double radius}) {
  final bytes = state.profilePhotoBytes;
  final hasBytes = bytes != null && bytes.isNotEmpty;
  return CircleAvatar(
    key: ValueKey(state.profilePhotoPath ?? 'no_avatar'),
    radius: radius,
    backgroundColor: AppTheme.softMint,
    backgroundImage: hasBytes ? MemoryImage(bytes) : null,
    child: hasBytes
        ? null
        : Icon(
            Icons.person,
            color: AppTheme.primaryGreen,
            size: radius * 1.12,
          ),
  );
}

// ============================================================================
// APLIKASI DAN TEMA
// ============================================================================

class JogjisApp extends StatelessWidget {
  const JogjisApp({super.key, required this.state});

  final JogjisState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return MaterialApp(
          title: state.strings.t('app_title'),
          debugShowCheckedModeBanner: false,
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: SplashScreen(state: state),
        );
      },
    );
  }
}

class AppTheme {
  static const Color primaryGreen = Color(0xFF284843);
  static const Color navy = Color(0xFF123B52);
  static const Color blue = Color(0xFF087E9B);
  static const Color orange = Color(0xFFF4A340);
  static const Color creamBg = Color(0xFFF9F7F2);
  static const Color softMint = Color(0xFFE5ECE9);
  static const Color softPeach = Color(0xFFFCE8D5);
  static const Color softYellow = Color(0xFFFCF3D5);
  static const Color textDark = Color(0xFF1E2826);
  static const Color textGrey = Color(0xFF707A78);

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        brightness: Brightness.light,
        primary: primaryGreen,
        secondary: orange,
        surface: Colors.white,
      ),
      scaffoldBackgroundColor: creamBg,
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBg,
        foregroundColor: textDark,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: textGrey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: blue,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF101B22),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF101B22),
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}

// ============================================================================
// SPLASH / LOADING AWAL
// ============================================================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.state});

  final JogjisState state;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _progressController;
  String _statusKey = 'loading_prepare';
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final crawlFuture = _progressController.animateTo(
      0.85,
      duration: const Duration(milliseconds: 2550),
      curve: Curves.easeInOut,
    );

    if (!widget.state.isLoaded) {
      await widget.state.load();
    }

    if (mounted) {
      setState(() => _statusKey = 'loading_assets');
    }

    const assetsToWarm = <String>[
      kWelcome1Asset,
      kHeroBannerAsset,
    ];

    for (final asset in assetsToWarm) {
      if (!mounted) return;
      try {
        await precacheImage(AssetImage(asset), context);
      } catch (_) {}
    }

    await crawlFuture;
    if (!mounted || _navigated) return;

    await _progressController.animateTo(
      1.0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
    );

    if (!mounted || _navigated) return;
    _navigated = true;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => WelcomeScreen(state: widget.state),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [Color(0xFF101B22), Color(0xFF18303A)]
                : const [AppTheme.primaryGreen, AppTheme.navy],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              children: [
                const Spacer(),
                FadeTransition(
                  opacity: Tween<double>(begin: 0.82, end: 1.0)
                      .animate(_pulseController),
                  child: const _JogjisWordmark(fontSize: 44),
                ),
                const SizedBox(height: 10),
                Text(
                  s.t('tagline'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 220,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, _) {
                        return LinearProgressIndicator(
                          value: _progressController.value,
                          minHeight: 6,
                          color: AppTheme.orange,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.22),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  s.t(_statusKey),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ONBOARDING 5 SLIDE
// ============================================================================

class _WelcomeSlide {
  const _WelcomeSlide({
    required this.assetPath,
    required this.fallbackLabel,
    required this.descKey,
  });

  final String assetPath;
  final String fallbackLabel;
  final String descKey;
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.state});

  final JogjisState state;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const List<_WelcomeSlide> _slides = [
    _WelcomeSlide(
      assetPath: kWelcome1Asset,
      fallbackLabel: 'Tugu Yogyakarta',
      descKey: 'welcome_desc',
    ),
    _WelcomeSlide(
      assetPath: kWelcome2Asset,
      fallbackLabel: 'Tebing Breksi',
      descKey: 'welcome_slide_2',
    ),
    _WelcomeSlide(
      assetPath: kWelcome3Asset,
      fallbackLabel: 'Candi Prambanan',
      descKey: 'welcome_slide_3',
    ),
    _WelcomeSlide(
      assetPath: kWelcome4Asset,
      fallbackLabel: 'Pantai Parangtritis',
      descKey: 'welcome_slide_4',
    ),
    _WelcomeSlide(
      assetPath: kWelcome5Asset,
      fallbackLabel: 'Kuliner Khas Yogyakarta',
      descKey: 'welcome_slide_5',
    ),
  ];

  int _slideIndex = 0;

  void _navigateToMain({int initialTab = 0}) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            MainNavigation(state: widget.state, initialIndex: initialTab),
      ),
    );
  }

  void _onStartPressed() {
    if (_slideIndex < _slides.length - 1) {
      setState(() => _slideIndex += 1);
    } else {
      _navigateToMain();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final slide = _slides[_slideIndex];
    final isLastSlide = _slideIndex == _slides.length - 1;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: _JogjaAssetImage(
              key: ValueKey(slide.assetPath),
              assetPath: slide.assetPath,
              fallbackLabel: slide.fallbackLabel,
              cacheWidth: 1080,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.42),
                  Colors.black.withValues(alpha: 0.25),
                  const Color(0xFF13221F).withValues(alpha: 0.92),
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: AppLanguage.values.map((lang) {
                      final active = widget.state.language == lang;
                      return Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: Text(
                            lang.shortTag,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color:
                                  active ? AppTheme.primaryGreen : Colors.white,
                            ),
                          ),
                          selected: active,
                          selectedColor: Colors.white,
                          backgroundColor: Colors.black38,
                          side: const BorderSide(color: Colors.white54),
                          onSelected: (_) => widget.state.setLanguage(lang),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  const _JogjisWordmark(),
                  const SizedBox(height: 6),
                  Text(
                    s.t('tagline'),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.92),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      s.t(slide.descKey),
                      key: ValueKey(slide.descKey),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15.5,
                        color: Colors.white.withValues(alpha: 0.95),
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _slideIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _onStartPressed,
                      child: Text(
                        isLastSlide ? s.t('start') : s.t('next'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _navigateToMain(),
                      child: Text(
                        s.t('skip'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// NAVIGASI UTAMA
// ============================================================================

class MainNavigation extends StatefulWidget {
  const MainNavigation({
    super.key,
    required this.state,
    this.initialIndex = 0,
  });

  final JogjisState state;
  final int initialIndex;

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  void _select(int index) {
    if (selectedIndex == index) return;
    setState(() => selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final pages = [
      HomeScreen(
        state: widget.state,
        onExplore: () => _select(1),
        onOpenItinerary: () => _select(3),
        onOpenProfile: () => _select(4),
      ),
      ExploreScreen(state: widget.state),
      FavoriteScreen(state: widget.state),
      ItineraryScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];

    return Scaffold(
      body: BatikBackground(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: s.t('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.explore_outlined),
            selectedIcon: const Icon(Icons.explore),
            label: s.t('nav_explore'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_border),
            selectedIcon: const Icon(Icons.favorite),
            label: s.t('nav_favorite'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.route_outlined),
            selectedIcon: const Icon(Icons.route),
            label: s.t('nav_plan'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: s.t('nav_profile'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// BERANDA + STORIES + DROPDOWN REKOMENDASI AUTOCOMPLETE MENGAMBANG (OVERLAY)
// ============================================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onExplore,
    required this.onOpenItinerary,
    required this.onOpenProfile,
  });

  final JogjisState state;
  final VoidCallback onExplore;
  final VoidCallback onOpenItinerary;
  final VoidCallback onOpenProfile;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final LayerLink _searchLink = LayerLink();

  Timer? _suggestDebounce;
  List<Destination> _suggestions = [];
  bool _loadingSuggestions = false;
  bool _showSuggestions = false;

  @override
  void dispose() {
    _suggestDebounce?.cancel();
    _searchFocus.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _dismissSuggestions() {
    if (!_showSuggestions) return;
    setState(() => _showSuggestions = false);
    _searchFocus.unfocus();
  }

  void _onSearchChanged(String raw) {
    _suggestDebounce?.cancel();
    final q = raw.trim();
    if (q.isEmpty) {
      setState(() {
        _suggestions = [];
        _loadingSuggestions = false;
        _showSuggestions = false;
      });
      return;
    }

    final ql = q.toLowerCase();
    final localHits = destinations
        .where((d) =>
            d.name.toLowerCase().contains(ql) ||
            d.address.toLowerCase().contains(ql) ||
            d.tags.any((t) => t.toLowerCase().contains(ql)))
        .take(3)
        .toList();

    setState(() {
      _suggestions = localHits;
      _loadingSuggestions = true;
      _showSuggestions = true;
    });

    _suggestDebounce = Timer(const Duration(milliseconds: 550), () async {
      final onlineHits = await OnlineMapsSearchService.searchOnline(
        q,
        languageCode: widget.state.language.code,
      );
      if (!mounted || searchController.text.trim() != q) return;

      final merged = <Destination>[...localHits];
      for (final item in onlineHits) {
        final exists = merged.any((m) =>
            m.name.toLowerCase() == item.name.toLowerCase() &&
            (m.latitude - item.latitude).abs() < 0.01);
        if (!exists) merged.add(item);
        if (merged.length >= 6) break;
      }

      setState(() {
        _suggestions = merged;
        _loadingSuggestions = false;
        if (searchController.text.trim().isNotEmpty) {
          _showSuggestions = true;
        }
      });
    });
  }

  void _openMultiMapSearch({String? overrideQuery, Destination? focusDest}) {
    final q = (overrideQuery ?? searchController.text).trim();
    _dismissSuggestions();
    widget.state.setSearchQuery(q);
    if (focusDest != null) {
      widget.state.setSearchAnchor(focusDest);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiPlaceMapSheet(
          state: widget.state,
          initialQuery: focusDest?.name ?? q,
        ),
      ),
    );
  }

  void _goCategory(String category) {
    _dismissSuggestions();
    widget.state.setCategoryFilter(category);
    widget.onExplore();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final greetingText = widget.state.profileName.isNotEmpty
        ? 'Halo, ${widget.state.profileName}!'
        : s.t('greeting');
    final recommendations = [destinations[6], destinations[1]];
    final popular =
        destinations.where((item) => item.rating >= 4.6).take(5).toList();
    final dropdownWidth = (MediaQuery.of(context).size.width - 40).clamp(
      240.0,
      600.0,
    );

    return SafeArea(
      child: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 &&
                  notification is UserScrollNotification &&
                  notification.direction != ScrollDirection.idle &&
                  _showSuggestions) {
                _dismissSuggestions();
              }
              return false;
            },
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                greetingText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                s.t('home_subtitle'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Theme.of(context).hintColor,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.t('no_notif')),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          icon: const Icon(Icons.notifications_none_rounded),
                        ),
                        GestureDetector(
                          onTap: widget.onOpenProfile,
                          child: _buildProfileAvatar(widget.state, radius: 20),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: CompositedTransformTarget(
                      link: _searchLink,
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: searchController,
                        builder: (context, value, _) {
                          return TextField(
                            controller: searchController,
                            focusNode: _searchFocus,
                            textInputAction: TextInputAction.search,
                            onChanged: _onSearchChanged,
                            onTap: () {
                              if (searchController.text.trim().isNotEmpty) {
                                setState(() => _showSuggestions = true);
                              }
                            },
                            onSubmitted: (_) => _openMultiMapSearch(),
                            decoration: InputDecoration(
                              hintText: s.t('search_home_hint'),
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (value.text.isNotEmpty)
                                    IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        searchController.clear();
                                        _onSearchChanged('');
                                      },
                                    ),
                                  IconButton(
                                    tooltip: s.t('open_multi_map'),
                                    onPressed: () => _openMultiMapSearch(),
                                    icon: const Icon(
                                      Icons.map_rounded,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: s.t('explore_action'),
                                    onPressed: () => _openMultiMapSearch(),
                                    icon: const Icon(
                                        Icons.arrow_forward_rounded),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: _HeroBannerCarousel(
                      title: s.t('hero_title'),
                      buttonText: s.t('see_destinations'),
                      onTapButton: () => _goCategory('Semua'),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _CategoryShortcut(
                          icon: Icons.location_on,
                          title: s.t('cat_destinasi'),
                          bgColor: AppTheme.softMint,
                          iconColor: AppTheme.primaryGreen,
                          onTap: () => _goCategory('Alam'),
                        ),
                        _CategoryShortcut(
                          icon: Icons.restaurant,
                          title: s.t('cat_kuliner_home'),
                          bgColor: AppTheme.softPeach,
                          iconColor: const Color(0xFFD46A27),
                          onTap: () => _goCategory('Kuliner'),
                        ),
                        _CategoryShortcut(
                          icon: Icons.account_balance,
                          title: s.t('cat_sejarah_home'),
                          bgColor: AppTheme.softYellow,
                          iconColor: const Color(0xFFB5851A),
                          onTap: () => _goCategory('Budaya'),
                        ),
                        _CategoryShortcut(
                          icon: Icons.calendar_month,
                          title: s.t('cat_itinerary_home'),
                          bgColor: AppTheme.softMint,
                          iconColor: AppTheme.primaryGreen,
                          onTap: widget.onOpenItinerary,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: StoriesStrip(state: widget.state),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                  sliver: SliverToBoxAdapter(
                    child: _SectionHeading(
                      title: s.t('rec_for_you'),
                      actionText: s.t('see_all'),
                      onAction: () => _goCategory('Semua'),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: _MiniRecommendationCard(
                            destination: recommendations[0],
                            subtitle: s.t('sub_culture_history'),
                            state: widget.state,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _MiniRecommendationCard(
                            destination: recommendations[1],
                            subtitle: s.t('sub_nature'),
                            state: widget.state,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: _SectionHeading(
                      title: s.t('popular'),
                      actionText: s.t('explore_action'),
                      onAction: () => _goCategory('Semua'),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  sliver: SliverList.builder(
                    itemCount: popular.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DestinationListTile(
                        destination: popular[index],
                        state: widget.state,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showSuggestions)
            CompositedTransformFollower(
              link: _searchLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 6),
              child: SizedBox(
                width: dropdownWidth,
                child: Material(
                  elevation: 10,
                  borderRadius: BorderRadius.circular(16),
                  color: Theme.of(context).cardColor,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 260),
                    child: _loadingSuggestions && _suggestions.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    s.t('searching_places_home'),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : _suggestions.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(14),
                                child: Text(
                                  s.t('no_suggestions_home'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                itemCount: _suggestions.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, i) {
                                  final place = _suggestions[i];
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(
                                      Icons.location_on_outlined,
                                      color: AppTheme.primaryGreen,
                                    ),
                                    title: Text(
                                      place.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      place.address,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: const Icon(
                                      Icons.north_west,
                                      size: 16,
                                    ),
                                    onTap: () {
                                      searchController.text = place.name;
                                      _openMultiMapSearch(
                                        overrideQuery: place.name,
                                        focusDest: place,
                                      );
                                    },
                                  );
                                },
                              ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================================
// STORIES STRIP & STORY READER
// ============================================================================

class StoriesStrip extends StatelessWidget {
  const StoriesStrip({super.key, required this.state});

  final JogjisState state;

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    final lang = state.language;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 4),
          child: Text(
            s.t('stories_title'),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            s.t('stories_subtitle'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
        ),
        SizedBox(
          height: 156,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: jogjaStories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final story = jogjaStories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StoryReaderScreen(
                        initialIndex: index,
                        state: state,
                      ),
                    ),
                  );
                },
                child: SizedBox(
                  width: 124,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        _JogjaAssetImage(
                          assetPath: story.assetPath,
                          fallbackLabel: story.title(lang),
                          cacheWidth: 320,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.15),
                                Colors.black.withValues(alpha: 0.85),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.orange,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              '${story.readMinutes} ${s.t('story_read_time')}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 9,
                          right: 9,
                          bottom: 9,
                          child: Text(
                            story.title(lang),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class StoryReaderScreen extends StatefulWidget {
  const StoryReaderScreen({
    super.key,
    required this.initialIndex,
    required this.state,
  });

  final int initialIndex;
  final JogjisState state;

  @override
  State<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends State<StoryReaderScreen> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, jogjaStories.length - 1);
  }

  void _nextStory() {
    if (_index < jogjaStories.length - 1) {
      setState(() => _index += 1);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final lang = widget.state.language;
    final story = jogjaStories[_index];
    final linkedDest = destinations.firstWhere(
      (d) => d.id == story.destinationId,
      orElse: () => destinations.first,
    );
    final keraton = destinations.firstWhere(
      (d) => d.id == 'keraton',
      orElse: () => destinations.first,
    );
    final distKm = linkedDest.id == keraton.id
        ? null
        : RoutePlanner.haversineKm(
            keraton.latitude,
            keraton.longitude,
            linkedDest.latitude,
            linkedDest.longitude,
          );
    final isFav = widget.state.isFavorite(linkedDest.id);

    return Scaffold(
      backgroundColor: const Color(0xFF0E181D),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _JogjaAssetImage(
            assetPath: story.assetPath,
            fallbackLabel: story.title(lang),
            cacheWidth: 1080,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.65),
                  const Color(0xFF0E181D).withValues(alpha: 0.88),
                  const Color(0xFF0E181D).withValues(alpha: 0.98),
                ],
                stops: const [0.0, 0.35, 0.82],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(jogjaStories.length, (i) {
                      return Expanded(
                        child: Container(
                          height: 3.5,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: i <= _index
                                ? AppTheme.orange
                                : Colors.white.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${s.categoryLabel(story.category)} • ${story.readMinutes} ${s.t('story_read_time')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${s.t('story_counter')} ${_index + 1}/${jogjaStories.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: isFav
                            ? s.t('remove_fav_tooltip')
                            : s.t('add_fav_tooltip'),
                        onPressed: () =>
                            widget.state.toggleFavorite(linkedDest.id),
                        icon: Icon(
                          isFav ? Icons.bookmark : Icons.bookmark_border,
                          color: isFav ? AppTheme.orange : Colors.white,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(
                              text: '${story.title(lang)} — JOGJIS',
                            ),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(s.t('story_copied')),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.share_outlined,
                            color: Colors.white),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.title(lang),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          if (distKm != null) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.place_outlined,
                                    size: 14,
                                    color: AppTheme.orange,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${distKm.toStringAsFixed(1)} km dari Keraton',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF142128)
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: story
                                  .body(lang)
                                  .map(
                                    (paragraph) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 10),
                                      child: Text(
                                        paragraph,
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.94),
                                          fontSize: 14.5,
                                          height: 1.52,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.orange.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppTheme.orange.withValues(alpha: 0.55),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  color: AppTheme.orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${s.t('story_fun_fact')}: ${story.funFact(lang)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                          ),
                          onPressed: () {
                            _openDetail(context, linkedDest, widget.state);
                          },
                          icon: const Icon(Icons.place_outlined, size: 18),
                          label: Text(
                            s.t('story_view_dest'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.orange,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _nextStory,
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: Text(
                            s.t('story_next'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBannerCarousel extends StatefulWidget {
  const _HeroBannerCarousel({
    required this.title,
    required this.buttonText,
    required this.onTapButton,
  });

  final String title;
  final String buttonText;
  final VoidCallback onTapButton;

  @override
  State<_HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<_HeroBannerCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;

  static const _banners = [
    {'asset': kHeroBannerAsset, 'label': 'Kota Yogyakarta'},
    {'asset': 'assets/candi_prambanan.jpg', 'label': 'Candi Prambanan'},
    {'asset': 'assets/taman_sari.jpg', 'label': 'Taman Sari'},
    {'asset': 'assets/tebing_breksi.jpg', 'label': 'Tebing Breksi'},
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextPage = (_currentPage + 1) % _banners.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 165,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (_) => true,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _banners.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final item = _banners[index];
                  return _JogjaAssetImage(
                    assetPath: item['asset']!,
                    fallbackLabel: item['label']!,
                    cacheWidth: 960,
                  );
                },
              ),
            ),
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withValues(alpha: 0.72),
                      Colors.black.withValues(alpha: 0.15),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: widget.onTapButton,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryGreen,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.buttonText,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward, size: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 14,
              bottom: 12,
              child: Row(
                children: List.generate(_banners.length, (i) {
                  final active = i == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(left: 5),
                    width: active ? 16 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: active
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniRecommendationCard extends StatelessWidget {
  const _MiniRecommendationCard({
    required this.destination,
    required this.subtitle,
    required this.state,
  });

  final Destination destination;
  final String subtitle;
  final JogjisState state;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openDetail(context, destination, state),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 112,
              width: double.infinity,
              child: _JogjaAssetImage(
                assetPath: destination.assetPath,
                fallbackLabel: destination.name,
                cacheWidth: 360,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            destination.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11.5, color: Theme.of(context).hintColor),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PETA PENCARIAN ONLINE MULTI-DESTINASI (ALA GOOGLE MAPS)
// ============================================================================

class MultiPlaceMapSheet extends StatefulWidget {
  const MultiPlaceMapSheet({
    super.key,
    required this.state,
    this.initialQuery = '',
  });

  final JogjisState state;
  final String initialQuery;

  @override
  State<MultiPlaceMapSheet> createState() => _MultiPlaceMapSheetState();
}

class _MultiPlaceMapSheetState extends State<MultiPlaceMapSheet> {
  final TextEditingController _queryCtrl = TextEditingController();
  GoogleMapController? _mapCtrl;
  String _selectedCategory = 'Semua';
  List<Destination> _searchResults = [];
  final Map<String, Destination> _selectedPins = {};
  Destination? _focusedPlace;
  List<LatLng> _routePolyline = [];
  bool _loadingSearch = false;
  bool _loadingRoute = false;

  @override
  void initState() {
    super.initState();
    _queryCtrl.text = widget.initialQuery;
    for (final d in destinations.take(2)) {
      _selectedPins[d.id] = d;
    }
    _searchResults = List<Destination>.from(destinations);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialQuery.trim().isNotEmpty) {
        _runMultiSearch();
      }
    });
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    _mapCtrl?.dispose();
    super.dispose();
  }

  Future<void> _runMultiSearch() async {
    final raw = _queryCtrl.text.trim();
    setState(() {
      _loadingSearch = true;
      _routePolyline = [];
    });

    final terms = raw
        .toLowerCase()
        .split(RegExp(r'[,;\n]+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final localMatches = destinations.where((d) {
      final catOk =
          _selectedCategory == 'Semua' || d.category == _selectedCategory;
      if (!catOk) return false;
      if (terms.isEmpty) return true;
      return terms.any((t) =>
          d.name.toLowerCase().contains(t) ||
          d.address.toLowerCase().contains(t) ||
          d.tags.any((tag) => tag.toLowerCase().contains(t)));
    }).toList();

    List<Destination> onlineMatches = const [];
    if (terms.isNotEmpty) {
      onlineMatches = await OnlineMapsSearchService.searchOnline(
        raw,
        languageCode: widget.state.language.code,
      );
      if (_selectedCategory != 'Semua') {
        onlineMatches = onlineMatches
            .where((d) => d.category == _selectedCategory)
            .toList();
      }
    }

    final merged = <String, Destination>{};
    for (final d in localMatches) {
      merged[d.id] = d;
    }
    for (final d in onlineMatches) {
      final key =
          '${d.name.toLowerCase()}_${d.latitude.toStringAsFixed(3)}_${d.longitude.toStringAsFixed(3)}';
      final alreadyExists = merged.values.any((existing) =>
          existing.name.toLowerCase() == d.name.toLowerCase() &&
          (existing.latitude - d.latitude).abs() < 0.01 &&
          (existing.longitude - d.longitude).abs() < 0.01);
      if (!alreadyExists) {
        merged[key] = d;
      }
    }

    if (!mounted) return;
    setState(() {
      _searchResults = merged.values.toList();
      _loadingSearch = false;
      if (terms.isNotEmpty && _searchResults.isNotEmpty) {
        _selectedPins
          ..clear()
          ..addEntries(
            _searchResults.take(6).map((d) => MapEntry(d.id, d)),
          );
        _focusedPlace = _searchResults.first;
      }
    });

    _fitPins();
  }

  void _togglePin(Destination dest) {
    setState(() {
      if (_selectedPins.containsKey(dest.id)) {
        _selectedPins.remove(dest.id);
        if (_focusedPlace?.id == dest.id) _focusedPlace = null;
      } else {
        _selectedPins[dest.id] = dest;
        _focusedPlace = dest;
      }
      _routePolyline = [];
    });
    _fitPins();
  }

  void _fitPins() {
    final pts = _selectedPins.values
        .map((d) => LatLng(d.latitude, d.longitude))
        .toList();
    if (pts.isEmpty || _mapCtrl == null) return;
    if (pts.length == 1) {
      _mapCtrl!.animateCamera(CameraUpdate.newLatLngZoom(pts.first, 14.5));
      return;
    }
    var minLat = pts.first.latitude, maxLat = pts.first.latitude;
    var minLng = pts.first.longitude, maxLng = pts.first.longitude;
    for (final p in pts) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    _mapCtrl!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        72,
      ),
    );
  }

  Future<void> _buildRouteForSelected() async {
    if (_selectedPins.length < 2) return;
    setState(() => _loadingRoute = true);

    final pos = widget.state.currentPosition;
    final pinList = _selectedPins.values.toList();
    final ordered = RoutePlanner.orderNearestStops(
      pinList
          .map(
            (d) => TripPlan(
              destinationId: d.id,
              visitDate: DateTime.now(),
              customDestination: d,
            ),
          )
          .toList(),
      destinations,
      nearestOrder: true,
      userLat: pos?.latitude,
      userLng: pos?.longitude,
    );

    final coords = [
      if (pos != null) '${pos.longitude},${pos.latitude}',
      ...ordered
          .map((s) => '${s.destination.longitude},${s.destination.latitude}'),
    ].join(';');

    try {
      final resp = await http
          .get(
            Uri.parse(
              'https://router.project-osrm.org/route/v1/driving/$coords'
              '?overview=full&geometries=geojson',
            ),
          )
          .timeout(const Duration(seconds: 9));
      if (resp.statusCode == 200 && mounted) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final rawCoords = (((data['routes'] as List).first
                as Map<String, dynamic>)['geometry']
            as Map<String, dynamic>)['coordinates'] as List;
        setState(() {
          _routePolyline = rawCoords
              .map((c) => LatLng(
                    ((c as List)[1] as num).toDouble(),
                    (c[0] as num).toDouble(),
                  ))
              .toList();
        });
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _loadingRoute = false);
    }
  }

  Future<void> _saveSelectedToPlan() async {
    if (_selectedPins.isEmpty) return;
    final s = widget.state.strings;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selectedDate == null || !mounted) return;

    for (final dest in _selectedPins.values) {
      await widget.state.addPlan(
        dest.id,
        selectedDate,
        customDestination: dest,
      );
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('plan_added_snack'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final pos = widget.state.currentPosition;
    final markers = _selectedPins.values.map((d) {
      final active = _focusedPlace?.id == d.id;
      return Marker(
        markerId: MarkerId('pin_${d.id}'),
        position: LatLng(d.latitude, d.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          active ? BitmapDescriptor.hueOrange : BitmapDescriptor.hueGreen,
        ),
        infoWindow: InfoWindow(title: d.name, snippet: d.address),
        onTap: () => setState(() => _focusedPlace = d),
      );
    }).toSet();

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition:
                const CameraPosition(target: LatLng(-7.7956, 110.3695), zoom: 12),
            onMapCreated: (c) {
              _mapCtrl = c;
              _fitPins();
            },
            myLocationEnabled: pos != null,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            markers: markers,
            polylines: {
              if (_routePolyline.length >= 2)
                Polyline(
                  polylineId: const PolylineId('multi_route'),
                  points: _routePolyline,
                  width: 5,
                  color: AppTheme.blue,
                ),
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    elevation: 4,
                    borderRadius: BorderRadius.circular(16),
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _queryCtrl,
                      builder: (context, value, _) {
                        return TextField(
                          controller: _queryCtrl,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _runMultiSearch(),
                          decoration: InputDecoration(
                            prefixIcon: IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => Navigator.pop(context),
                            ),
                            hintText: s.t('multi_map_hint'),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (value.text.isNotEmpty)
                                  IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _queryCtrl.clear();
                                      _runMultiSearch();
                                    },
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.search),
                                  onPressed: _runMultiSearch,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        'Semua',
                        'Kuliner',
                        'Alam',
                        'Budaya',
                        'Pantai',
                        'Belanja',
                      ]
                          .map((cat) => Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: ChoiceChip(
                                  label: Text(s.categoryLabel(cat)),
                                  selected: _selectedCategory == cat,
                                  onSelected: (_) {
                                    setState(() => _selectedCategory = cat);
                                    _runMultiSearch();
                                  },
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.34,
            minChildSize: 0.16,
            maxChildSize: 0.68,
            builder: (context, scrollCtrl) => Material(
              elevation: 8,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Row(
                      children: [
                        Text(
                          '${_selectedPins.length} ${s.t('multi_map_pins')}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        if (_loadingSearch || _loadingRoute)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        TextButton(
                          onPressed: _selectedPins.isNotEmpty
                              ? _saveSelectedToPlan
                              : null,
                          child: Text(s.t('multi_map_add_all_plan')),
                        ),
                        const SizedBox(width: 4),
                        FilledButton.icon(
                          onPressed: _selectedPins.length >= 2
                              ? _buildRouteForSelected
                              : null,
                          icon: const Icon(Icons.alt_route, size: 18),
                          label: Text(s.t('multi_map_route')),
                        ),
                      ],
                    ),
                  ),
                  if (_loadingSearch)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(s.t('multi_map_searching')),
                    )
                  else if (_searchResults.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(s.t('multi_map_empty')),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        itemCount: _searchResults.length,
                        itemBuilder: (context, i) {
                          final item = _searchResults[i];
                          final pinned = _selectedPins.containsKey(item.id);
                          return CheckboxListTile(
                            value: pinned,
                            title: Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              item.address,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            secondary: Text(item.rating.toStringAsFixed(1)),
                            onChanged: (_) => _togglePin(item),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// JELAJAH, FILTER & REKOMENDASI HYBRID (OSM + OFFLINE)
// ============================================================================

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.state});

  final JogjisState state;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController controller = TextEditingController();
  String sortBy = 'Rekomendasi';
  Timer? _debounce;
  bool _loadingOnline = false;
  bool _usedFallback = false;
  String? _onlineError;
  List<OnlinePlaceCandidate> _onlineNearby = [];
  String _lastOnlineKey = '';

  static final List<String> categories =
      JogjisStrings._categoryKeys.keys.toList();

  @override
  void initState() {
    super.initState();
    controller.text = widget.state.searchQuery;
    widget.state.addListener(_onStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleOnlineFetch());
  }

  void _onStateChanged() {
    if (!mounted) return;
    if (controller.text != widget.state.searchQuery) {
      controller.value = TextEditingValue(
        text: widget.state.searchQuery,
        selection: TextSelection.collapsed(
          offset: widget.state.searchQuery.length,
        ),
      );
    }
    _scheduleOnlineFetch();
  }

  void _scheduleOnlineFetch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _fetchOnlineAroundAnchor(force: false);
    });
  }

  Destination? _resolveAnchor(List<Destination> matched) {
    final saved = widget.state.searchAnchorDestination;
    if (saved != null) return saved;
    if (controller.text.trim().isNotEmpty && matched.isNotEmpty) {
      return matched.first;
    }
    return null;
  }

  Future<void> _fetchOnlineAroundAnchor({bool force = true}) async {
    final matched = _filteredLocal();
    final anchor = _resolveAnchor(matched);
    if (anchor == null) {
      if (mounted && (_onlineNearby.isNotEmpty || _onlineError != null)) {
        setState(() {
          _onlineNearby = [];
          _usedFallback = false;
          _onlineError = null;
          _lastOnlineKey = '';
        });
      }
      return;
    }

    final cat = widget.state.selectedCategoryFilter;
    final langCode = widget.state.language.code;
    final key = '${anchor.id}|$cat|$langCode';
    if (!force && key == _lastOnlineKey) return;
    _lastOnlineKey = key;

    if (mounted) {
      setState(() {
        _loadingOnline = true;
        _usedFallback = false;
        _onlineError = null;
      });
    }

    final res = await OnlinePlacesService.searchNearbyHybrid(
      latitude: anchor.latitude,
      longitude: anchor.longitude,
      category: cat,
      radiusMeters: 5000,
      languageCode: langCode,
      excludeId: anchor.id,
      fallbackRadiusKm: 16.0,
      forceRefresh: force,
    );

    if (!mounted) return;
    setState(() {
      _onlineNearby = res.items;
      _loadingOnline = false;
      _usedFallback = res.isOfflineFallback;
      _onlineError = res.errorDetail;
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.state.removeListener(_onStateChanged);
    controller.dispose();
    super.dispose();
  }

  List<Destination> _filteredLocal() {
    final query = controller.text.trim().toLowerCase();
    final activeCategory = widget.state.selectedCategoryFilter;
    final lang = widget.state.language;
    final result = destinations.where((item) {
      final categoryMatch =
          activeCategory == 'Semua' || item.category == activeCategory;
      final textMatch = query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.localizedShortDesc(lang).toLowerCase().contains(query) ||
          item.shortDescription.toLowerCase().contains(query) ||
          item.tags.any((tag) => tag.toLowerCase().contains(query));
      return categoryMatch && textMatch;
    }).toList();

    if (sortBy == 'Rating tertinggi') {
      result.sort((a, b) => b.rating.compareTo(a.rating));
    } else if (sortBy == 'Nama A-Z') {
      result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  Future<void> _addCandidateToPlan(OnlinePlaceCandidate cand) async {
    final s = widget.state.strings;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selectedDate == null || !mounted) return;
    final dest = cand.toDestination();
    await widget.state.addPlan(dest.id, selectedDate, customDestination: dest);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('plan_added_snack'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final items = _filteredLocal();
    final anchor = _resolveAnchor(items);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.t('explore_title'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                IconButton(
                  tooltip: s.t('open_multi_map'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MultiPlaceMapSheet(
                          state: widget.state,
                          initialQuery: controller.text.trim(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.map_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: controller,
              onChanged: widget.state.setSearchQuery,
              decoration: InputDecoration(
                hintText: s.t('search_explore_hint'),
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 58,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index];
                final selected =
                    widget.state.selectedCategoryFilter == category;
                return ChoiceChip(
                  label: Text(s.categoryLabel(category)),
                  selected: selected,
                  onSelected: (_) => widget.state.setCategoryFilter(category),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
            child: Row(
              children: [
                Text(
                  '${items.length} ${s.t('found_places')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                DropdownButton<String>(
                  value: sortBy,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                      value: 'Rekomendasi',
                      child: Text(s.t('sort_rec')),
                    ),
                    DropdownMenuItem(
                      value: 'Rating tertinggi',
                      child: Text(s.t('sort_rating')),
                    ),
                    DropdownMenuItem(
                      value: 'Nama A-Z',
                      child: Text(s.t('sort_name')),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => sortBy = value);
                  },
                ),
              ],
            ),
          ),
          if (anchor != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: _OnlineRecommendationsPanel(
                title: '${s.t('online_nearby_title')}: ${anchor.name}',
                candidates: _onlineNearby,
                isLoading: _loadingOnline,
                usedFallback: _usedFallback,
                errorDetail: _onlineError,
                strings: s,
                onRefresh: () => _fetchOnlineAroundAnchor(force: true),
                onClearAnchor: () => widget.state.setSearchAnchor(null),
                onAddToPlan: _addCandidateToPlan,
              ),
            ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: s.t('not_found_title'),
                    message: s.t('not_found_msg'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => DestinationListTile(
                      destination: items[index],
                      state: widget.state,
                      onSetAnchor: () {
                        widget.state.setSearchAnchor(items[index]);
                        _fetchOnlineAroundAnchor(force: true);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OnlineRecommendationsPanel extends StatelessWidget {
  const _OnlineRecommendationsPanel({
    required this.title,
    required this.candidates,
    required this.isLoading,
    required this.usedFallback,
    required this.strings,
    required this.onRefresh,
    required this.onAddToPlan,
    this.errorDetail,
    this.onClearAnchor,
  });

  final String title;
  final List<OnlinePlaceCandidate> candidates;
  final bool isLoading;
  final bool usedFallback;
  final String? errorDetail;
  final JogjisStrings strings;
  final VoidCallback onRefresh;
  final VoidCallback? onClearAnchor;
  final ValueChanged<OnlinePlaceCandidate> onAddToPlan;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  usedFallback
                      ? Icons.offline_pin_rounded
                      : Icons.public_rounded,
                  size: 18,
                  color: usedFallback ? AppTheme.navy : AppTheme.blue,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                if (usedFallback)
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2F8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      strings.t('online_offline_badge'),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF18335D),
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: strings.t('online_refresh'),
                  visualDensity: VisualDensity.compact,
                  onPressed: isLoading ? null : onRefresh,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                ),
                if (onClearAnchor != null)
                  IconButton(
                    tooltip: strings.t('online_clear_anchor'),
                    visualDensity: VisualDensity.compact,
                    onPressed: onClearAnchor,
                    icon: const Icon(Icons.close, size: 18),
                  ),
              ],
            ),
            if (isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      strings.t('online_loading'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              )
            else if (candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  strings.t('online_empty'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              SizedBox(
                height: 104,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: candidates.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final c = candidates[i];
                    return Container(
                      width: 210,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            c.address.isNotEmpty ? c.address : c.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              if (c.rating != null) ...[
                                const Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  c.rating!.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ] else
                                Text(
                                  c.isLocal ? 'Lokal' : 'OSM',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).hintColor,
                                  ),
                                ),
                              const Spacer(),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () => onAddToPlan(c),
                                child: Text(
                                  strings.t('online_add_plan'),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// FAVORIT
// ============================================================================

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key, required this.state});

  final JogjisState state;

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    final items = destinations
        .where((item) => state.favoriteIds.contains(item.id))
        .toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Text(
              s.t('fav_title'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_border,
                    title: s.t('fav_empty_title'),
                    message: s.t('fav_empty_msg'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => DestinationListTile(
                      destination: items[index],
                      state: state,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// RENCANA PERJALANAN, NAVIGASI, PEMETAAN RUTE (OSRM) & REKOMENDASI HYBRID
// ============================================================================

class JogjaRouteMapCard extends StatefulWidget {
  const JogjaRouteMapCard({
    super.key,
    required this.stops,
    required this.strings,
    required this.state,
    required this.dayKey,
    required this.isNavigating,
    this.userLat,
    this.userLng,
    this.onRoutePointsChanged,
  });

  final List<PlannedStop> stops;
  final JogjisStrings strings;
  final JogjisState state;
  final String dayKey;
  final bool isNavigating;
  final double? userLat;
  final double? userLng;
  final ValueChanged<List<LatLng>>? onRoutePointsChanged;

  @override
  State<JogjaRouteMapCard> createState() => _JogjaRouteMapCardState();
}

class _JogjaRouteMapCardState extends State<JogjaRouteMapCard> {
  GoogleMapController? _mapController;
  int _targetIndex = 0;
  List<LatLng> _roadPoints = [];
  String _lastRouteSignature = '';
  bool _isStraightLineFallback = false;
  String? _routeStatusMessage;

  LatLng? get _userLatLng =>
      (widget.userLat != null && widget.userLng != null)
          ? LatLng(widget.userLat!, widget.userLng!)
          : null;

  void _animateToUser() {
    final pos = _userLatLng;
    if (pos == null || _mapController == null) return;
    _mapController!.animateCamera(CameraUpdate.newLatLngZoom(pos, 15.0));
  }

  @override
  void initState() {
    super.initState();
    _syncRoadPolyline();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant JogjaRouteMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.stops.isEmpty) {
      if (_targetIndex != 0 ||
          _roadPoints.isNotEmpty ||
          _isStraightLineFallback ||
          _routeStatusMessage != null) {
        setState(() {
          _targetIndex = 0;
          _roadPoints = [];
          _lastRouteSignature = '';
          _isStraightLineFallback = false;
          _routeStatusMessage = null;
        });
        widget.onRoutePointsChanged?.call(const []);
      }
      return;
    }

    if (!widget.isNavigating && oldWidget.isNavigating && _targetIndex != 0) {
      setState(() => _targetIndex = 0);
    } else if (_targetIndex >= widget.stops.length) {
      setState(() => _targetIndex = widget.stops.length - 1);
    }

    final userPos = _userLatLng;
    if (widget.isNavigating && userPos != null) {
      final target = widget.stops[_targetIndex].destination;
      final distKm = RoutePlanner.haversineKm(
        userPos.latitude,
        userPos.longitude,
        target.latitude,
        target.longitude,
      );
      if (distKm <= 0.15 && _targetIndex < widget.stops.length - 1) {
        setState(() => _targetIndex += 1);
      }

      final posChanged = oldWidget.userLat != widget.userLat ||
          oldWidget.userLng != widget.userLng ||
          !oldWidget.isNavigating;
      if (posChanged) _animateToUser();
    }

    _syncRoadPolyline();
  }

  List<LatLng> _collectWaypoints() {
    final userPos = _userLatLng;
    return <LatLng>[
      if (userPos != null) userPos,
      ...widget.stops.map(
        (stop) => LatLng(stop.destination.latitude, stop.destination.longitude),
      ),
    ];
  }

  Future<void> _syncRoadPolyline({bool force = false}) async {
    final s = widget.strings;
    final waypoints = _collectWaypoints();
    if (waypoints.length < 2) {
      if (_roadPoints.isNotEmpty && mounted) {
        setState(() {
          _roadPoints = [];
          _lastRouteSignature = '';
          _isStraightLineFallback = false;
          _routeStatusMessage = null;
        });
        widget.onRoutePointsChanged?.call(waypoints);
      }
      return;
    }

    final sig = waypoints
        .map((p) =>
            '${p.latitude.toStringAsFixed(4)},${p.longitude.toStringAsFixed(4)}')
        .join('|');
    if (!force &&
        sig == _lastRouteSignature &&
        _roadPoints.isNotEmpty &&
        !_isStraightLineFallback) {
      return;
    }
    _lastRouteSignature = sig;

    final coords =
        waypoints.map((p) => '${p.longitude},${p.latitude}').join(';');
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/$coords'
      '?overview=full&geometries=geojson',
    );

    try {
      final resp = await http
          .get(uri, headers: {'User-Agent': 'JOGJIS-Tourism-Prototype/1.0'})
          .timeout(const Duration(seconds: 9));
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final routes = decoded['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final geometry = (routes.first as Map<String, dynamic>)['geometry']
              as Map<String, dynamic>?;
          final coordsList = geometry?['coordinates'] as List<dynamic>?;
          if (coordsList != null && coordsList.length >= 2) {
            final points = coordsList.map((c) {
              final pair = c as List<dynamic>;
              return LatLng(
                (pair[1] as num).toDouble(),
                (pair[0] as num).toDouble(),
              );
            }).toList();
            if (mounted) {
              setState(() {
                _roadPoints = points;
                _isStraightLineFallback = false;
                _routeStatusMessage = null;
              });
              widget.onRoutePointsChanged?.call(points);
              return;
            }
          }
        }
      }
    } catch (_) {
      _lastRouteSignature = '';
    }

    if (mounted) {
      setState(() {
        if (_roadPoints.isEmpty || _isStraightLineFallback) {
          _roadPoints = waypoints;
        }
        _isStraightLineFallback = true;
        _routeStatusMessage = s.t('route_fallback_err');
      });
      widget.onRoutePointsChanged?.call(waypoints);
    }
  }

  void _fitAllPoints(List<LatLng> points) {
    if (points.isEmpty || _mapController == null) return;
    if (points.length == 1) {
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(points.first, 14.0),
      );
      return;
    }

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;

    for (final p in points) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        48,
      ),
    );
  }

  void _centerOnUser() {
    if (_userLatLng != null && _mapController != null) {
      _animateToUser();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.strings.t('my_location_tap')),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _openFullScreenMap(List<LatLng> activePolylinePoints) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => FullScreenRouteMapScreen(
          stops: widget.stops,
          state: widget.state,
          dayKey: widget.dayKey,
          initialTargetIndex: _targetIndex,
          initialRoadPoints: activePolylinePoints,
          initialFallback: _isStraightLineFallback,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final userPos = _userLatLng;
    final hasUser = userPos != null;
    final waypoints = _collectWaypoints();
    final center = waypoints.isNotEmpty
        ? waypoints.first
        : const LatLng(-7.7956, 110.3695);

    Destination? nextDest;
    double? remKm;
    int? remMins;
    String? bearingText;

    if (widget.stops.isNotEmpty) {
      final safeIdx = _targetIndex.clamp(0, widget.stops.length - 1);
      nextDest = widget.stops[safeIdx].destination;
      if (hasUser) {
        remKm = RoutePlanner.haversineKm(
          userPos.latitude,
          userPos.longitude,
          nextDest.latitude,
          nextDest.longitude,
        );
        remMins = RoutePlanner.estimatedMinutes(remKm);
        final brng = RoutePlanner.bearingDeg(
          userPos.latitude,
          userPos.longitude,
          nextDest.latitude,
          nextDest.longitude,
        );
        bearingText = '${brng.round()}° ${RoutePlanner.compassLabel(brng)}';
      }
    }

    final markers = <Marker>{
      ...List.generate(widget.stops.length, (i) {
        final d = widget.stops[i].destination;
        final isCurrentTarget = widget.isNavigating && i == _targetIndex;
        return Marker(
          markerId: MarkerId('stop_${d.id}_$i'),
          position: LatLng(d.latitude, d.longitude),
          infoWindow: InfoWindow(
            title: '#${i + 1} ${d.name}',
            snippet: d.address,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            isCurrentTarget
                ? BitmapDescriptor.hueOrange
                : BitmapDescriptor.hueGreen,
          ),
        );
      }),
    };

    final activePolylinePoints =
        _roadPoints.isNotEmpty ? _roadPoints : waypoints;

    final polylines = <Polyline>{
      if (activePolylinePoints.length >= 2)
        Polyline(
          polylineId: const PolylineId('jogja_road_route'),
          points: activePolylinePoints,
          width: 4,
          color: _isStraightLineFallback ? AppTheme.orange : AppTheme.blue,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isStraightLineFallback && waypoints.length >= 2)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _routeStatusMessage ?? s.t('route_fallback_err'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => _syncRoadPolyline(force: true),
                  child: Text(s.t('route_retry')),
                ),
              ],
            ),
          ),
        if (widget.isNavigating && nextDest != null)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.primaryGreen.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.navigation_rounded,
                      size: 18,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${s.t('nav_next_target')}: #${_targetIndex + 1} ${nextDest.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (remKm != null)
                      _InfoPill(
                        icon: Icons.straighten_rounded,
                        text:
                            '${s.t('nav_remaining')}: ${RoutePlanner.formatDistance(remKm)}',
                      ),
                    if (remMins != null)
                      _InfoPill(
                        icon: Icons.schedule_rounded,
                        text: '${s.t('nav_eta')}: ~$remMins min',
                      ),
                    if (bearingText != null)
                      _InfoPill(
                        icon: Icons.explore_outlined,
                        text: '${s.t('nav_bearing')}: $bearingText',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 230,
            width: double.infinity,
            child: Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: center,
                    zoom: 12.0,
                  ),
                  onMapCreated: (controller) {
                    _mapController = controller;
                    _syncRoadPolyline(force: true);
                    if (waypoints.length >= 2) {
                      _fitAllPoints(waypoints);
                    }
                  },
                  myLocationEnabled: hasUser,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: markers,
                  polylines: polylines,
                ),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: null,
                        tooltip: s.t('nav_center_me'),
                        onPressed: _centerOnUser,
                        child: Icon(
                          Icons.my_location_rounded,
                          size: 18,
                          color: hasUser ? AppTheme.primaryGreen : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: null,
                        tooltip: s.t('nav_fit_all'),
                        onPressed: () => _fitAllPoints(waypoints),
                        child: const Icon(Icons.zoom_out_map_rounded, size: 18),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: null,
                        tooltip: s.t('nav_fullscreen'),
                        onPressed: () =>
                            _openFullScreenMap(activePolylinePoints),
                        child: const Icon(Icons.fullscreen_rounded, size: 20),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// PETA RUTE LAYAR PENUH (FULL SCREEN)
// ============================================================================

class FullScreenRouteMapScreen extends StatefulWidget {
  const FullScreenRouteMapScreen({
    super.key,
    required this.stops,
    required this.state,
    required this.dayKey,
    this.initialTargetIndex = 0,
    this.initialRoadPoints = const [],
    this.initialFallback = false,
  });

  final List<PlannedStop> stops;
  final JogjisState state;
  final String dayKey;
  final int initialTargetIndex;
  final List<LatLng> initialRoadPoints;
  final bool initialFallback;

  @override
  State<FullScreenRouteMapScreen> createState() =>
      _FullScreenRouteMapScreenState();
}

class _FullScreenRouteMapScreenState extends State<FullScreenRouteMapScreen> {
  GoogleMapController? _mapController;
  late int _targetIndex;
  late List<LatLng> _roadPoints;
  late bool _isStraightLineFallback;
  bool _didInitialFit = false;

  @override
  void initState() {
    super.initState();
    _targetIndex = widget.stops.isEmpty
        ? 0
        : widget.initialTargetIndex.clamp(0, widget.stops.length - 1);
    _roadPoints = List<LatLng>.from(widget.initialRoadPoints);
    _isStraightLineFallback = widget.initialFallback;
    if (_roadPoints.length < 2) {
      _fetchRoadRoute();
    }
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  List<LatLng> _waypoints(Position? pos) => [
        if (pos != null) LatLng(pos.latitude, pos.longitude),
        ...widget.stops.map(
          (stop) => LatLng(stop.destination.latitude, stop.destination.longitude),
        ),
      ];

  Future<void> _fetchRoadRoute() async {
    final pos = widget.state.currentPosition;
    final pts = _waypoints(pos);
    if (pts.length < 2) return;

    final coords = pts.map((p) => '${p.longitude},${p.latitude}').join(';');
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/$coords'
      '?overview=full&geometries=geojson',
    );

    try {
      final resp = await http
          .get(uri, headers: {'User-Agent': 'JOGJIS-Tourism-Prototype/1.0'})
          .timeout(const Duration(seconds: 9));
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final routes = decoded['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final coordsList = ((routes.first as Map<String, dynamic>)['geometry']
              as Map<String, dynamic>?)?['coordinates'] as List<dynamic>?;
          if (coordsList != null && coordsList.length >= 2 && mounted) {
            final points = coordsList.map((c) {
              final pair = c as List<dynamic>;
              return LatLng(
                (pair[1] as num).toDouble(),
                (pair[0] as num).toDouble(),
              );
            }).toList();
            setState(() {
              _roadPoints = points;
              _isStraightLineFallback = false;
            });
            if (_mapController != null) {
              _fitAll(points);
            }
            return;
          }
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _roadPoints = pts;
        _isStraightLineFallback = true;
      });
    }
  }

  void _fitAll(List<LatLng> pts) {
    if (pts.isEmpty || _mapController == null) return;
    if (pts.length == 1) {
      _mapController!.animateCamera(CameraUpdate.newLatLngZoom(pts.first, 14.5));
      return;
    }

    var minLat = pts.first.latitude;
    var maxLat = pts.first.latitude;
    var minLng = pts.first.longitude;
    var maxLng = pts.first.longitude;

    for (final p in pts) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        76,
      ),
    );
  }

  Future<void> _openMapsExternal(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.state.strings.t('maps_error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final initPos = widget.state.currentPosition;
    final initWaypoints = _waypoints(initPos);
    final center = initWaypoints.isNotEmpty
        ? initWaypoints.first
        : const LatLng(-7.7956, 110.3695);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AnimatedBuilder(
        animation: widget.state,
        builder: (context, _) {
          final s = widget.state.strings;
          final pos = widget.state.currentPosition;
          final hasUser = pos != null;
          final isNav = widget.state.activeNavigatingDayKey == widget.dayKey;
          final waypoints = _waypoints(pos);

          final safeIdx = widget.stops.isEmpty
              ? 0
              : _targetIndex.clamp(0, widget.stops.length - 1);
          final nextDest =
              widget.stops.isNotEmpty ? widget.stops[safeIdx].destination : null;

          double? remKm;
          int? remMins;
          String? bearingText;
          if (hasUser && nextDest != null) {
            remKm = RoutePlanner.haversineKm(
              pos.latitude,
              pos.longitude,
              nextDest.latitude,
              nextDest.longitude,
            );
            remMins = RoutePlanner.estimatedMinutes(remKm);
            final brng = RoutePlanner.bearingDeg(
              pos.latitude,
              pos.longitude,
              nextDest.latitude,
              nextDest.longitude,
            );
            bearingText =
                '${brng.round()}° ${RoutePlanner.compassLabel(brng)}';
          }

          final routeUri = RoutePlanner.buildRouteUri(
            widget.stops.map((e) => e.destination).toList(),
            userLat: pos?.latitude,
            userLng: pos?.longitude,
          );

          final markers = <Marker>{
            for (var i = 0; i < widget.stops.length; i++)
              Marker(
                markerId:
                    MarkerId('fs_stop_${widget.stops[i].destination.id}_$i'),
                position: LatLng(
                  widget.stops[i].destination.latitude,
                  widget.stops[i].destination.longitude,
                ),
                infoWindow: InfoWindow(
                  title: '#${i + 1} ${widget.stops[i].destination.name}',
                  snippet: widget.stops[i].destination.address,
                ),
                icon: BitmapDescriptor.defaultMarkerWithHue(
                  i == safeIdx
                      ? BitmapDescriptor.hueOrange
                      : BitmapDescriptor.hueGreen,
                ),
              ),
          };

          final polyPts = _roadPoints.length >= 2 ? _roadPoints : waypoints;
          final polylines = <Polyline>{
            if (polyPts.length >= 2)
              Polyline(
                polylineId: const PolylineId('fs_jogja_route'),
                points: polyPts,
                width: 5,
                color:
                    _isStraightLineFallback ? AppTheme.orange : AppTheme.blue,
              ),
          };

          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: GoogleMap(
                  initialCameraPosition:
                      CameraPosition(target: center, zoom: 12.5),
                  onMapCreated: (c) {
                    _mapController = c;
                    if (!_didInitialFit && waypoints.length >= 2) {
                      _didInitialFit = true;
                      _fitAll(polyPts);
                    }
                  },
                  myLocationEnabled: hasUser,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: markers,
                  polylines: polylines,
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Material(
                          color: Theme.of(context).cardColor,
                          shape: const CircleBorder(),
                          elevation: 4,
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        if (isNav && nextDest != null) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: Material(
                              color: Theme.of(context).cardColor,
                              elevation: 4,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${s.t('nav_next_target')}: #${safeIdx + 1} ${nextDest.name}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      [
                                        if (remKm != null)
                                          RoutePlanner.formatDistance(remKm),
                                        if (remMins != null) '~$remMins min',
                                        if (bearingText != null) bearingText,
                                      ].join(' • '),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                bottom: 98,
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.stops.length > 1) ...[
                        FloatingActionButton.small(
                          heroTag: 'fs_next_stop',
                          tooltip: s.t('nav_next_stop'),
                          onPressed: () {
                            final next =
                                (_targetIndex + 1) % widget.stops.length;
                            setState(() => _targetIndex = next);
                            final d = widget.stops[next].destination;
                            _mapController?.animateCamera(
                              CameraUpdate.newLatLngZoom(
                                LatLng(d.latitude, d.longitude),
                                15.0,
                              ),
                            );
                          },
                          child: const Icon(Icons.skip_next_rounded),
                        ),
                        const SizedBox(height: 8),
                      ],
                      FloatingActionButton.small(
                        heroTag: 'fs_me',
                        tooltip: s.t('nav_center_me'),
                        onPressed: () {
                          if (hasUser && _mapController != null) {
                            _mapController!.animateCamera(
                              CameraUpdate.newLatLngZoom(
                                LatLng(pos.latitude, pos.longitude),
                                15.5,
                              ),
                            );
                          }
                        },
                        child: const Icon(Icons.my_location_rounded),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'fs_fit',
                        tooltip: s.t('nav_fit_all'),
                        onPressed: () => _fitAll(polyPts),
                        child: const Icon(Icons.zoom_out_map_rounded),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Material(
                      color: Theme.of(context).cardColor,
                      elevation: 6,
                      borderRadius: BorderRadius.circular(18),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: isNav
                                  ? OutlinedButton.icon(
                                      onPressed: () =>
                                          widget.state.stopNavigation(),
                                      icon: const Icon(
                                        Icons.stop_circle_outlined,
                                        size: 18,
                                      ),
                                      label: Text(
                                        s.t('nav_stop'),
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    )
                                  : FilledButton.tonalIcon(
                                      onPressed: () => widget.state
                                          .startNavigation(widget.dayKey),
                                      icon: const Icon(
                                        Icons.navigation_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        s.t('nav_start'),
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 6,
                              child: FilledButton.icon(
                                onPressed: () =>
                                    _openMapsExternal(context, routeUri),
                                icon: const Icon(Icons.map_rounded, size: 18),
                                label: Text(
                                  s.t('open_route_maps'),
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key, required this.state});

  final JogjisState state;

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  bool nearestOrder = true;
  final Map<String, List<LatLng>> _routePointsByDay = {};
  final Map<String, String> _selectedCategoryByDay = {};
  final Map<String, bool> _alongRouteModeByDay = {};
  final Map<String, List<OnlinePlaceCandidate>> _onlineByDay = {};
  final Map<String, bool> _loadingByDay = {};
  final Map<String, bool> _fallbackByDay = {};
  final Map<String, String?> _errorByDay = {};

  static const _filterCategories = [
    'Semua',
    'Kuliner',
    'Alam',
    'Budaya',
    'Belanja',
  ];

  Future<void> _fetchDayOnline(
    String dayKey,
    List<PlannedStop> stops, {
    bool force = false,
  }) async {
    if (stops.isEmpty) return;
    if (_loadingByDay[dayKey] == true) return;

    final cat = _selectedCategoryByDay[dayKey] ?? 'Semua';
    final alongMode = _alongRouteModeByDay[dayKey] ?? true;
    final langCode = widget.state.language.code;

    if (!force && _onlineByDay.containsKey(dayKey)) return;

    setState(() {
      _loadingByDay[dayKey] = true;
      _fallbackByDay[dayKey] = false;
      _errorByDay[dayKey] = null;
    });

    final midStop = stops[stops.length ~/ 2].destination;
    final res = await OnlinePlacesService.searchNearbyHybrid(
      latitude: midStop.latitude,
      longitude: midStop.longitude,
      category: cat,
      radiusMeters: alongMode ? 6000 : 4500,
      languageCode: langCode,
      fallbackRadiusKm: 18.0,
      forceRefresh: force,
    );

    final routePts = _routePointsByDay[dayKey] ?? const <LatLng>[];
    var items = alongMode && routePts.length >= 2
        ? RouteCorridorFilter.filterAlongRoute(
            candidates: res.items,
            routePoints: routePts,
            corridorKm: 4.5,
          )
        : res.items;

    if (items.isEmpty) {
      items = res.items.isNotEmpty
          ? res.items
          : OnlinePlacesService.localFallback(
              latitude: midStop.latitude,
              longitude: midStop.longitude,
              category: cat,
              radiusKm: 25.0,
            );
    }

    if (!mounted) return;
    setState(() {
      _onlineByDay[dayKey] = items;
      _loadingByDay[dayKey] = false;
      _fallbackByDay[dayKey] = res.isOfflineFallback;
      _errorByDay[dayKey] = res.errorDetail;
    });
  }

  Future<void> _addCandidateToDay(
    OnlinePlaceCandidate cand,
    DateTime dayDate,
  ) async {
    final s = widget.state.strings;
    final dest = cand.toDestination();
    await widget.state.addPlan(dest.id, dayDate, customDestination: dest);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('plan_added_snack'))),
      );
    }
  }

  Future<void> _launchUri(BuildContext context, Uri uri) async {
    final s = widget.state.strings;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('maps_error'))),
      );
    }
  }

  Future<void> _toggleNavigation(BuildContext context, String dayKey) async {
    final s = widget.state.strings;
    if (widget.state.activeNavigatingDayKey == dayKey) {
      await widget.state.stopNavigation();
      return;
    }
    final ok = await widget.state.startNavigation(dayKey);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.state.locationError ?? s.t('nav_need_gps'),
          ),
        ),
      );
    }
  }

  Map<String, List<TripPlan>> _groupByDay(List<TripPlan> source) {
    final sortedRaw = [...source]
      ..sort((a, b) => a.visitDate.compareTo(b.visitDate));
    final grouped = <String, List<TripPlan>>{};
    for (final plan in sortedRaw) {
      final d = plan.visitDate;
      final key =
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      grouped.putIfAbsent(key, () => []).add(plan);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final grouped = _groupByDay(widget.state.plans);
    final dayKeys = grouped.keys.toList();
    final userPos = widget.state.currentPosition;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.t('plan_title'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                if (widget.state.plans.isNotEmpty)
                  FilterChip(
                    label: Text(
                      s.t('optimize_order'),
                      style: const TextStyle(fontSize: 12),
                    ),
                    selected: nearestOrder,
                    onSelected: (val) => setState(() => nearestOrder = val),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              s.t('plan_subtitle'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      userPos != null
                          ? Icons.my_location_rounded
                          : Icons.location_searching_rounded,
                      color: userPos != null
                          ? AppTheme.primaryGreen
                          : AppTheme.blue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.t('my_location_title'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            userPos != null
                                ? '${userPos.latitude.toStringAsFixed(4)}, '
                                    '${userPos.longitude.toStringAsFixed(4)}'
                                : (widget.state.locationError ??
                                    s.t('my_location_tap')),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (userPos != null)
                      IconButton(
                        tooltip: s.t('reset_tooltip'),
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: widget.state.clearCurrentLocation,
                      ),
                    FilledButton.tonal(
                      onPressed: widget.state.isLocating
                          ? null
                          : () => widget.state.fetchCurrentLocation(),
                      child: widget.state.isLocating
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              userPos != null
                                  ? s.t('update_btn')
                                  : s.t('detect_btn'),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: dayKeys.isEmpty
                ? EmptyState(
                    icon: Icons.route_outlined,
                    title: s.t('plan_empty_title'),
                    message: s.t('plan_empty_msg'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: dayKeys.length + 1,
                    itemBuilder: (context, index) {
                      if (index == dayKeys.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            s.t('route_hint'),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).hintColor,
                                ),
                          ),
                        );
                      }

                      final dayKey = dayKeys[index];
                      final dayPlans = grouped[dayKey]!;
                      final sampleDate = dayPlans.first.visitDate;
                      final isNavDay =
                          widget.state.activeNavigatingDayKey == dayKey;
                      final stops = RoutePlanner.orderNearestStops(
                        dayPlans,
                        destinations,
                        nearestOrder: nearestOrder,
                        userLat: userPos?.latitude,
                        userLng: userPos?.longitude,
                      );
                      final totalKm = RoutePlanner.totalDistanceKm(stops);
                      final estMins = RoutePlanner.estimatedMinutes(totalKm);
                      final routeUri = RoutePlanner.buildRouteUri(
                        stops.map((e) => e.destination).toList(),
                        userLat: userPos?.latitude,
                        userLng: userPos?.longitude,
                      );

                      final selectedCat =
                          _selectedCategoryByDay[dayKey] ?? 'Semua';
                      final alongMode = _alongRouteModeByDay[dayKey] ?? true;

                      if (!_onlineByDay.containsKey(dayKey) &&
                          (_loadingByDay[dayKey] != true)) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            _fetchDayOnline(dayKey, stops, force: false);
                          }
                        });
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 16,
                                    color: AppTheme.primaryGreen,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _formatDate(
                                          sampleDate, widget.state.language),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${stops.length} ${s.t('stops_label')}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _InfoPill(
                                    icon: Icons.straighten_rounded,
                                    text:
                                        '${s.t('est_distance')}: ${totalKm.toStringAsFixed(1)} km',
                                  ),
                                  _InfoPill(
                                    icon: Icons.schedule_rounded,
                                    text: '${s.t('est_time')}: ~$estMins min',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              JogjaRouteMapCard(
                                stops: stops,
                                strings: s,
                                state: widget.state,
                                dayKey: dayKey,
                                isNavigating: isNavDay,
                                userLat: userPos?.latitude,
                                userLng: userPos?.longitude,
                                onRoutePointsChanged: (pts) {
                                  _routePointsByDay[dayKey] = pts;
                                  final existing = _onlineByDay[dayKey];
                                  final activeAlong =
                                      _alongRouteModeByDay[dayKey] ?? true;
                                  if (activeAlong &&
                                      existing != null &&
                                      existing.isNotEmpty &&
                                      pts.length >= 2) {
                                    final filtered =
                                        RouteCorridorFilter.filterAlongRoute(
                                      candidates: existing,
                                      routePoints: pts,
                                      corridorKm: 4.5,
                                    );
                                    if (filtered.isNotEmpty && mounted) {
                                      setState(() {
                                        _onlineByDay[dayKey] = filtered;
                                      });
                                    }
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 4,
                                    child: isNavDay
                                        ? OutlinedButton.icon(
                                            onPressed: () => _toggleNavigation(
                                                context, dayKey),
                                            icon: const Icon(
                                                Icons.stop_circle_outlined,
                                                size: 18),
                                            label: Text(
                                              s.t('nav_stop'),
                                              maxLines: 1,
                                              softWrap: false,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          )
                                        : FilledButton.tonalIcon(
                                            onPressed: () => _toggleNavigation(
                                                context, dayKey),
                                            icon: const Icon(
                                                Icons.navigation_rounded,
                                                size: 18),
                                            label: Text(
                                              s.t('nav_start'),
                                              maxLines: 1,
                                              softWrap: false,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 6,
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          _launchUri(context, routeUri),
                                      icon: const Icon(Icons.map_rounded,
                                          size: 18),
                                      label: Text(
                                        s.t('open_route_maps'),
                                        maxLines: 1,
                                        softWrap: false,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 22),
                              Text(
                                s.t('online_route_section'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    label: Text(s.t('online_mode_along')),
                                    selected: alongMode,
                                    onSelected: (_) {
                                      setState(() {
                                        _alongRouteModeByDay[dayKey] = true;
                                      });
                                      _fetchDayOnline(dayKey, stops,
                                          force: true);
                                    },
                                  ),
                                  ChoiceChip(
                                    label: Text(s.t('online_mode_around')),
                                    selected: !alongMode,
                                    onSelected: (_) {
                                      setState(() {
                                        _alongRouteModeByDay[dayKey] = false;
                                      });
                                      _fetchDayOnline(dayKey, stops,
                                          force: true);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 38,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _filterCategories.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 6),
                                  itemBuilder: (context, ci) {
                                    final cat = _filterCategories[ci];
                                    return ChoiceChip(
                                      label: Text(
                                        s.categoryLabel(cat),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      selected: selectedCat == cat,
                                      onSelected: (_) {
                                        setState(() {
                                          _selectedCategoryByDay[dayKey] = cat;
                                        });
                                        _fetchDayOnline(dayKey, stops,
                                            force: true);
                                      },
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
                              _OnlineRecommendationsPanel(
                                title: alongMode
                                    ? s.t('online_mode_along')
                                    : s.t('online_mode_around'),
                                candidates:
                                    _onlineByDay[dayKey] ?? const [],
                                isLoading: _loadingByDay[dayKey] ?? false,
                                usedFallback: _fallbackByDay[dayKey] ?? false,
                                errorDetail: _errorByDay[dayKey],
                                strings: s,
                                onRefresh: () =>
                                    _fetchDayOnline(dayKey, stops, force: true),
                                onAddToPlan: (cand) =>
                                    _addCandidateToDay(cand, sampleDate),
                              ),
                              const Divider(height: 22),
                              ...List.generate(stops.length, (stopIdx) {
                                final stop = stops[stopIdx];
                                final isLast = stopIdx == stops.length - 1;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (stop.legKmFromPrev != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          left: 11,
                                          bottom: 6,
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.arrow_downward_rounded,
                                              size: 14,
                                              color: AppTheme.blue,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              '${stop.legKmFromPrev!.toStringAsFixed(1)} km',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppTheme.blue,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => _openDetail(
                                        context,
                                        stop.destination,
                                        widget.state,
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 13,
                                            backgroundColor:
                                                AppTheme.primaryGreen,
                                            child: Text(
                                              '${stopIdx + 1}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: SizedBox(
                                              width: 48,
                                              height: 48,
                                              child: _JogjaAssetImage(
                                                assetPath:
                                                    stop.destination.assetPath,
                                                fallbackLabel:
                                                    stop.destination.name,
                                                cacheWidth: 160,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  stop.destination.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 14,
                                                  ),
                                                ),
                                                Text(
                                                  stop.destination.address,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall,
                                                ),
                                              ],
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: s.t('open_single_stop'),
                                            icon: const Icon(
                                              Icons.near_me_outlined,
                                              size: 20,
                                            ),
                                            onPressed: () => _launchUri(
                                              context,
                                              Uri.parse(
                                                'https://www.google.com/maps/search/?api=1&query=${stop.destination.latitude},${stop.destination.longitude}',
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: s.t('delete_plan_tooltip'),
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.redAccent,
                                              size: 20,
                                            ),
                                            onPressed: () => widget.state
                                                .removePlan(stop.plan),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (!isLast) const SizedBox(height: 6),
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// PROFIL DAN PENGATURAN (NAMA + PREVIEW FOTO + FOTO GALERI / SELFIE)
// ============================================================================

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.state});

  final JogjisState state;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _pickingPhoto = false;

  Future<void> _pickPhoto(ImageSource source) async {
    final s = widget.state.strings;
    if (_pickingPhoto) return;
    setState(() => _pickingPhoto = true);

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        throw Exception('File gambar kosong.');
      }

      final appDir = await getApplicationDocumentsDirectory();
      final ext = picked.name.split('.').last.toLowerCase();
      final safeExt =
          (ext == 'png' || ext == 'jpg' || ext == 'jpeg' || ext == 'webp')
              ? ext
              : 'jpg';
      final targetPath =
          '${appDir.path}/jogjis_avatar_${DateTime.now().millisecondsSinceEpoch}.$safeExt';
      final targetFile = File(targetPath);
      await targetFile.writeAsBytes(bytes, flush: true);

      final prevPath = widget.state.profilePhotoPath;
      if (prevPath != null && prevPath != targetPath) {
        final prevFile = File(prevPath);
        try {
          await FileImage(prevFile).evict();
        } catch (_) {}
        if (prevFile.existsSync()) {
          try {
            await prevFile.delete();
          } catch (_) {}
        }
      }

      await widget.state.setProfilePhotoPath(targetPath, bytes: bytes);
    } catch (e, st) {
      debugPrint('ERROR FOTO: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${s.t('photo_error')} ($e)')),
        );
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  void _showPhotoSheet() {
    final s = widget.state.strings;
    final hasPhoto = widget.state.profilePhotoBytes != null &&
        widget.state.profilePhotoBytes!.isNotEmpty;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(s.t('pick_gallery')),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_front_outlined),
              title: Text(s.t('pick_camera')),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.camera);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading:
                    const Icon(Icons.delete_outline, color: Colors.redAccent),
                title: Text(
                  s.t('remove_photo'),
                  style: const TextStyle(color: Colors.redAccent),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  final path = widget.state.profilePhotoPath;
                  await widget.state.setProfilePhotoPath(null, bytes: null);
                  if (path != null) {
                    final f = File(path);
                    try {
                      await FileImage(f).evict();
                    } catch (_) {}
                    if (f.existsSync()) {
                      try {
                        await f.delete();
                      } catch (_) {}
                    }
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showPhotoPreview() {
    final bytes = widget.state.profilePhotoBytes;
    final hasBytes = bytes != null && bytes.isNotEmpty;

    if (!hasBytes) {
      _showPhotoSheet();
      return;
    }

    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 3.5,
                child: Image.memory(
                  bytes,
                  key: ValueKey(widget.state.profilePhotoPath ?? 'preview'),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
            Positioned(
              bottom: 12,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primaryGreen,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _showPhotoSheet();
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(widget.state.strings.t('change_photo')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNameDialog() {
    final s = widget.state.strings;
    final ctrl = TextEditingController(text: widget.state.profileName);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('edit_name')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(hintText: s.t('name_hint')),
          onSubmitted: (val) async {
            await widget.state.setProfileName(val);
            if (ctx.mounted) Navigator.pop(ctx);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('cancel')),
          ),
          FilledButton(
            onPressed: () async {
              await widget.state.setProfileName(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final s = widget.state.strings;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(s.t('choose_language')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: AppLanguage.values.map((lang) {
              final selected = widget.state.language == lang;
              return ListTile(
                leading: const Icon(Icons.language),
                title: Text(lang.label),
                trailing: selected
                    ? Icon(
                        Icons.check_circle,
                        color: Theme.of(ctx).colorScheme.primary,
                      )
                    : null,
                onTap: () async {
                  await widget.state.setLanguage(lang);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state.strings;
    final displayName = widget.state.profileName.isNotEmpty
        ? widget.state.profileName
        : s.t('profile_role');

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            s.t('profile_title'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _pickingPhoto ? null : _showPhotoPreview,
                  child: _buildProfileAvatar(widget.state, radius: 44),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Material(
                    color: AppTheme.primaryGreen,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _pickingPhoto ? null : _showPhotoSheet,
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: _pickingPhoto
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.camera_alt_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              IconButton(
                tooltip: s.t('edit_name'),
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: _showEditNameDialog,
              ),
            ],
          ),
          Text(
            s.t('profile_desc'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          Card(
            child: ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(s.t('edit_name')),
              subtitle: Text(displayName),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showEditNameDialog,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.portrait_outlined),
              title: Text(s.t('change_photo')),
              subtitle: Text(
                widget.state.profilePhotoBytes != null
                    ? s.t('pick_gallery')
                    : s.t('pick_camera'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showPhotoSheet,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(s.t('language')),
              subtitle: Text(widget.state.language.label),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLanguageDialog(context),
            ),
          ),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: Text(s.t('dark_mode')),
              subtitle: Text(s.t('dark_mode_sub')),
              value: widget.state.darkMode,
              onChanged: widget.state.setDarkMode,
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.favorite_outline),
              title: Text(s.t('saved_dest')),
              trailing: Text('${widget.state.favoriteIds.length}'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.route_outlined),
              title: Text(s.t('trip_plans_count')),
              trailing: Text('${widget.state.plans.length}'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(s.t('about_jogjis')),
              subtitle: Text(s.t('about_sub')),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: s.t('about_app_name'),
                applicationVersion: '1.0.0 Prototype',
                applicationLegalese: s.t('about_legal'),
              ),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => WelcomeScreen(state: widget.state),
                ),
              );
            },
            icon: const Icon(Icons.home_outlined),
            label: Text(s.t('back_to_welcome')),
          ),
          const SizedBox(height: 16),
          Text(
            s.t('profile_note'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// DETAIL DESTINASI
// ============================================================================

class DestinationDetailScreen extends StatelessWidget {
  const DestinationDetailScreen({
    super.key,
    required this.destination,
    required this.state,
  });

  final Destination destination;
  final JogjisState state;

  Future<void> _openMap(BuildContext context) async {
    final s = state.strings;
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${destination.latitude},${destination.longitude}',
    );
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('maps_error'))),
      );
    }
  }

  Future<void> _addPlan(BuildContext context) async {
    final s = state.strings;
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (selectedDate == null) return;
    await state.addPlan(destination.id, selectedDate);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('plan_added_snack'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    final lang = state.language;
    final isFav = state.isFavorite(destination.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 290,
            pinned: true,
            backgroundColor: AppTheme.primaryGreen,
            actions: [
              IconButton(
                onPressed: () => state.toggleFavorite(destination.id),
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.redAccent : null,
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                destination.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
              background: RepaintBoundary(
                child: _JogjaAssetImage(
                  assetPath: destination.assetPath,
                  fallbackLabel: destination.name,
                  cacheWidth: 1080,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  Row(
                    children: [
                      _InfoPill(
                        icon: Icons.category_outlined,
                        text: s.categoryLabel(destination.category),
                      ),
                      const SizedBox(width: 8),
                      _InfoPill(
                        icon: Icons.star_rounded,
                        text: destination.rating.toStringAsFixed(1),
                        color: Colors.amber.shade800,
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    s.t('about_dest'),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    destination.localizedDesc(lang),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.55,
                        ),
                  ),
                  const SizedBox(height: 22),
                  _DetailInfoRow(
                    icon: Icons.location_on_outlined,
                    title: s.t('address'),
                    value: destination.address,
                  ),
                  _DetailInfoRow(
                    icon: Icons.access_time,
                    title: s.t('hours'),
                    value: destination.localizedHours(lang),
                  ),
                  _DetailInfoRow(
                    icon: Icons.confirmation_num_outlined,
                    title: s.t('ticket'),
                    value: destination.localizedTicket(lang),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s.t('facilities'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: destination.facilities
                        .map((facility) =>
                            Chip(label: Text(s.facilityLabel(facility))))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _openMap(context),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(s.t('open_maps')),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () => _addPlan(context),
                    icon: const Icon(Icons.add_road),
                    label: Text(s.t('add_to_plan')),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    s.t('detail_note'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// KOMPONEN ASET GAMBAR & DAFTAR
// ============================================================================

class _JogjaAssetImage extends StatelessWidget {
  const _JogjaAssetImage({
    super.key,
    required this.assetPath,
    required this.fallbackLabel,
    this.cacheWidth,
  });

  final String assetPath;
  final String fallbackLabel;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
      gaplessPlayback: true,
      cacheWidth: cacheWidth,
      errorBuilder: (_, _, _) => Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF284843),
              Color(0xFF123B52),
            ],
          ),
        ),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.image_outlined, color: Colors.white70, size: 24),
            const SizedBox(height: 4),
            Text(
              fallbackLabel,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DestinationListTile extends StatelessWidget {
  const DestinationListTile({
    super.key,
    required this.destination,
    required this.state,
    this.onSetAnchor,
  });

  final Destination destination;
  final JogjisState state;
  final VoidCallback? onSetAnchor;

  @override
  Widget build(BuildContext context) {
    final s = state.strings;
    final favorite = state.isFavorite(destination.id);

    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () => _openDetail(context, destination, state),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: _JogjaAssetImage(
                    assetPath: destination.assetPath,
                    fallbackLabel: destination.name,
                    cacheWidth: 240,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      destination.localizedShortDesc(state.language),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                          size: 16,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          destination.rating.toStringAsFixed(1),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            s.categoryLabel(destination.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (onSetAnchor != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: s.t('online_anchor_label'),
                  onPressed: onSetAnchor,
                  icon: const Icon(Icons.radar_rounded, color: AppTheme.blue),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: favorite
                    ? s.t('remove_fav_tooltip')
                    : s.t('add_fav_tooltip'),
                onPressed: () => state.toggleFavorite(destination.id),
                icon: Icon(
                  favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? Colors.redAccent : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// KOMPONEN KECIL / UTILITAS TAMPILAN
// ============================================================================

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.actionText,
    required this.onAction,
  });

  final String title;
  final String actionText;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(actionText),
        ),
      ],
    );
  }
}

class _CategoryShortcut extends StatelessWidget {
  const _CategoryShortcut({
    required this.icon,
    required this.title,
    required this.bgColor,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 25),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 62,
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// FUNGSI NAVIGASI DAN FORMAT TANGGAL
// ============================================================================

void _openDetail(
  BuildContext context,
  Destination destination,
  JogjisState state,
) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DestinationDetailScreen(
        destination: destination,
        state: state,
      ),
    ),
  );
}

String _formatDate(DateTime date, AppLanguage lang) {
  const monthsId = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  const monthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final months = lang == AppLanguage.en ? monthsEn : monthsId;
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

// ============================================================================
// WORDMARK JOGJIS (IKON TUGU MENGGANTIKAN HURUF I)
// ============================================================================

class _JogjisWordmark extends StatelessWidget {
  const _JogjisWordmark({
    this.fontSize = 38,
    this.color = Colors.white,
    this.accentColor = AppTheme.orange,
  });

  final double fontSize;
  final Color color;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      color: color,
      letterSpacing: 1.5,
      height: 1.0,
    );

    final tuguHeight = fontSize * 0.78;
    final tuguWidth = fontSize * 0.34;
    final tuguOffsetY = -fontSize * 0.14;

    return Semantics(
      label: 'JOGJIS',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text('JOGJ', style: textStyle),
          Transform.translate(
            offset: Offset(0, tuguOffsetY),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: fontSize * 0.04),
              child: CustomPaint(
                size: Size(tuguWidth, tuguHeight),
                painter: _TuguJogjaPainter(
                  color: color,
                  accentColor: accentColor,
                ),
              ),
            ),
          ),
          Text('S', style: textStyle),
        ],
      ),
    );
  }
}

class _TuguJogjaPainter extends CustomPainter {
  const _TuguJogjaPainter({
    required this.color,
    required this.accentColor,
  });

  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    // Puncak runcing (aksen oranye)
    final spire = Path()
      ..moveTo(w * 0.50, 0)
      ..lineTo(w * 0.66, h * 0.25)
      ..lineTo(w * 0.34, h * 0.25)
      ..close();
    canvas.drawPath(spire, accentPaint);

    // Leher atas tugu
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.28, h * 0.25, w * 0.44, h * 0.08),
        Radius.circular(w * 0.04),
      ),
      bodyPaint,
    );

    // Badan tugu utama
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.33, w * 0.32, h * 0.34),
        Radius.circular(w * 0.04),
      ),
      bodyPaint,
    );

    // Sabuk oranye di tengah
    canvas.drawRect(
      Rect.fromLTWH(w * 0.34, h * 0.47, w * 0.32, h * 0.06),
      accentPaint,
    );

    // Undakan bawah
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.67, w * 0.64, h * 0.09),
        Radius.circular(w * 0.04),
      ),
      bodyPaint,
    );

    // Fondasi solid bawah
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.76, w * 0.84, h * 0.24),
        Radius.circular(w * 0.05),
      ),
      bodyPaint,
    );

    // Aksen pintu/relung oranye di tengah fondasi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.82, w * 0.32, h * 0.18),
        Radius.circular(w * 0.05),
      ),
      accentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TuguJogjaPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.accentColor != accentColor;
  }
}