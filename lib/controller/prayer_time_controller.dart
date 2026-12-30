// ignore_for_file: deprecated_member_use
// ignore_for_file: avoid_print, strict_top_level_inference

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nazar_e_alam/data/api/api_client.dart';
import 'package:nazar_e_alam/data/model/response/city_model.dart';
import 'package:nazar_e_alam/data/model/response/todays_prayer_time_model.dart';
import 'package:nazar_e_alam/util/app_constants.dart';

class PrayerTimeController extends GetxController implements GetxService {
  final ApiClient apiClient;

  PrayerTimeController({required this.apiClient});

  // local variable
  RxBool isprayerTimeLoading = true.obs;
  PrayerTimeModel? prayerTimeModel;

  // Prayer Time
  TextEditingController citySearchController = TextEditingController();
  final RxString search = ''.obs;

  RxString fajrStart = "--".obs;
  RxString sunriseStart = "--".obs;
  RxString dhuhrStart = "--".obs;
  RxString asrStart = "--".obs;
  RxString magribStart = "--".obs;
  RxString ishaStart = "--".obs;
  RxString currentWaktTime = "--".obs;
  RxString currentWaqtName = "--".obs;

  RxString currentAddress = '--'.obs;
  RxString currentAddressFull =
      '--'.obs; // "Nadiad, Gujarat" — what the UI shows
  RxString saveAddress = '--'.obs;

  /// True when the place comes from the internet address (or an old fix)
  /// because the phone's location cannot be used.
  RxBool isApproximate = false.obs;

  RxBool isPrayerTimes = false.obs;
  double? latitude;
  double? longitude;
  String? saveLocalStoreCity;
  static const Duration _locationCacheDuration = Duration(minutes: 30);

  static const String _locationLatKey = 'cached_location_lat';
  static const String _locationLonKey = 'cached_location_lon';
  static const String _locationTimeKey = 'cached_location_time';
  static const String _locationCityKey = 'cached_location_city';
  static const String _locationAddressKey = 'cached_location_address';

  bool _hasValidLocationCache(SharedPreferences prefs) {
    final timestamp = prefs.getInt(_locationTimeKey);
    final lat = prefs.getDouble(_locationLatKey);
    final lon = prefs.getDouble(_locationLonKey);

    if (timestamp == null || lat == null || lon == null) {
      return false;
    }

    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(timestamp),
    );

