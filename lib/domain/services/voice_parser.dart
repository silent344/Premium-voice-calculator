import '../models/calculator_models.dart';
import 'converters.dart';
import 'math_engine.dart';

class VoiceParser {
  const VoiceParser._();

  static const Map<String, int> _smallNumbers = {
    'zero': 0,
    'one': 1,
    'a': 1,
    'an': 1,
    'two': 2,
    'three': 3,
    'four': 4,
    'five': 5,
    'six': 6,
    'seven': 7,
    'eight': 8,
    'nine': 9,
    'ten': 10,
    'eleven': 11,
    'twelve': 12,
    'thirteen': 13,
    'fourteen': 14,
    'fifteen': 15,
    'sixteen': 16,
    'seventeen': 17,
    'eighteen': 18,
    'nineteen': 19,
    'twenty': 20,
    'thirty': 30,
    'forty': 40,
    'fifty': 50,
    'sixty': 60,
    'seventy': 70,
    'eighty': 80,
    'ninety': 90,
  };

  static const Map<String, int> _scaleNumbers = {
    'hundred': 100,
    'thousand': 1000,
    'lakh': 100000,
    'lakhs': 100000,
    'lac': 100000,
    'lacs': 100000,
    'million': 1000000,
    'crore': 10000000,
    'crores': 10000000,
    'billion': 1000000000,
  };

  static const List<SuggestionChipModel> defaultSuggestions = [
    SuggestionChipModel(label: 'Add 8% tax', tone: ChipTone.sky, actionText: 'Add 8% tax'),
    SuggestionChipModel(label: 'Round up', tone: ChipTone.mint, actionText: 'Round up'),
    SuggestionChipModel(label: 'Convert to EUR', tone: ChipTone.periwinkle, actionText: 'Convert to EUR'),
    SuggestionChipModel(label: 'Speak again', tone: ChipTone.apricot, actionText: '__SPEAK_AGAIN__'),
  ];

  static const Map<String, String> _currencyAliases = {
    'usd': 'USD',
    'dollar': 'USD',
    'dollars': 'USD',
    'eur': 'EUR',
    'euro': 'EUR',
    'euros': 'EUR',
    'inr': 'INR',
    'rupee': 'INR',
    'rupees': 'INR',
    'gbp': 'GBP',
    'pound': 'GBP',
    'pounds': 'GBP',
    'jpy': 'JPY',
    'yen': 'JPY',
    'aed': 'AED',
    'dirham': 'AED',
    'dirhams': 'AED',
    'cad': 'CAD',
    'aud': 'AUD',
    'chf': 'CHF',
    'sgd': 'SGD',
  };

  static const Map<String, String> _lengthAliases = {
    'ft': 'ft',
    'foot': 'ft',
    'feet': 'ft',
    'cm': 'cm',
    'centimeter': 'cm',
    'centimeters': 'cm',
    'in': 'in',
    'inch': 'in',
    'inches': 'in',
    'm': 'm',
    'meter': 'm',
    'meters': 'm',
    'km': 'km',
    'kilometer': 'km',
    'kilometers': 'km',
    'mi': 'mi',
    'mile': 'mi',
    'miles': 'mi',
    'yd': 'yd',
    'yard': 'yd',
    'yards': 'yd',
    'mm': 'mm',
    'millimeter': 'mm',
    'millimeters': 'mm',
  };

  static const Map<String, String> _areaAliases = {
    'sq ft': 'sqft',
    'sqft': 'sqft',
    'square foot': 'sqft',
    'square feet': 'sqft',
    'sq m': 'sqm',
    'sqm': 'sqm',
    'square meter': 'sqm',
    'square meters': 'sqm',
    'acre': 'acre',
    'acres': 'acre',
    'hectare': 'hectare',
    'hectares': 'hectare',
    'sq km': 'sqkm',
    'sqkm': 'sqkm',
    'sq mi': 'sqmi',
    'sqmi': 'sqmi',
  };

  static const Map<String, String> _dataAliases = {
    'bytes': 'B',
    'byte': 'B',
    'b': 'B',
    'kb': 'KB',
    'kilobyte': 'KB',
    'kilobytes': 'KB',
    'mb': 'MB',
    'megabyte': 'MB',
    'megabytes': 'MB',
    'gb': 'GB',
    'gigabyte': 'GB',
    'gigabytes': 'GB',
    'tb': 'TB',
    'terabyte': 'TB',
    'terabytes': 'TB',
    'pb': 'PB',
    'petabyte': 'PB',
    'petabytes': 'PB',
    'bit': 'bit',
    'bits': 'bit',
  };

