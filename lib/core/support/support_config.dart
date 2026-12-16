import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:pilot/core/config/app_env.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Single source of truth for every support entry point (login Help, Support page, ride Help, Account).
class SupportConfig {
  const SupportConfig({
    required this.phone,
    required this.whatsApp,
    this.hoursEn = '',
    this.hoursTe = '',
  });

  /// `GET /public/support-config` → pilot-side fields only.
  factory SupportConfig.fromJson(Map<String, dynamic> json) {
    String s(String k) => (json[k] as String?)?.trim() ?? '';
    final phone = s('pilotSupportPhone');
    return SupportConfig(
      phone: phone,
      whatsApp: s('pilotSupportWhatsApp'),
      hoursEn: s('supportHoursEn'),
      hoursTe: s('supportHoursTe'),
    );
  }

  /// No compiled helpline: until the first successful fetch on a fresh install the call/WhatsApp buttons
  /// show "unavailable" instead of dialling a number that ops can't change.
  static const fallback = SupportConfig(phone: '', whatsApp: '');

  final String phone;
  final String whatsApp;
  final String hoursEn;
  final String hoursTe;

  /// WhatsApp number, falling back to the helpline when none is configured.
  String get whatsAppOrPhone => whatsApp.isEmpty ? phone : whatsApp;

  /// Hours for the active language; falls back to the other language when blank. Empty means "hide".
  String hoursFor(Locale locale) {
    final te = locale.languageCode == 'te';
    final primary = te ? hoursTe : hoursEn;
    return primary.isNotEmpty ? primary : (te ? hoursEn : hoursTe);
  }

  @override
  bool operator ==(Object other) =>
      other is SupportConfig &&
      other.phone == phone &&
      other.whatsApp == whatsApp &&
      other.hoursEn == hoursEn &&
      other.hoursTe == hoursTe;

  @override
  int get hashCode => Object.hash(phone, whatsApp, hoursEn, hoursTe);
}

/// Unauthenticated, short-timeout client (never sends the pilot's bearer token).
final supportDioProvider = Provider<Dio>(
  (ref) => Dio(
    BaseOptions(
      baseUrl: AppEnv.apiBaseUrl,
      connectTimeout: const Duration(seconds: 3),
      receiveTimeout: const Duration(seconds: 3),
      sendTimeout: const Duration(seconds: 3),
    ),
  ),
);

/// Overridden in main() with the preloaded instance so the cached config is available synchronously.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class SupportConfigRepository {
  SupportConfigRepository(this._dio);
  final Dio _dio;

  static const phoneKey = 'support_pilot_phone';
  static const whatsAppKey = 'support_pilot_whatsapp';
  static const hoursEnKey = 'support_hours_en';
  static const hoursTeKey = 'support_hours_te';

  Future<SupportConfig> fetch() async {
    final res = await _dio.get<Map<String, dynamic>>('/public/support-config');
    var body = res.data ?? const <String, dynamic>{};
    if (body['data'] is Map) body = (body['data'] as Map).cast<String, dynamic>();
    return SupportConfig.fromJson(body);
  }

  SupportConfig? readCache(SharedPreferences prefs) {
    final phone = prefs.getString(phoneKey);
    if (phone == null || phone.isEmpty) return null;
    return SupportConfig(
      phone: phone,
      whatsApp: prefs.getString(whatsAppKey) ?? '',
      hoursEn: prefs.getString(hoursEnKey) ?? '',
      hoursTe: prefs.getString(hoursTeKey) ?? '',
    );
  }

  Future<void> writeCache(SharedPreferences prefs, SupportConfig c) async {
    await prefs.setString(phoneKey, c.phone);
    await prefs.setString(whatsAppKey, c.whatsApp);
    await prefs.setString(hoursEnKey, c.hoursEn);
    await prefs.setString(hoursTeKey, c.hoursTe);
  }
}

final supportConfigRepositoryProvider = Provider<SupportConfigRepository>(
  (ref) => SupportConfigRepository(ref.watch(supportDioProvider)),
);

/// State is always a usable config: cache, else compiled fallback. [refresh] never throws.
class SupportConfigController extends StateNotifier<SupportConfig> {
  SupportConfigController(this._ref) : super(SupportConfig.fallback) {
    final prefs = _ref.read(sharedPreferencesProvider);
    if (prefs != null) {
      state = _repo.readCache(prefs) ?? SupportConfig.fallback;
    } else {
      _loadCache();
    }
  }

  final Ref _ref;
  SupportConfigRepository get _repo => _ref.read(supportConfigRepositoryProvider);
  var _fetched = false;

  Future<SharedPreferences?> _prefs() async {
    final injected = _ref.read(sharedPreferencesProvider);
    if (injected != null) return injected;
    try {
      return await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadCache() async {
    final prefs = await _prefs();
    if (prefs == null || !mounted || _fetched) return;
    final cached = _repo.readCache(prefs);
    if (cached != null) state = cached;
  }

  /// Background refresh; failures keep the current (cached or fallback) value silently.
  Future<void> refresh() async {
    try {
      final fresh = await _repo.fetch();
      _fetched = true;
      if (!mounted) return;
      state = fresh;
      final prefs = await _prefs();
      if (prefs != null) await _repo.writeCache(prefs, fresh);
    } catch (_) {
      // Offline / timeout / bad payload: keep what we have.
    }
  }
}

final supportConfigProvider =
    StateNotifierProvider<SupportConfigController, SupportConfig>(
      (ref) => SupportConfigController(ref),
    );
