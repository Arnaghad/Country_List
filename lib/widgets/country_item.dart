import 'package:flutter/material.dart';
import 'package:lab_1/models/country.dart';

class CountryItem extends StatelessWidget {
  final Country country;
  final bool isLargest;

  const CountryItem({
    super.key,
    required this.country,
    required this.isLargest,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: isLargest ? Colors.green.shade100 : null,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Text(
          country.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Столиця: ${country.capital}\nПлоща: ${country.getFormattedArea()}\nКонтинент: ${country.continent.displayName}',
        ),
        isThreeLine: true,
      ),
    );
  }
}