    return !age.isNegative && age < _locationCacheDuration;
  }

  Future<void> _saveLocationCache(
    SharedPreferences prefs,
    Position position,
  ) async {
    await prefs.setDouble(_locationLatKey, position.latitude);
    await prefs.setDouble(_locationLonKey, position.longitude);
    await prefs.setString(_locationCityKey, currentAddress.value);
    await prefs.setString(_locationAddressKey, currentAddressFull.value);
    await prefs.setInt(_locationTimeKey, DateTime.now().millisecondsSinceEpoch);

    latitude = position.latitude;
    longitude = position.longitude;
  }

  void _restoreLocationCache(SharedPreferences prefs) {
    latitude = prefs.getDouble(_locationLatKey);
    longitude = prefs.getDouble(_locationLonKey);

    currentAddress.value = prefs.getString(_locationCityKey) ?? '--';

    currentAddressFull.value = prefs.getString(_locationAddressKey) ?? '--';
  }

  Future<bool> resolveLocation({bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final permission = await Geolocator.checkPermission();
      final allowed =
          permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;

      if (allowed && await Geolocator.isLocationServiceEnabled()) {
        if (!forceRefresh && _hasValidLocationCache(prefs)) {
          _restoreLocationCache(prefs);
          isApproximate.value = false;
          return true;
        }

        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        ).timeout(const Duration(seconds: 15));
        latitude = position.latitude;
        longitude = position.longitude;

        final addresses = await geo.Geocoding().placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (addresses.isNotEmpty) _applyPlacemark(addresses.first);

        await _saveLocationCache(prefs, position);
        isApproximate.value = false;
        return true;
      }
    } catch (e) {
      debugPrint('Location resolution failed: $e');
    }

    if (await _resolveByIp()) return true;

    // No internet either: fall back to the last place the phone reported.
    if (prefs.getDouble(_locationLatKey) != null) {
      _restoreLocationCache(prefs);
      isApproximate.value = true;
      return true;
    }
    return false;
  }

  /// City level location from the server.
  Future<bool> _resolveByIp() async {
    try {
      final response = await apiClient.getData(
        Endpoints.GET_LOCATION,
        cacheDuration: const Duration(minutes: 10),
        offlineFallback: true,
      );
      dynamic body = response.body;
      if (body is Map && body['data'] is Map) body = body['data'];
      if (response.statusCode != 200 || body is! Map) return false;

      final city = body['city']?.toString().trim() ?? '';
      final state = body['state']?.toString().trim() ?? '';
      var lat = (body['lat'] as num?)?.toDouble();
      var lon = (body['lon'] as num?)?.toDouble();
      if (lat == null || lon == null) {
        final found = await _coordinatesOf(
          [city, state, body['country']?.toString() ?? '']
              .where((s) => s.isNotEmpty)
              .join(', '),
        );
        if (found == null) return false;
        (lat, lon) = found;
      }

      latitude = lat;
      longitude = lon;
      currentAddress.value = city.isEmpty ? '--' : city;
      currentAddressFull.value = [
        city,
        state,
      ].where((s) => s.isNotEmpty).join(', ');
      isApproximate.value = true;
      return true;
    } catch (e) {
      debugPrint('Approximate location failed: $e');
      return false;
    }
  }

  Future<(double, double)?> _coordinatesOf(String place) async {
    if (place.isEmpty) return null;
    try {
      final found = await geo.Geocoding().locationFromAddress(place);
      if (found.isEmpty) return null;
      return (found.first.latitude, found.first.longitude);
    } catch (e) {
      debugPrint('Could not find "$place": $e');
      return null;
    }
  }

  /// Asks for permission once, then loads times for wherever we can tell the
  /// phone is. Never opens the phone's settings by itself.
  Future<void> getLocation() async {
    try {
      if (await Geolocator.checkPermission() == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
    } catch (e) {
      debugPrint('Location permission: $e');
    }
    await _reload();
  }

  /// The "turn on location" button.
  Future<void> turnOnLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      // Times reload when the app comes back to the front.
      await Geolocator.openLocationSettings();
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      await openAppSettings();
      return;
    }
    await _reload(force: true);
  }

  Future<void> _reload({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final manual = prefs.getBool(AppConstants.isPrayerTme) ?? false;
    isPrayerTimes.value = manual;
    await fetchPrayerTime(
      reload: force,
      isManualPrayerTme: manual,
      manualCity: prefs.getString(AppConstants.saveCityName),
    );
  }

  // Calculation Methods
  final List<Map<String, String>> _calculationMethod = [
    {'id': '0', 'value': 'JAFARI'},
    {'id': '1', 'value': 'KARACHI'},
    {'id': '2', 'value': 'ISNA'},
    {'id': '3', 'value': 'MWL'},
    {'id': '4', 'value': 'MAKKAH'},
    {'id': '5', 'value': 'EGYPT'},
    {'id': '7', 'value': 'TEHRAN'},
    {'id': '8', 'value': 'GULF'},
    {'id': '9', 'value': 'KUWAIT'},
    {'id': '10', 'value': 'QATAR'},
    {'id': '11', 'value': 'SINGAPORE'},
    {'id': '12', 'value': 'FRANCE'},
    {'id': '13', 'value': 'TURKEY'},
    {'id': '14', 'value': 'RUSSIA'},
    {'id': '15', 'value': 'MOONSIGHTING'},
    {'id': '16', 'value': 'DUBAI'},
    {'id': '17', 'value': 'JAKIM'},
    {'id': '18', 'value': 'TUNISIA'},
    {'id': '19', 'value': 'ALGERIA'},
    {'id': '20', 'value': 'KEMENAG'},
    {'id': '21', 'value': 'MOROCCO'},
    {'id': '22', 'value': 'PORTUGAL'},
    {'id': '23', 'value': 'JORDAN'},
  ];

  List<Map<String, String>> get calculationMethod => _calculationMethod;
  String? _selectedCalculationMethod;
  String? get selectedCalculationMethod => _selectedCalculationMethod;

  // Madhab List
  final List<Map<String, String>> _prayerMadhabList = [
    {'id': 'STANDARD', 'value': 'STANDARD'},
    {'id': 'HANAFI', 'value': 'HANAFI'},
  ];

  List<Map<String, String>> get prayerMadhabList => _prayerMadhabList;

  String? _selectedPrayerMadhab;
  String? get selectedPrayerMadhab => _selectedPrayerMadhab;

  /// Load the settings from local storage or set default values.

  /// Set a new calculation method and save it in local storage.
  Future<void> setSelectedCalculationMethod(String? value) async {
    if (value != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedCalculationMethod', value);
      _selectedCalculationMethod = value;
      update();
    }
  }

  /// Set a new prayer Madhab and save it in local storage.
  Future<void> setSelectedPrayerMadhab(String? value) async {
    if (value != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('selectedPrayerMadhab', value);
      _selectedPrayerMadhab = value;
      update();
    }
  }

  var isManualPrayerTime = false.obs;
  bool _isFetchingPrayerTime = false;

  // get dua list form here
  Future<void> fetchPrayerTime({
    bool reload = false,
    bool isManualPrayerTme = false,
    String? manualCity,
  }) async {
    if (_isFetchingPrayerTime) {
      debugPrint("Prayer time request already running, skipping...");
      return;
    }

    _isFetchingPrayerTime = true;

    try {

      // Store the prayer time type
      isManualPrayerTime.value = isManualPrayerTme;

      SharedPreferences prefs = await SharedPreferences.getInstance();

      // Save the prayer time type to SharedPreferences

      saveLocalStoreCity = prefs.getString(AppConstants.saveCityName);
      saveAddress.value = prefs.getString(AppConstants.saveCityName) ?? "";
      DateTime currentDate = DateTime.now();
      String formattedDate = DateFormat('yyyy-MM-dd').format(currentDate);

      var resolved = false;
      final picked = prefs.getString(AppConstants.saveCityName) ?? '';
      if (isManualPrayerTme && picked.isNotEmpty) {
        final found = await _coordinatesOf('$picked, India') ??
            await _coordinatesOf(picked);
        if (found != null) {
          latitude = found.$1;
          longitude = found.$2;
          currentAddress.value = picked;
          currentAddressFull.value = picked;
          isApproximate.value = false;
          resolved = true;
        }
      }
      if (!resolved) resolved = await resolveLocation(forceRefresh: reload);

      if (!resolved || latitude == null || longitude == null) {
        debugPrint('Prayer time: Location unavailable');
        return;
      }
      final lat = latitude!.toStringAsFixed(4);
      final lng = longitude!.toStringAsFixed(4);
      final response = await apiClient.getData(
        Endpoints.TODAYS_PRAYER_TIME,
        query: {'date': formattedDate, 'lat': lat, 'lon': lng},
        cacheDuration: const Duration(minutes: 30),
        forceRefresh: reload,
        offlineFallback: true,
      );
      update();
      if (response.statusCode == 200) {
        prayerTimeModel = PrayerTimeModel.fromJson(response.body);
        // current wakt and time show
        prayerNameAndTimes();
      }
    } catch (e) {
      debugPrint("Error fetching data: $e");
    } finally {
      _isFetchingPrayerTime = false;
      isprayerTimeLoading(false);
      update();
    }
  }

  // Get Prayer Owakt Function
  prayerNameAndTimes() {
    String currentTime = DateFormat.Hms().format(DateTime.now());
    // print("currentTime========> $currentTime");
    //18:15:56
    var finalCurrentTime = DateTime.parse('2000-01-01 $currentTime');
    var apiwaktTime = prayerTimeModel!.data!;
    if (finalCurrentTime.isBefore(
      DateTime.parse('2000-01-01 ${apiwaktTime.fajrStart}:00'),
    )) {
      currentWaqtName.value = "fajr".tr;
      currentWaktTime.value = apiwaktTime.fajrStart.toString();
    } else if (finalCurrentTime.isBefore(
      DateTime.parse('2000-01-01 ${apiwaktTime.sunrise}:00'),
    )) {
      currentWaqtName.value = "sunrise".tr;
      currentWaktTime.value = apiwaktTime.sunrise.toString();
    } else if (finalCurrentTime.isBefore(
      DateTime.parse('2000-01-01 ${apiwaktTime.zuhrStart}:00'),
    )) {
      currentWaqtName.value = DateTime.now().weekday == DateTime.friday
          ? "jumuah".tr
          : "dhuhr".tr;
      currentWaktTime.value = apiwaktTime.zuhrStart.toString();
    } else if (finalCurrentTime.isBefore(
      DateTime.parse('2000-01-01 ${apiwaktTime.asrStart}:00'),
    )) {
      currentWaqtName.value = "asr".tr;
      currentWaktTime.value = apiwaktTime.asrStart.toString();
    } else if (finalCurrentTime.isBefore(
      DateTime.parse('2000-01-01 ${apiwaktTime.maghribStart}:00'),
    )) {
      currentWaqtName.value = "magrib".tr;
      currentWaktTime.value = apiwaktTime.maghribStart.toString();
    } else if (finalCurrentTime.isBefore(
      DateTime.parse('2000-01-01 ${apiwaktTime.ishaStart}:00'),
    )) {
      currentWaqtName.value = "isha".tr;
      currentWaktTime.value = apiwaktTime.ishaStart.toString();
    } else if (finalCurrentTime.isAfter(
      DateTime.parse('2000-01-01 ${apiwaktTime.fajrStart}:00'),
    )) {
      currentWaqtName.value = "fajr".tr;
      currentWaktTime.value = apiwaktTime.fajrStart.toString();
    }
  }

  RxBool isCityListLoading = false.obs;
  CityesModel? cityModelData;

  Future<void> cityCategoryListData() async {
    try {
      update();
      final response = await apiClient.getData(Endpoints.PRAYER_CITIES);

      if (response.statusCode == 200) {
        cityModelData = CityesModel.fromJson(response.body);
      }
      isCityListLoading(true);
    } catch (e) {
      debugPrint("Error fetching data: $e");
    } finally {
      isCityListLoading(false);
      update();
    }
  }

  // 12 or 24 hour format

  RxBool is24HourFormat = false.obs;

  Future<void> loadSwitchValue() async {
    final prefs = await SharedPreferences.getInstance();
    is24HourFormat.value = prefs.getBool('is24HrFormat') ?? false;
  }

  Future<void> updateSwitchValue(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is24HrFormat', value);
    is24HourFormat.value = value;
  }

  String? _firstNonEmpty(List<String?> candidates) {
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty) return c.trim();
    }
    return null;
  }

  void _applyPlacemark(geo.Placemark p) {
    final city = _firstNonEmpty([
      p.locality,
      p.subLocality,
      p.subAdministrativeArea,
    ]);

    final state = _firstNonEmpty([p.administrativeArea]);

    currentAddress.value = city ?? state ?? '--';

    final fullParts =
        [
              p.subLocality,
              p.locality,
              p.subAdministrativeArea,
              p.administrativeArea,
            ]
            .whereType<String>()
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList();

    currentAddressFull.value = fullParts.isEmpty ? '--' : fullParts.join(', ');
  }
}
