// presentation/cubit/language_cubit.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageCubit extends Cubit<Locale> {
  // 🔥 Default Tamil
  LanguageCubit() : super(const Locale('ta')) {
    _loadSavedLanguage();
  }

  static const String _key = 'isTamil';

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    // 🔥 Default true (Tamil) if not set
    final isTamil = prefs.getBool(_key) ?? true;

    emit(Locale(isTamil ? 'ta' : 'en'));
  }

  Future<void> changeLanguage(bool useTamil) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, useTamil);
    emit(Locale(useTamil ? 'ta' : 'en'));
  }
}