  static const Map<String, String> _weightAliases = {
    'kg': 'kg',
    'kilogram': 'kg',
    'kilograms': 'kg',
    'kilo': 'kg',
    'kilos': 'kg',
    'lb': 'lb',
    'lbs': 'lb',
    'pound': 'lb',
    'pounds': 'lb',
    'g': 'g',
    'gram': 'g',
    'grams': 'g',
    'oz': 'oz',
    'ounce': 'oz',
    'ounces': 'oz',
    'ton': 't',
    'tons': 't',
  };

  static const Map<String, String> _tempAliases = {
    'c': 'C',
    'celsius': 'C',
    'centigrade': 'C',
    'f': 'F',
    'fahrenheit': 'F',
    'k': 'K',
    'kelvin': 'K',
  };

  static String? extractWakeCommand(String rawTranscript) {
    final cleaned = rawTranscript.trim();
    if (cleaned.isEmpty) return null;
    final match = RegExp(
      r'^(?:.*\b)?(?:hey|hay|yeh|yeah|hi|ok|okay|a)\s+(?:calc|cal|kelk|calk|kelc|kale|calculator)\b[\s,.:!?-]*(.*)$',
      caseSensitive: false,
    ).firstMatch(cleaned);
    if (match == null) return null;
    return (match.group(1) ?? '').trim();
  }

  static String wordsToNumbers(String input) {
    final words = input.replaceAll('-', ' ').split(RegExp(r'\s+'));
    final out = <String>[];
    var current = 0;
    var total = 0;
    var inNumber = false;
    var afterPoint = false;
    final decimals = StringBuffer();

    void flush() {
      if (!inNumber) return;
      final combined = total + current;
      out.add(afterPoint && decimals.isNotEmpty ? '$combined.${decimals.toString()}' : '$combined');
      current = 0;
      total = 0;
      inNumber = false;
      afterPoint = false;
      decimals.clear();
    }

    for (var i = 0; i < words.length; i++) {
      final raw = words[i];
      if (raw.isEmpty) continue;
      final clean = raw.toLowerCase().replaceAll(RegExp(r'[,$]'), '');

      if (clean == 'point' && inNumber) {
        afterPoint = true;
        continue;
      }

      if (clean == 'and' && inNumber) {
        final next = i + 1 < words.length
            ? words[i + 1].toLowerCase().replaceAll(RegExp(r'[,$]'), '')
            : '';
        if (_smallNumbers.containsKey(next) || _scaleNumbers.containsKey(next)) {
          continue;
        }
      }

      final small = _smallNumbers[clean];
      if (small != null) {
        if (afterPoint) {
          decimals.write(small);
        } else {
          if ((clean == 'a' || clean == 'an') && !inNumber) {
            final next = i + 1 < words.length ? words[i + 1].toLowerCase() : '';
            if (!_scaleNumbers.containsKey(next)) {
              out.add(raw);
              continue;
            }
          }
          current += small;
          inNumber = true;
        }
        continue;
      }

      // Support digits followed by scale or "point" (e.g. "5 point 5", "10 thousand", "2 lakh")
      if (RegExp(r'^\d+$').hasMatch(clean)) {
        final digitVal = int.parse(clean);
        if (afterPoint) {
          decimals.write(clean);
        } else {
          if (inNumber) flush();
          current = digitVal;
          inNumber = true;
        }
        continue;
      }

      final scale = _scaleNumbers[clean];
      if (scale != null && !afterPoint) {
        if (!inNumber) current = 1;
        if (scale == 100) {
          current = (current == 0 ? 1 : current) * 100;
        } else {
          total += (current == 0 ? 1 : current) * scale;
          current = 0;
        }
        inNumber = true;
        continue;
      }

      flush();
      out.add(raw);
    }
    flush();
    return out.join(' ');
  }

