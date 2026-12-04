import '../models/calculator_models.dart';

class UnitOption {
  const UnitOption({
    required this.code,
    required this.label,
    required this.toBase,
    this.symbol,
    this.flag,
  });

  final String code;
  final String label;
  final double toBase;
  final String? symbol;
  final String? flag;
}

class ConverterMeta {
  const ConverterMeta({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.voiceHint,
    required this.accent,
  });

  final ConverterId id;
  final String title;
  final String subtitle;
  final String voiceHint;
  final ChipTone accent;
}

class BmiResult {
  const BmiResult({
    required this.bmi,
    required this.category,
    required this.tone,
    required this.minIdealKg,
    required this.maxIdealKg,
  });

  final double bmi;
  final String category;
  final ChipTone tone;
  final double minIdealKg;
  final double maxIdealKg;
}

class AgeResult {
  const AgeResult({
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.nextBirthdayDays,
  });

  final int years;
  final int months;
  final int days;
  final int totalDays;
  final int nextBirthdayDays;
}

class Converters {
  const Converters._();

  static const List<UnitOption> currencyUnits = [
    UnitOption(code: 'USD', label: 'US Dollar', symbol: r'$', flag: '🇺🇸', toBase: 1),
    UnitOption(code: 'EUR', label: 'Euro', symbol: '€', flag: '🇪🇺', toBase: 1 / 0.9213),
    UnitOption(code: 'INR', label: 'Indian Rupee', symbol: '₹', flag: '🇮🇳', toBase: 1 / 84.5),
    UnitOption(code: 'GBP', label: 'British Pound', symbol: '£', flag: '🇬🇧', toBase: 1 / 0.788),
    UnitOption(code: 'JPY', label: 'Japanese Yen', symbol: '¥', flag: '🇯🇵', toBase: 1 / 150.2),
    UnitOption(code: 'AED', label: 'UAE Dirham', symbol: 'د.إ', flag: '🇦🇪', toBase: 1 / 3.6725),
    UnitOption(code: 'CAD', label: 'Canadian Dollar', symbol: r'C$', flag: '🇨🇦', toBase: 1 / 1.402),
    UnitOption(code: 'AUD', label: 'Australian Dollar', symbol: r'A$', flag: '🇦🇺', toBase: 1 / 1.535),
    UnitOption(code: 'CHF', label: 'Swiss Franc', symbol: 'Fr', flag: '🇨🇭', toBase: 1 / 0.882),
    UnitOption(code: 'SGD', label: 'Singapore Dollar', symbol: r'S$', flag: '🇸🇬', toBase: 1 / 1.341),
  ];

  static const List<UnitOption> lengthUnits = [
    UnitOption(code: 'ft', label: 'Feet', symbol: 'ft', toBase: 30.48),
    UnitOption(code: 'cm', label: 'Centimeters', symbol: 'cm', toBase: 1),
    UnitOption(code: 'in', label: 'Inches', symbol: 'in', toBase: 2.54),
    UnitOption(code: 'm', label: 'Meters', symbol: 'm', toBase: 100),
    UnitOption(code: 'km', label: 'Kilometers', symbol: 'km', toBase: 100000),
    UnitOption(code: 'mi', label: 'Miles', symbol: 'mi', toBase: 160934.4),
    UnitOption(code: 'yd', label: 'Yards', symbol: 'yd', toBase: 91.44),
    UnitOption(code: 'mm', label: 'Millimeters', symbol: 'mm', toBase: 0.1),
  ];

  static const List<UnitOption> areaUnits = [
    UnitOption(code: 'sqft', label: 'Square Feet', symbol: 'ft²', toBase: 0.09290304),
    UnitOption(code: 'sqm', label: 'Square Meters', symbol: 'm²', toBase: 1),
    UnitOption(code: 'acre', label: 'Acres', symbol: 'ac', toBase: 4046.8564224),
    UnitOption(code: 'hectare', label: 'Hectares', symbol: 'ha', toBase: 10000),
    UnitOption(code: 'sqkm', label: 'Square Km', symbol: 'km²', toBase: 1000000),
    UnitOption(code: 'sqmi', label: 'Square Miles', symbol: 'mi²', toBase: 2589988.11),
    UnitOption(code: 'sqcm', label: 'Square Cm', symbol: 'cm²', toBase: 0.0001),
    UnitOption(code: 'sqin', label: 'Square Inches', symbol: 'in²', toBase: 0.00064516),
  ];

