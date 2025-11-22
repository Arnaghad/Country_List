import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lab_1/models/country.dart';

class NewItem extends StatefulWidget {
  final Country? country;
  final Continent? defaultContinent;

  const NewItem({
    super.key,
    this.country,
    this.defaultContinent,
  });

  @override
  State<NewItem> createState() => _NewItemState();
}

class _NewItemState extends State<NewItem> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _areaController = TextEditingController();
  final _capitalController = TextEditingController();
  Continent? _selectedContinent;

  @override
  void initState() {
    super.initState();

    if (widget.country != null) {
      _nameController.text = widget.country!.name;
      _capitalController.text = widget.country!.capital;
      final area = widget.country!.area;
      _areaController.text = area == area.roundToDouble()
          ? area.toStringAsFixed(0)
          : area.toStringAsFixed(2).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
      _selectedContinent = widget.country!.continent;
    } else {
      _selectedContinent = widget.defaultContinent ?? Continent.europe;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _capitalController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  String _normalizeAreaText(String text) {
    return text.replaceAll(' ', '').replaceAll(',', '.').trim();
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final areaText = _normalizeAreaText(_areaController.text);

      final newCountry = Country(
        name: _nameController.text.trim(),
        capital: _capitalController.text.trim(),
        area: double.parse(areaText),
        continent: _selectedContinent!,
      );

      Navigator.of(context).pop(newCountry);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.country != null ? 'Редагувати країну' : 'Додати країну',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Назва країни',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введіть назву країни';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _capitalController,
                decoration: const InputDecoration(
                  labelText: 'Столиця',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введіть назву столиці';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Площа (км²)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.map),
                  helperText: 'Можна вводити через кому або крапку',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
                ],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введіть площу';
                  }
                  final areaText = _normalizeAreaText(value);
                  final area = double.tryParse(areaText);
                  if (area == null || area <= 0) {
                    return 'Введіть коректну площу';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<Continent>(
                initialValue: _selectedContinent,
                decoration: const InputDecoration(
                  labelText: 'Континент',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.public),
                ),
                items: Continent.values.map((continent) {
                  return DropdownMenuItem(
                    value: continent,
                    child: Text(continent.displayName),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedContinent = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Оберіть континент';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Скасувати'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _saveItem,
                    child: Text(widget.country != null ? 'Зберегти' : 'Додати'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}