  static VoiceParseOutput parse(String rawTranscript, {double? previousValue}) {
    final transcript = rawTranscript.trim();
    final normalized = wordsToNumbers(transcript)
        .replaceAll(',', '')
        .replaceAll(RegExp(r'\s*\bper\s*cent\b', caseSensitive: false), '%')
        .replaceAll(RegExp(r'\s*\bpercent\b', caseSensitive: false), '%')
        .replaceAll(RegExp(r'\s+%'), '%')
        .trim();
    final lower = normalized.toLowerCase();

    // 0. Follow-up commands on previousValue
    if (previousValue != null) {
      if (RegExp(r'^round\s*up$', caseSensitive: false).hasMatch(lower)) {
        final rounded = previousValue.ceilToDouble();
        return VoiceParseOutput(
          transcript: transcript,
          parsedExpression: 'ceil(${MathEngine.formatNumber(previousValue)})',
          resultDisplay: '= ${MathEngine.formatNumber(rounded)}',
          numericValue: rounded,
          category: HistoryCategory.math,
          badgeColor: HistoryBadgeColor.mint,
          suggestions: defaultSuggestions,
        );
      }

      final taxFollow = RegExp(
        r'^(?:add|plus)\s+(\d+(?:\.\d+)?)%\s*(?:tax|tip)?$',
        caseSensitive: false,
      ).firstMatch(lower);
      if (taxFollow != null) {
        final pct = double.parse(taxFollow.group(1)!);
        final next = previousValue * (1 + pct / 100);
        return VoiceParseOutput(
          transcript: transcript,
          parsedExpression: '${MathEngine.formatNumber(previousValue)} + $pct%',
          resultDisplay: '= ${MathEngine.formatNumber(next, maxDecimals: 2)}',
          numericValue: next,
          category: HistoryCategory.tips,
          badgeColor: HistoryBadgeColor.sky,
          suggestions: defaultSuggestions,
        );
      }

      final followCurr = RegExp(
        r'^(?:convert\s+to|in|to)\s+(usd|eur|euro|euros|inr|rupees|gbp|pounds|jpy|yen|aed)$',
        caseSensitive: false,
      ).firstMatch(lower);
      if (followCurr != null) {
        final target = _currencyAliases[followCurr.group(1)!.toLowerCase()] ?? 'EUR';
        final converted = Converters.convertLinear(
          previousValue,
          'USD',
          target,
          Converters.currencyUnits,
        );
        final fromMeta = Converters.findUnit(Converters.currencyUnits, 'USD');
        final toMeta = Converters.findUnit(Converters.currencyUnits, target);
        return VoiceParseOutput(
          transcript: transcript,
          parsedExpression: '${MathEngine.formatNumber(previousValue, maxDecimals: 2)} USD → $target',
          resultDisplay: '= ${MathEngine.formatCurrency(converted, symbol: toMeta?.symbol ?? '')}',
          numericValue: converted,
          category: HistoryCategory.currency,
          badgeColor: HistoryBadgeColor.coral,
          tags: [
            HistoryTag(flag: fromMeta?.flag, label: 'USD'),
            HistoryTag(flag: toMeta?.flag, label: target),
          ],
          matchedConverter: ConverterId.currency,
          converterPrefill: {'amount': previousValue, 'from': 'USD', 'to': target},
          suggestions: defaultSuggestions,
        );
      }
    }

    // 1. Tip & split
    final tipMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*%\s*tip\s*(?:on|of)\s*(?:\$|usd|€|₹)?\s*(\d+(?:\.\d+)?)(?:.*?(?:split|divide|divided)\s*(?:by|among|between)?\s*(\d+))?',
      caseSensitive: false,
    ).firstMatch(lower);
    if (tipMatch != null) {
      final tipPct = double.parse(tipMatch.group(1)!);
      final bill = double.parse(tipMatch.group(2)!);
      final split = tipMatch.group(3) != null ? int.parse(tipMatch.group(3)!).clamp(1, 999) : 1;
      final totalTip = bill * (tipPct / 100);
      final totalBill = bill + totalTip;
      final tipEach = totalTip / split;
      final billEach = totalBill / split;

      return VoiceParseOutput(
        transcript: transcript,
        parsedExpression: split > 1
            ? '${MathEngine.formatNumber(bill)} × ${MathEngine.formatNumber(tipPct)}% ÷ $split'
            : '${MathEngine.formatNumber(bill)} × ${MathEngine.formatNumber(tipPct)}%',
        resultDisplay: split > 1
            ? '= ${MathEngine.formatCurrency(tipEach)} tip · ${MathEngine.formatCurrency(billEach)} each'
            : '= ${MathEngine.formatCurrency(totalTip)} tip · ${MathEngine.formatCurrency(totalBill)} total',
        numericValue: split > 1 ? billEach : totalBill,
        category: HistoryCategory.tips,
        badgeColor: HistoryBadgeColor.sky,
        suggestions: defaultSuggestions,
      );
    }

