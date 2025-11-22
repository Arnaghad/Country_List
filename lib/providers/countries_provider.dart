import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lab_1/models/country.dart';

class CountriesNotifier extends StateNotifier<AsyncValue<List<Country>>> {
  CountriesNotifier() : super(const AsyncValue.loading()) {
    loadCountries();
  }

  final List<Country> _defaultCountries = [
    Country(name: 'Україна', capital: 'Київ', area: 603628, continent: Continent.europe),
    Country(name: 'Франція', capital: 'Париж', area: 551695, continent: Continent.europe),
    Country(name: 'Іспанія', capital: 'Мадрид', area: 498800, continent: Continent.europe),
    Country(name: 'Німеччина', capital: 'Берлін', area: 357592, continent: Continent.europe),
    Country(name: 'Польща', capital: 'Варшава', area: 312696, continent: Continent.europe),
    Country(name: 'Італія', capital: 'Рим', area: 301339, continent: Continent.europe),
    Country(name: 'Велика Британія', capital: 'Лондон', area: 242495, continent: Continent.europe),
    Country(name: 'Чехія', capital: 'Прага', area: 78866, continent: Continent.europe),
    Country(name: 'Китай', capital: 'Пекін', area: 9596961, continent: Continent.asia),
    Country(name: 'Індія', capital: 'Нью-Делі', area: 3287263, continent: Continent.asia),
    Country(name: 'Японія', capital: 'Токіо', area: 377975, continent: Continent.asia),
    Country(name: 'Алжир', capital: 'Алжир', area: 2381741, continent: Continent.africa),
    Country(name: 'Єгипет', capital: 'Каїр', area: 1002450, continent: Continent.africa),
    Country(name: 'США', capital: 'Вашингтон', area: 9833520, continent: Continent.america),
    Country(name: 'Канада', capital: 'Оттава', area: 9984670, continent: Continent.america),
    Country(name: 'Бразилія', capital: 'Бразиліа', area: 8515767, continent: Continent.america),
  ];

  Future<void> loadCountries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final countriesJson = prefs.getString('countries');

      if (countriesJson != null) {
        final List<dynamic> decoded = jsonDecode(countriesJson);
        final countries = decoded.map((json) => Country.fromJson(json)).toList();
        _sortCountries(countries);
        state = AsyncValue.data(countries);
      } else {
        final countries = List<Country>.from(_defaultCountries);
        _sortCountries(countries);
        state = AsyncValue.data(countries);
        await _saveCountries(countries);
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> _saveCountries(List<Country> countries) async {
    final prefs = await SharedPreferences.getInstance();
    final countriesJson = jsonEncode(
      countries.map((country) => country.toJson()).toList(),
    );
    await prefs.setString('countries', countriesJson);
  }

  void _sortCountries(List<Country> countries) {
    countries.sort((a, b) => b.area.compareTo(a.area));
  }

  Future<void> addCountry(Country country) async {
    final currentState = state.value;
    if (currentState == null) return;

    final updatedCountries = [...currentState, country];
    _sortCountries(updatedCountries);
    state = AsyncValue.data(updatedCountries);
    await _saveCountries(updatedCountries);
  }

  Future<void> updateCountry(int index, Country country) async {
    final currentState = state.value;
    if (currentState == null) return;

    final updatedCountries = [...currentState];
    updatedCountries[index] = country;
    _sortCountries(updatedCountries);
    state = AsyncValue.data(updatedCountries);
    await _saveCountries(updatedCountries);
  }

  Future<void> deleteCountry(int index) async {
    final currentState = state.value;
    if (currentState == null) return;

    final updatedCountries = [...currentState];
    updatedCountries.removeAt(index);
    state = AsyncValue.data(updatedCountries);
    await _saveCountries(updatedCountries);
  }

  Future<void> restoreCountry(int index, Country country) async {
    final currentState = state.value;
    if (currentState == null) return;

    final updatedCountries = [...currentState];
    updatedCountries.insert(index, country);
    state = AsyncValue.data(updatedCountries);
    await _saveCountries(updatedCountries);
  }

  Country? getLargestCountry() {
    final currentState = state.value;
    if (currentState == null || currentState.isEmpty) return null;
    return currentState.reduce((curr, next) => curr.area > next.area ? curr : next);
  }

  List<Country> getCountriesByContinent(Continent continent) {
    final currentState = state.value;
    if (currentState == null) return [];
    return currentState.where((c) => c.continent == continent).toList();
  }
}

final countriesProvider = StateNotifierProvider<CountriesNotifier, AsyncValue<List<Country>>>((ref) {
  return CountriesNotifier();
});