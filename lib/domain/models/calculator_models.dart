enum AppTab { standard, voice, convert }

enum ActiveOverlay { none, listening, history, guide }

enum ConverterId {
  currency,
  length,
  bmi,
  age,
  area,
  data,
  discount,
  weight,
  temperature,
}

enum HistoryBadgeColor { coral, mint, sky, periwinkle }

enum HistoryCategory { currency, tips, math, converters }

enum ChipTone { sky, mint, periwinkle, apricot }

class HistoryTag {
  const HistoryTag({this.flag, required this.label});

  final String? flag;
  final String label;
}

class HistoryItem {
  const HistoryItem({
    required this.id,
    required this.quote,
    this.expression,
    required this.resultText,
    this.numericValue,
    required this.category,
    required this.badgeColor,
    this.pinned = false,
    this.tags = const [],
    this.converterId,
    required this.timestamp,
  });

  final String id;
  final String quote;
  final String? expression;
  final String resultText;
  final double? numericValue;
  final HistoryCategory category;
  final HistoryBadgeColor badgeColor;
  final bool pinned;
  final List<HistoryTag> tags;
  final ConverterId? converterId;
  final DateTime timestamp;

  HistoryItem copyWith({bool? pinned}) {
    return HistoryItem(
      id: id,
      quote: quote,
      expression: expression,
      resultText: resultText,
      numericValue: numericValue,
      category: category,
      badgeColor: badgeColor,
      pinned: pinned ?? this.pinned,
      tags: tags,
      converterId: converterId,
      timestamp: timestamp,
    );
  }
}

class SuggestionChipModel {
  const SuggestionChipModel({
    required this.label,
    required this.tone,
    required this.actionText,
  });

  final String label;
  final ChipTone tone;
  final String actionText;
}

class VoiceParseOutput {
  const VoiceParseOutput({
    required this.transcript,
    required this.parsedExpression,
    required this.resultDisplay,
    this.numericValue,
    required this.category,
    required this.badgeColor,
    this.tags = const [],
    required this.suggestions,
    this.matchedConverter,
    this.converterPrefill,
  });

  final String transcript;
  final String parsedExpression;
  final String resultDisplay;
  final double? numericValue;
  final HistoryCategory category;
  final HistoryBadgeColor badgeColor;
  final List<HistoryTag> tags;
  final List<SuggestionChipModel> suggestions;
  final ConverterId? matchedConverter;
  final Map<String, Object>? converterPrefill;
}
