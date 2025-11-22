enum Continent {
  europe('Європа'),
  asia('Азія'),
  africa('Африка'),
  america('Америка');

  final String displayName;
  const Continent(this.displayName);
}

class Country {
  final String name;
  final String capital;
  final double area;
  final Continent continent;

  Country({
    required this.name,
    required this.capital,
    required this.area,
    required this.continent,
  });

  String getFormattedArea() {
    if (area == area.roundToDouble()) {
      return '${area.toStringAsFixed(0)} км²';
    }
    return '${area.toStringAsFixed(2).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '')} км²';
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'capital': capital,
      'area': area,
      'continent': continent.name,
    };
  }

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      name: json['name'] as String,
      capital: json['capital'] as String,
      area: (json['area'] as num).toDouble(),
      continent: Continent.values.firstWhere(
            (c) => c.name == json['continent'],
        orElse: () => Continent.europe,
      ),
    );
  }
}