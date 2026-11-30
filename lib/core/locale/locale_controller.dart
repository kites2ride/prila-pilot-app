import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pilot/core/storage/secure_store.dart';

/// Languages offered at first launch. English and Telugu only.
const supportedLanguageCodes = ['en', 'te'];

const languageStoreKey = 'app_language';

/// The chosen app language, or null until the pilot picks one on first launch.
final localeProvider = StateNotifierProvider<LocaleController, Locale?>(
  (ref) => LocaleController(ref.watch(secureStoreProvider)),
);

class LocaleController extends StateNotifier<Locale?> {
  LocaleController(this._store) : super(null) {
    _load();
  }

  final SecureStore _store;

  Future<void> _load() async {
    final code = await _store.read(languageStoreKey);
    if (code != null && supportedLanguageCodes.contains(code)) state = Locale(code);
  }

  Future<void> choose(String code) async {
    if (!supportedLanguageCodes.contains(code)) return;
    state = Locale(code);
    await _store.write(languageStoreKey, code);
  }
}
