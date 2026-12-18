import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small local storage helper. Every change bumps [changes] so screens
/// that listen to it can rebuild.
class Store {
  static late SharedPreferences _p;
  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  static Future<void> _set(String key, String value) async {
    await _p.setString(key, value);
    changes.value++;
  }

  static bool get loggedIn => _p.getBool('logged_in') ?? false;
  static Future<void> setLoggedIn(bool v) async {
    await _p.setBool('logged_in', v);
    changes.value++;
  }

  static String get name => _p.getString('name') ?? 'Farmer';
  static Future<void> setName(String v) => _set('name', v);

  static String get mobile => _p.getString('mobile') ?? '';
  static Future<void> setMobile(String v) => _set('mobile', v);

  /// 'en', 'mr' or 'hi'
  static String get lang => _p.getString('lang') ?? 'en';
  static Future<void> setLang(String v) => _set('lang', v);

  static String get farmName => _p.getString('farm_name') ?? 'My Farm';
  static Future<void> setFarmName(String v) => _set('farm_name', v);

  static String get landArea => _p.getString('land_area') ?? 'Not set';
  static Future<void> setLandArea(String v) => _set('land_area', v);

  static String get location =>
      _p.getString('location') ?? 'Maharashtra, India';
  static Future<void> setLocation(String v) => _set('location', v);

  static String get weatherPlace => _p.getString('wx_place') ?? '';
  static double? get weatherLat => _p.getDouble('wx_lat');
  static double? get weatherLon => _p.getDouble('wx_lon');
  static bool get hasWeatherPlace => weatherLat != null && weatherLon != null;
  static Future<void> setWeatherPlace(
    String name,
    double lat,
    double lon,
  ) async {
    await _p.setString('wx_place', name);
    await _p.setDouble('wx_lat', lat);
    await _p.setDouble('wx_lon', lon);
    changes.value++;
  }

  static String get currentCrop => _p.getString('current_crop') ?? 'Not set';
  static Future<void> setCurrentCrop(String v) => _set('current_crop', v);
}