  static const List<UnitOption> dataUnits = [
    UnitOption(code: 'MB', label: 'Megabytes', symbol: 'MB', toBase: 1024 * 1024),
    UnitOption(code: 'GB', label: 'Gigabytes', symbol: 'GB', toBase: 1024 * 1024 * 1024),
    UnitOption(code: 'TB', label: 'Terabytes', symbol: 'TB', toBase: 1024 * 1024 * 1024 * 1024),
    UnitOption(code: 'KB', label: 'Kilobytes', symbol: 'KB', toBase: 1024),
    UnitOption(code: 'B', label: 'Bytes', symbol: 'B', toBase: 1),
    UnitOption(code: 'PB', label: 'Petabytes', symbol: 'PB', toBase: 1024 * 1024 * 1024 * 1024 * 1024),
    UnitOption(code: 'bit', label: 'Bits', symbol: 'bit', toBase: 0.125),
  ];

  static const List<UnitOption> weightUnits = [
    UnitOption(code: 'kg', label: 'Kilograms', symbol: 'kg', toBase: 1000),
    UnitOption(code: 'lb', label: 'Pounds', symbol: 'lb', toBase: 453.59237),
    UnitOption(code: 'g', label: 'Grams', symbol: 'g', toBase: 1),
    UnitOption(code: 'oz', label: 'Ounces', symbol: 'oz', toBase: 28.349523125),
    UnitOption(code: 't', label: 'Metric Tons', symbol: 't', toBase: 1000000),
  ];

  static const List<UnitOption> tempUnits = [
    UnitOption(code: 'C', label: 'Celsius', symbol: '°C', toBase: 1),
    UnitOption(code: 'F', label: 'Fahrenheit', symbol: '°F', toBase: 1),
    UnitOption(code: 'K', label: 'Kelvin', symbol: 'K', toBase: 1),
  ];

  static const List<ConverterMeta> catalog = [
    ConverterMeta(
      id: ConverterId.length,
      title: 'Length',
      subtitle: 'Feet to cm, in, m, km, mi',
      voiceHint: 'Convert 5 feet 8 inches to cm',
      accent: ChipTone.sky,
    ),
    ConverterMeta(
      id: ConverterId.currency,
      title: 'Currency',
      subtitle: 'USD, EUR, INR, GBP + tax',
      voiceHint: 'Convert 150 USD to Euros and add 10%',
      accent: ChipTone.apricot,
    ),
    ConverterMeta(
      id: ConverterId.bmi,
      title: 'BMI',
      subtitle: 'Body Mass & healthy range',
      voiceHint: 'BMI for 70 kg and 175 cm',
      accent: ChipTone.mint,
    ),
    ConverterMeta(
      id: ConverterId.age,
      title: 'Age',
      subtitle: 'Exact years, months & days',
      voiceHint: 'Age born 15 August 1998',
      accent: ChipTone.periwinkle,
    ),
    ConverterMeta(
      id: ConverterId.area,
      title: 'Area',
      subtitle: 'Sq ft, sq m, acres, hectares',
      voiceHint: '1,200 sq ft to square meters',
      accent: ChipTone.mint,
    ),
    ConverterMeta(
      id: ConverterId.data,
      title: 'Data',
      subtitle: 'KB, MB, GB, TB, PB',
      voiceHint: '512 MB to GB',
      accent: ChipTone.sky,
    ),
    ConverterMeta(
      id: ConverterId.discount,
      title: 'Discount',
      subtitle: 'Sale price, savings & tax',
      voiceHint: '25% discount on 2,400',
      accent: ChipTone.apricot,
    ),
    ConverterMeta(
      id: ConverterId.weight,
      title: 'Weight',
      subtitle: 'kg, lb, grams, ounces',
      voiceHint: '165 pounds to kilograms',
      accent: ChipTone.periwinkle,
    ),
    ConverterMeta(
      id: ConverterId.temperature,
      title: 'Temp',
      subtitle: 'Celsius, Fahrenheit, Kelvin',
      voiceHint: '98.6 Fahrenheit to Celsius',
      accent: ChipTone.sky,
    ),
  ];

