import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lab_1/models/country.dart';
import 'package:lab_1/providers/countries_provider.dart';
import 'package:lab_1/widgets/country_item.dart';
import 'package:lab_1/widgets/new_item.dart';


class CountriesListScreen extends ConsumerWidget {
  final Continent? continent;

  const CountriesListScreen({
    super.key,
    this.continent,
  });

  void _addCountry(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => NewItem(defaultContinent: continent),
    ).then((newCountry) {
      if (newCountry != null && newCountry is Country) {
        ref.read(countriesProvider.notifier).addCountry(newCountry);
      }
    });
  }

  void _editCountry(BuildContext context, WidgetRef ref, int index, List<Country> countries) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => NewItem(country: countries[index]),
    ).then((updatedCountry) {
      if (updatedCountry != null && updatedCountry is Country) {
        ref.read(countriesProvider.notifier).updateCountry(index, updatedCountry);
      }
    });
  }

  void _deleteCountry(BuildContext context, WidgetRef ref, int index, List<Country> countries) {
    final deletedCountry = countries[index];

    ref.read(countriesProvider.notifier).deleteCountry(index);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${deletedCountry.name} видалено'),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            ref.read(countriesProvider.notifier).restoreCountry(index, deletedCountry);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countriesAsync = ref.watch(countriesProvider);

    return Scaffold(
      appBar: continent != null
          ? AppBar(
        title: Text(continent!.displayName),
        centerTitle: true,
      )
          : null,
      body: countriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Помилка: $error')),
        data: (allCountries) {
          final countries = continent != null
              ? allCountries.where((c) => c.continent == continent).toList()
              : allCountries;

          final largestCountry = ref.read(countriesProvider.notifier).getLargestCountry();

          if (countries.isEmpty) {
            return Center(
              child: Text(
                continent != null
                    ? 'Немає країн у цій категорії\nНатисніть + щоб додати'
                    : 'Список країн порожній\nНатисніть + щоб додати',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            itemCount: countries.length,
            itemBuilder: (context, index) {
              final country = countries[index];
              final globalIndex = allCountries.indexOf(country);
              final isLargest = country == largestCountry;

              return Dismissible(
                key: ValueKey(country.name + globalIndex.toString()),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: const Icon(Icons.delete, color: Colors.white, size: 32),
                ),
                onDismissed: (direction) {
                  _deleteCountry(context, ref, globalIndex, allCountries);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: InkWell(
                    onTap: () => _editCountry(context, ref, globalIndex, allCountries),
                    borderRadius: BorderRadius.circular(10),
                    child: CountryItem(
                      country: country,
                      isLargest: isLargest,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addCountry(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }
}