    // 2. Discount
    final discountMatch = RegExp(
          r'(\d+(?:\.\d+)?)\s*%\s*(?:discount|off)\s*(?:on|of|from)?\s*(?:\$|₹|€)?\s*(\d+(?:\.\d+)?)',
          caseSensitive: false,
        ).firstMatch(lower) ??
        RegExp(
          r'discount\s*(?:of)?\s*(\d+(?:\.\d+)?)\s*%\s*(?:on|of|from)?\s*(\d+(?:\.\d+)?)',
          caseSensitive: false,
        ).firstMatch(lower);
    if (discountMatch != null) {
      final pct = double.parse(discountMatch.group(1)!);
      final price = double.parse(discountMatch.group(2)!);
      final saved = price * (pct / 100);
      final finalPrice = price - saved;
      return VoiceParseOutput(
        transcript: transcript,
        parsedExpression: '${MathEngine.formatNumber(price)} − ${MathEngine.formatNumber(pct)}%',
        resultDisplay:
            '= ${MathEngine.formatNumber(finalPrice, maxDecimals: 2)} (Save ${MathEngine.formatNumber(saved, maxDecimals: 2)})',
        numericValue: finalPrice,
        category: HistoryCategory.converters,
        badgeColor: HistoryBadgeColor.coral,
        matchedConverter: ConverterId.discount,
        converterPrefill: {'price': price, 'discount': pct},
        suggestions: defaultSuggestions,
      );
    }