  static List<UnitOption>? unitsFor(ConverterId id) {
    switch (id) {
      case ConverterId.currency:
        return currencyUnits;
      case ConverterId.length:
        return lengthUnits;
      case ConverterId.area:
        return areaUnits;
      case ConverterId.data:
        return dataUnits;
      case ConverterId.weight:
        return weightUnits;
      case ConverterId.temperature:
        return tempUnits;
      case ConverterId.bmi:
      case ConverterId.age:
      case ConverterId.discount:
        return null;
    }
  }

  static UnitOption? findUnit(List<UnitOption> units, String code) {
    for (final unit in units) {
      if (unit.code.toLowerCase() == code.toLowerCase()) return unit;
    }
    return null;
  }

  static double convertLinear(
    double amount,
    String fromCode,
    String toCode,
    List<UnitOption> units,
  ) {
    final from = findUnit(units, fromCode);
    final to = findUnit(units, toCode);
    if (from == null || to == null) return amount;
    final inBase = amount * from.toBase;
    return inBase / to.toBase;
  }

  static double convertTemperature(double amount, String fromCode, String toCode) {
    final f = fromCode.toUpperCase();
    final t = toCode.toUpperCase();
    if (f == t) return amount;
    var celsius = amount;
    if (f == 'F') {
      celsius = (amount - 32) * 5 / 9;
    } else if (f == 'K') {
      celsius = amount - 273.15;
    }
    if (t == 'C') return celsius;
    if (t == 'F') return celsius * 9 / 5 + 32;
    return celsius + 273.15;
  }

  static BmiResult calculateBmi(double weightKg, double heightCm) {
    final heightM = (heightCm / 100).clamp(0.3, 3.0);
    final bmi = weightKg / (heightM * heightM);

    String category;
    ChipTone tone;
    if (bmi < 18.5) {
      category = 'Underweight';
      tone = ChipTone.sky;
    } else if (bmi < 25) {
      category = 'Healthy';
      tone = ChipTone.mint;
    } else if (bmi < 30) {
      category = 'Overweight';
      tone = ChipTone.apricot;
    } else {
      category = 'Obese';
      tone = ChipTone.apricot;
    }

    return BmiResult(
      bmi: bmi,
      category: category,
      tone: tone,
      minIdealKg: 18.5 * heightM * heightM,
      maxIdealKg: 24.9 * heightM * heightM,
    );
  }

  static AgeResult? calculateAge(DateTime birthDate, {DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final birth = DateTime(birthDate.year, birthDate.month, birthDate.day);
    if (birth.isAfter(today)) return null;

    var years = today.year - birth.year;
    var months = today.month - birth.month;
    var days = today.day - birth.day;

    if (days < 0) {
      final prevMonthLastDay = DateTime(today.year, today.month, 0).day;
      days += prevMonthLastDay;
      months -= 1;
    }
    if (months < 0) {
      months += 12;
      years -= 1;
    }

    final totalDays = today.difference(birth).inDays;
    var nextBday = DateTime(today.year, birth.month, birth.day);
    if (nextBday.isBefore(today)) {
      nextBday = DateTime(today.year + 1, birth.month, birth.day);
    }
    final nextBirthdayDays = nextBday.difference(today).inDays;

    return AgeResult(
      years: years,
      months: months,
      days: days,
      totalDays: totalDays,
      nextBirthdayDays: nextBirthdayDays,
    );
  }
}
