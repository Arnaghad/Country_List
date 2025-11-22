import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lab_1/models/country.dart';
import 'package:lab_1/providers/countries_provider.dart';
import 'package:lab_1/screens/countries_list_screen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  Color _getContinentColor(Continent continent) {
    switch (continent) {
      case Continent.europe:
        return Colors.blue.shade300;
      case Continent.asia:
        return Colors.orange.shade300;
      case Continent.africa:
        return Colors.green.shade300;
      case Continent.america:
        return Colors.red.shade300;
    }
  }

  IconData _getContinentIcon(Continent continent) {
    switch (continent) {
      case Continent.europe:
        return Icons.castle;
      case Continent.asia:
        return Icons.temple_buddhist;
      case Continent.africa:
        return Icons.pets;
      case Continent.america:
        return Icons.star;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countriesAsync = ref.watch(countriesProvider);

    return countriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Text('Помилка: $error'),
      ),
      data: (countries) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: Continent.values.length,
          itemBuilder: (context, index) {
            final continent = Continent.values[index];
            final continentCountries = countries
                .where((c) => c.continent == continent)
                .toList();
            final count = continentCountries.length;

            return InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CountriesListScreen(
                      continent: continent,
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getContinentColor(continent),
                        _getContinentColor(continent).withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getContinentIcon(continent),
                        size: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        continent.displayName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$count ${_getCountryWord(count)}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getCountryWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) {
      return 'країна';
    } else if (count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 10 || count % 100 >= 20)) {
      return 'країни';
    } else {
      return 'країн';
    }
  }
}