    // 3. BMI
    if (RegExp(r'\bbmi\b|body\s*mass', caseSensitive: false).hasMatch(lower)) {
      var weightKg = 70.0;
      var heightCm = 175.0;
      final kgMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:kg|kilo|kilos|kilograms?)').firstMatch(lower);
      final lbMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:lb|lbs|pounds?)').firstMatch(lower);
      final cmMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:cm|centimeters?)').firstMatch(lower);
      final ftInMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:ft|foot|feet)\s*(?:(\d+(?:\.\d+)?)\s*(?:in|inch|inches)?)?').firstMatch(lower);
      final mMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:m|meters?)\b').firstMatch(lower);

      if (kgMatch != null) {
        weightKg = double.parse(kgMatch.group(1)!);
      } else if (lbMatch != null) {
        weightKg = double.parse(lbMatch.group(1)!) * 0.45359237;
      }

      if (cmMatch != null) {
        heightCm = double.parse(cmMatch.group(1)!);
      } else if (ftInMatch != null) {
        final ft = double.parse(ftInMatch.group(1)!);
        final inches = ftInMatch.group(2) != null ? double.parse(ftInMatch.group(2)!) : 0.0;
        heightCm = ft * 30.48 + inches * 2.54;
      } else if (mMatch != null) {
        heightCm = double.parse(mMatch.group(1)!) * 100;
      }

      final bmi = Converters.calculateBmi(weightKg, heightCm);
      return VoiceParseOutput(
        transcript: transcript,
        parsedExpression:
            '${MathEngine.formatNumber(weightKg, maxDecimals: 1)} kg ÷ (${MathEngine.formatNumber(heightCm / 100, maxDecimals: 2)} m)²',
        resultDisplay: '= ${bmi.bmi.toStringAsFixed(1)} BMI · ${bmi.category}',
        numericValue: double.parse(bmi.bmi.toStringAsFixed(1)),
        category: HistoryCategory.converters,
        badgeColor: HistoryBadgeColor.mint,
        matchedConverter: ConverterId.bmi,
        converterPrefill: {'weightKg': weightKg, 'heightCm': heightCm},
        suggestions: const [
          SuggestionChipModel(label: 'Open BMI', tone: ChipTone.mint, actionText: '__OPEN_CONVERTER__'),
          SuggestionChipModel(label: 'Round up', tone: ChipTone.sky, actionText: 'Round up'),
          SuggestionChipModel(label: 'Healthy range', tone: ChipTone.periwinkle, actionText: '__OPEN_CONVERTER__'),
          SuggestionChipModel(label: 'Speak again', tone: ChipTone.apricot, actionText: '__SPEAK_AGAIN__'),
        ],
      );
    }

    // 4. Age
    if (RegExp(r'\bage\b|\bborn\b|\bbirthday\b', caseSensitive: false).hasMatch(lower)) {
      DateTime parsedDob = DateTime(1998, 8, 15);
      final iso = RegExp(r'(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch(normalized);
      final textDate = RegExp(
        r'(\d{1,2})\s+(jan|january|feb|february|mar|march|apr|april|may|jun|june|jul|july|aug|august|sep|september|oct|october|nov|november|dec|december)\s+(\d{4})',
        caseSensitive: false,
      ).firstMatch(normalized);

      if (iso != null) {
        parsedDob = DateTime(
          int.parse(iso.group(1)!),
          int.parse(iso.group(2)!),
          int.parse(iso.group(3)!),
        );
      } else if (textDate != null) {
        final day = int.parse(textDate.group(1)!);
        final mon = _monthIndex(textDate.group(2)!);
        final yr = int.parse(textDate.group(3)!);
        parsedDob = DateTime(yr, mon, day);
      }

      final age = Converters.calculateAge(parsedDob);
      if (age != null) {
        return VoiceParseOutput(
          transcript: transcript,
          parsedExpression:
              'DOB ${parsedDob.year}-${parsedDob.month.toString().padLeft(2, '0')}-${parsedDob.day.toString().padLeft(2, '0')}',
          resultDisplay: '= ${age.years} yrs, ${age.months} mos, ${age.days} days',
          numericValue: age.years.toDouble(),
          category: HistoryCategory.converters,
          badgeColor: HistoryBadgeColor.periwinkle,
          matchedConverter: ConverterId.age,
          converterPrefill: {'birthDate': parsedDob.toIso8601String()},
          suggestions: [
            const SuggestionChipModel(label: 'Open Age', tone: ChipTone.periwinkle, actionText: '__OPEN_CONVERTER__'),
            SuggestionChipModel(label: '${age.totalDays} days', tone: ChipTone.sky, actionText: '__OPEN_CONVERTER__'),
            SuggestionChipModel(label: 'Bday in ${age.nextBirthdayDays}d', tone: ChipTone.mint, actionText: '__OPEN_CONVERTER__'),
            const SuggestionChipModel(label: 'Speak again', tone: ChipTone.apricot, actionText: '__SPEAK_AGAIN__'),
          ],
        );
      }
    }

    // 5. Compound feet + inches -> cm / m ("5 feet 8 inches in cm")
    final compoundFt = RegExp(
      r'(\d+(?:\.\d+)?)\s*(?:ft|foot|feet)\s*(?:and\s*)?(\d+(?:\.\d+)?)\s*(?:in|inch|inches)\s*(?:to|in|into)?\s*(cm|centimeters?|m|meters?)?',
      caseSensitive: false,
    ).firstMatch(lower);
    if (compoundFt != null) {
      final ft = double.parse(compoundFt.group(1)!);
      final inches = double.parse(compoundFt.group(2)!);
      final totalCm = ft * 30.48 + inches * 2.54;
      final toMeters = compoundFt.group(3) != null && compoundFt.group(3)!.startsWith('m');
      final outVal = toMeters ? totalCm / 100 : totalCm;
      final unitLabel = toMeters ? 'm' : 'cm';

      return VoiceParseOutput(
        transcript: transcript,
        parsedExpression: '${MathEngine.formatNumber(ft)} ft ${MathEngine.formatNumber(inches)} in → $unitLabel',
        resultDisplay: '= ${MathEngine.formatNumber(outVal, maxDecimals: 2)} $unitLabel',
        numericValue: outVal,
        category: HistoryCategory.converters,
        badgeColor: HistoryBadgeColor.sky,
        matchedConverter: ConverterId.length,
        converterPrefill: {'feet': ft, 'inches': inches, 'amount': ft + inches / 12, 'from': 'ft', 'to': unitLabel},
        suggestions: defaultSuggestions,
      );
    }

    // 6. Currency conversion ("Convert 150 USD to Euros and add 10%")
    final currMatch = RegExp(
      r'(\d+(?:\.\d+)?)\s*(usd|dollars?|eur|euros?|inr|rupees?|gbp|pounds?|jpy|yen|aed|dirhams?|cad|aud|chf|sgd)\s*(?:to|in|into)\s*(usd|dollars?|eur|euros?|inr|rupees?|gbp|pounds?|jpy|yen|aed|dirhams?|cad|aud|chf|sgd)(?:.*?(?:add|plus|\+)\s*(\d+(?:\.\d+)?)\s*%)?',
      caseSensitive: false,
    ).firstMatch(lower);
    if (currMatch != null) {
      final amount = double.parse(currMatch.group(1)!);
      final fromCode = _currencyAliases[currMatch.group(2)!.toLowerCase()] ?? 'USD';
      final toCode = _currencyAliases[currMatch.group(3)!.toLowerCase()] ?? 'EUR';
      final addPct = currMatch.group(4) != null ? double.parse(currMatch.group(4)!) : 0.0;

      final baseConverted = Converters.convertLinear(amount, fromCode, toCode, Converters.currencyUnits);
      final finalVal = addPct > 0 ? baseConverted * (1 + addPct / 100) : baseConverted;
      final fromMeta = Converters.findUnit(Converters.currencyUnits, fromCode);
      final toMeta = Converters.findUnit(Converters.currencyUnits, toCode);
      final sym = toMeta?.symbol ?? '';

      return VoiceParseOutput(
        transcript: transcript,
        parsedExpression: addPct > 0
            ? '${MathEngine.formatCurrency(baseConverted, symbol: sym)} + ${MathEngine.formatNumber(addPct)}%'
            : '${MathEngine.formatNumber(amount, maxDecimals: 2)} $fromCode → $toCode',
        resultDisplay: '= ${MathEngine.formatCurrency(finalVal, symbol: sym)}',
        numericValue: finalVal,
        category: HistoryCategory.currency,
        badgeColor: HistoryBadgeColor.coral,
        tags: [
          HistoryTag(flag: fromMeta?.flag, label: fromCode),
          HistoryTag(flag: toMeta?.flag, label: toCode),
        ],
        matchedConverter: ConverterId.currency,
        converterPrefill: {'amount': amount, 'from': fromCode, 'to': toCode, 'extraPct': addPct},
        suggestions: defaultSuggestions,
      );
    }

    // 7. Generic unit conversions (Area, Data, Length, Weight, Temp)
    final domains = <(ConverterId, Map<String, String>, List<UnitOption>, HistoryBadgeColor)>[
      (ConverterId.area, _areaAliases, Converters.areaUnits, HistoryBadgeColor.mint),
      (ConverterId.data, _dataAliases, Converters.dataUnits, HistoryBadgeColor.sky),
      (ConverterId.length, _lengthAliases, Converters.lengthUnits, HistoryBadgeColor.sky),
      (ConverterId.weight, _weightAliases, Converters.weightUnits, HistoryBadgeColor.periwinkle),
      (ConverterId.temperature, _tempAliases, Converters.tempUnits, HistoryBadgeColor.sky),
    ];

    for (final (id, aliases, units, badge) in domains) {
      final sortedKeys = aliases.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
      final pattern = sortedKeys.map(RegExp.escape).join('|');
      final match = RegExp(
        '(-?\\d+(?:\\.\\d+)?)\\s*(?:degrees?\\s*)?($pattern)\\s*(?:to|in|into|as)\\s*(?:degrees?\\s*)?($pattern)\\b',
        caseSensitive: false,
      ).firstMatch(lower);

      if (match != null) {
        final amount = double.parse(match.group(1)!);
        final fromCode = aliases[match.group(2)!.toLowerCase()];
        final toCode = aliases[match.group(3)!.toLowerCase()];
        if (fromCode != null && toCode != null) {
          final value = id == ConverterId.temperature
              ? Converters.convertTemperature(amount, fromCode, toCode)
              : Converters.convertLinear(amount, fromCode, toCode, units);
          final fromMeta = Converters.findUnit(units, fromCode);
          final toMeta = Converters.findUnit(units, toCode);
          return VoiceParseOutput(
            transcript: transcript,
            parsedExpression:
                '${MathEngine.formatNumber(amount)} ${fromMeta?.symbol ?? fromCode} → ${toMeta?.symbol ?? toCode}',
            resultDisplay: '= ${MathEngine.formatNumber(value, maxDecimals: 4)} ${toMeta?.symbol ?? toCode}',
            numericValue: value,
            category: HistoryCategory.converters,
            badgeColor: badge,
            matchedConverter: id,
            converterPrefill: {'amount': amount, 'from': fromCode, 'to': toCode},
            suggestions: defaultSuggestions,
          );
        }
      }
    }

    // 8. Natural language arithmetic (including Indian-English "into", "by", "lakh", "crore")
    var mathExpr = lower
        .replaceAllMapped(
          RegExp(r'\bsubtract\s+(\d+(?:\.\d+)?)\s+from\s+(\d+(?:\.\d+)?)'),
          (m) => '${m[2]} - ${m[1]}',
        )
        .replaceAllMapped(RegExp(r'\bhalf\s+of\s+(\d+(?:\.\d+)?)'), (m) => '0.5 * ${m[1]}')
        .replaceAllMapped(RegExp(r'\b(?:double|twice)\s+(?:of\s+)?(\d+(?:\.\d+)?)'), (m) => '2 * ${m[1]}')
        .replaceAll(
          RegExp(r'\b(?:calculate|what is|what’s|compute|evaluate|monthly savings|total|tax|months?|dollars?|rupees?|please|hey calc|yeh calc|um|uh|equals?|equal to)\b'),
          ' ',
        )
        .replaceAllMapped(RegExp(r'\bsquare root of\s*(\d+(?:\.\d+)?)'), (m) => 'sqrt(${m[1]})')
        .replaceAllMapped(RegExp(r'\bsqrt\s+of\s*(\d+(?:\.\d+)?)'), (m) => 'sqrt(${m[1]})')
        .replaceAllMapped(RegExp(r'\b(\d+(?:\.\d+)?)\s*squared\b'), (m) => '${m[1]}^2')
        .replaceAllMapped(RegExp(r'\b(\d+(?:\.\d+)?)\s*cubed\b'), (m) => '${m[1]}^3')
        .replaceAll(RegExp(r'\bto the power of\b|\bpower\b'), '^')
        .replaceAll(RegExp(r'\bplus\b|\badded to\b|\badd\b'), '+')
        .replaceAll(RegExp(r'\bminus\b|\bsubtract\b|\bless\b'), '-')
        .replaceAll(RegExp(r'\btimes\b|\bmultiplied by\b|\bmultiply by\b|\bmultiply\b|\binto\b|\bx\b'), '*')
        .replaceAll(RegExp(r'\bdivided by\b|\bdivide by\b|\bdivide\b|\bby\b|\bover\b'), '/')
        .replaceAll(RegExp(r'\bof\b'), '*')
        .replaceAll(RegExp(r'[^0-9+\-*/%^().sqrt\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    mathExpr = mathExpr.replaceAll(RegExp(r'^[+*/^]+|[+\-*/^]+$'), '').trim();

    if (mathExpr.isNotEmpty) {
      try {
        final value = MathEngine.evaluate(mathExpr);
        final pretty = MathEngine.normalizeDisplayOperators(mathExpr)
            .replaceAllMapped(RegExp(r'sqrt\((\d+(?:\.\d+)?)\)'), (m) => '√${m[1]}');
        return VoiceParseOutput(
          transcript: transcript,
          parsedExpression: pretty,
          resultDisplay: '= ${MathEngine.formatNumber(value, maxDecimals: 4)}',
          numericValue: value,
          category: mathExpr.contains('%') ? HistoryCategory.tips : HistoryCategory.math,
          badgeColor: pretty.contains('√') || pretty.contains('^')
              ? HistoryBadgeColor.mint
              : HistoryBadgeColor.sky,
          suggestions: defaultSuggestions,
        );
      } catch (_) {
        // Fall through
      }
    }

    return VoiceParseOutput(
      transcript: transcript,
      parsedExpression: 'Try: “15% tip on 240” or “5 ft 8 in to cm”',
      resultDisplay: 'Could not parse command',
      category: HistoryCategory.math,
      badgeColor: HistoryBadgeColor.sky,
      suggestions: defaultSuggestions,
    );
  }

  static int _monthIndex(String name) {
    switch (name.toLowerCase().substring(0, 3)) {
      case 'jan':
        return 1;
      case 'feb':
        return 2;
      case 'mar':
        return 3;
      case 'apr':
        return 4;
      case 'may':
        return 5;
      case 'jun':
        return 6;
      case 'jul':
        return 7;
      case 'aug':
        return 8;
      case 'sep':
        return 9;
      case 'oct':
        return 10;
      case 'nov':
        return 11;
      case 'dec':
        return 12;
      default:
        return 1;
    }
  }
}
