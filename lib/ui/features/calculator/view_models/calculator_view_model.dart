import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:voice_calculator/data/repositories/history_repository.dart';
import 'package:voice_calculator/domain/models/calculator_models.dart';
import 'package:voice_calculator/domain/services/math_engine.dart';
import 'package:voice_calculator/domain/services/voice_parser.dart';

class CalculatorViewModel extends ChangeNotifier {
  CalculatorViewModel({HistoryRepository? historyRepository})
      : _historyRepository = historyRepository ?? HistoryRepository();

  final HistoryRepository _historyRepository;
  final SpeechToText _speech = SpeechToText();

  AppTab _activeTab = AppTab.voice;
  AppTab get activeTab => _activeTab;

  ActiveOverlay _overlay = ActiveOverlay.none;
  ActiveOverlay get overlay => _overlay;

  // Home Calculator state (clean empty start)
  String _spokenPrompt = 'Tap mic to speak a calculation';
  String get spokenPrompt => _spokenPrompt;

  String _expression = '0';
  String get expression => _expression;

  String _result = '0';
  String get result => _result;

  bool _justEvaluated = false;

  // Active Voice Listening state
  String _listeningTranscript =
      'Fifteen percent tip on two hundred forty dollars, split by four';
  String _committedTranscript = '';
  String _currentUtterance = '';
  double? _followUpBaseValue;
  bool _isPaused = false;
  bool get isPaused => _isPaused;

  double _soundLevel = 0.25;
  double get soundLevel => _soundLevel;

  bool _speechAvailable = false;
  bool get speechAvailable => _speechAvailable;

  bool _speechInitialized = false;
  bool _disposed = false;
  Timer? _continueTimer;

  VoiceParseOutput get currentVoiceOutput => VoiceParser.parse(
        _listeningTranscript,
        previousValue: _followUpBaseValue,
      );

  // Convert Hub state
  ConverterId _selectedConverter = ConverterId.length;
  ConverterId get selectedConverter => _selectedConverter;

  Map<String, Object>? _converterPrefill;
  Map<String, Object>? get converterPrefill => _converterPrefill;

  // History state
  String _historyQuery = '';
  String get historyQuery => _historyQuery;

  String _historyFilter = 'All';
  String get historyFilter => _historyFilter;

  List<HistoryItem> get filteredHistory {
    final q = _historyQuery.trim().toLowerCase();
    return _historyRepository.getAll().where((item) {
      if (_historyFilter == 'Pinned' && !item.pinned) return false;
      if (_historyFilter == 'Currency' && item.category != HistoryCategory.currency) return false;
      if (_historyFilter == 'Tips' && item.category != HistoryCategory.tips) return false;
      if (_historyFilter == 'Math' && item.category != HistoryCategory.math) return false;
      if (_historyFilter == 'Converters' && item.category != HistoryCategory.converters) {
        return false;
      }
      if (q.isEmpty) return true;
      return item.quote.toLowerCase().contains(q) ||
          item.resultText.toLowerCase().contains(q) ||
          (item.expression ?? '').toLowerCase().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _disposed = true;
    _continueTimer?.cancel();
    _stopSpeech();
    super.dispose();
  }

  void setTab(AppTab tab) {
    _activeTab = tab;
    notifyListeners();
  }

  void selectConverter(ConverterId id) {
    _selectedConverter = id;
    _converterPrefill = null;
    notifyListeners();
  }

  void openHistory() {
    _stopSpeech();
    _overlay = ActiveOverlay.history;
    notifyListeners();
  }

  void openGuide() {
    _stopSpeech();
    _overlay = ActiveOverlay.guide;
    notifyListeners();
  }

  void closeOverlay() {
    _stopSpeech();
    _overlay = ActiveOverlay.none;
    notifyListeners();
  }

  Future<void> openListening({String? seedPrompt}) async {
    _continueTimer?.cancel();
    _committedTranscript = '';
    _currentUtterance = '';
    final cleaned = seedPrompt?.trim() ?? '';
    if (cleaned.isNotEmpty &&
        cleaned != 'Tap mic to speak a calculation' &&
        cleaned != 'Tap mic or type with keypad') {
      _listeningTranscript = cleaned;
      _followUpBaseValue = null;
    }
    _isPaused = false;
    _overlay = ActiveOverlay.listening;
    notifyListeners();
    await _startSpeech();
  }

  void _commitCurrentUtterance() {
    if (_currentUtterance.isEmpty) return;
    _committedTranscript = _committedTranscript.isEmpty
        ? _currentUtterance
        : '$_committedTranscript $_currentUtterance';
    _currentUtterance = '';
    _listeningTranscript = _committedTranscript;
  }

  void _scheduleContinueListening({int delayMs = 80}) {
    if (_disposed || _isPaused || _overlay != ActiveOverlay.listening) return;
    if (_continueTimer?.isActive ?? false) return;
    _continueTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!_disposed && !_isPaused && _overlay == ActiveOverlay.listening) {
        _beginListenChunk();
      }
    });
  }

  Future<void> _startSpeech() async {
    try {
      if (!_speechInitialized) {
        _speechAvailable = await _speech.initialize(
          onStatus: (status) {
            if (_disposed) return;
            if ((status == 'done' || status == 'notListening') &&
                _overlay == ActiveOverlay.listening &&
                !_isPaused) {
              _commitCurrentUtterance();
              _scheduleContinueListening(delayMs: 80);
            }
          },
          onError: (err) {
            if (_disposed) return;
            final msg = err.errorMsg.toLowerCase();
            if (msg.contains('permission')) return;
            if (_overlay == ActiveOverlay.listening && !_isPaused) {
              _commitCurrentUtterance();
              _scheduleContinueListening(delayMs: 120);
            }
          },
        );
        _speechInitialized = true;
      }
      if (_speechAvailable && !_isPaused && _overlay == ActiveOverlay.listening) {
        await _beginListenChunk();
      }
    } catch (_) {
      _speechAvailable = false;
    }
    notifyListeners();
  }

  Future<void> _beginListenChunk() async {
    if (_disposed || _isPaused || _overlay != ActiveOverlay.listening) return;
    if (_speech.isListening) return;
    try {
      await _speech.listen(
        onResult: (res) {
          if (_disposed || _overlay != ActiveOverlay.listening) return;
          final text = res.recognizedWords.trim();
          if (text.isNotEmpty) {
            _followUpBaseValue = null;
            _currentUtterance = text;
            _listeningTranscript = _committedTranscript.isEmpty
                ? _currentUtterance
                : '$_committedTranscript $_currentUtterance';
            if (res.finalResult) {
              _commitCurrentUtterance();
            }
            notifyListeners();
          }
        },
        onSoundLevelChange: (level) {
          // Normalize dB (-2..10 typical plugin range) into 0.0..1.0
          _soundLevel = ((level + 2) / 12).clamp(0.15, 1.0);
          notifyListeners();
        },
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: false,
          listenMode: ListenMode.dictation,
          listenFor: const Duration(minutes: 3),
          pauseFor: const Duration(seconds: 15),
        ),
      );
    } catch (_) {
      // Ignore transient recognizer restart errors
    }
  }

  Future<void> _stopSpeech() async {
    _continueTimer?.cancel();
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
    } catch (_) {
      // Ignore speech cleanup issues on simulators/unsupported targets
    }
  }

  Future<void> togglePauseListening() async {
    _isPaused = !_isPaused;
    if (_isPaused) {
      await _stopSpeech();
      _soundLevel = 0.08;
    } else {
      await _startSpeech();
    }
    notifyListeners();
  }

  void clearListeningTranscript() {
    _followUpBaseValue = null;
    _committedTranscript = '';
    _currentUtterance = '';
    _listeningTranscript = 'Speak slowly — pause anytime';
    notifyListeners();
  }

  void submitTypedVoiceCommand(String command) {
    final trimmed = command.trim();
    if (trimmed.isEmpty) return;
    _followUpBaseValue = null;
    _committedTranscript = '';
    _currentUtterance = '';
    _listeningTranscript = trimmed;
    notifyListeners();
  }

  void handleSuggestionTap(SuggestionChipModel chip) {
    if (chip.actionText == '__SPEAK_AGAIN__') {
      _followUpBaseValue = null;
      _committedTranscript = '';
      _currentUtterance = '';
      _isPaused = false;
      notifyListeners();
      _startSpeech();
      return;
    }
    if (chip.actionText == '__OPEN_CONVERTER__') {
      confirmVoiceResult();
      return;
    }
    _followUpBaseValue = currentVoiceOutput.numericValue;
    _listeningTranscript = chip.actionText;
    notifyListeners();
  }

  void confirmVoiceResult() {
    final parsed = currentVoiceOutput;
    _spokenPrompt = parsed.transcript;
    _expression = parsed.parsedExpression;
    _result = parsed.numericValue != null
        ? MathEngine.formatNumber(parsed.numericValue!, maxDecimals: 2)
        : parsed.resultDisplay.replaceFirst(RegExp(r'^=\s*'), '');
    _justEvaluated = true;

    _historyRepository.add(
      HistoryItem(
        id: 'voice-${DateTime.now().microsecondsSinceEpoch}',
        quote: parsed.transcript,
        expression: parsed.parsedExpression,
        resultText: parsed.resultDisplay,
        numericValue: parsed.numericValue,
        category: parsed.category,
        badgeColor: parsed.badgeColor,
        tags: parsed.tags,
        converterId: parsed.matchedConverter,
        timestamp: DateTime.now(),
      ),
    );

    if (parsed.matchedConverter != null) {
      _selectedConverter = parsed.matchedConverter!;
      _converterPrefill = parsed.converterPrefill;
      _activeTab = AppTab.convert;
    }

    _stopSpeech();
    _overlay = ActiveOverlay.none;
    notifyListeners();
  }

  void pressKey(String key) {
    if (key == 'AC') {
      _expression = '0';
      _result = '0';
      _spokenPrompt = 'Tap mic or type with keypad';
      _justEvaluated = false;
      notifyListeners();
      return;
    }

    if (key == 'BACK') {
      _justEvaluated = false;
      _expression =
          _expression.length <= 1 ? '0' : _expression.substring(0, _expression.length - 1);
      try {
        final val = MathEngine.evaluate(_expression);
        _result = MathEngine.formatNumber(val);
      } catch (_) {
        // Keep previous live result until valid expression resumes
      }
      notifyListeners();
      return;
    }

    if (key == '+/-') {
      _justEvaluated = false;
      _expression = _expression.startsWith('−')
          ? _expression.substring(1)
          : '−$_expression';
      notifyListeners();
      return;
    }

    if (key == '=') {
      try {
        final val = MathEngine.evaluate(_expression);
        final formatted = MathEngine.formatNumber(val);
        _result = formatted;
        _justEvaluated = true;
        final cleanExpr = MathEngine.normalizeDisplayOperators(_expression);
        _historyRepository.add(
          HistoryItem(
            id: 'calc-${DateTime.now().microsecondsSinceEpoch}',
            quote: 'Calculated $cleanExpr',
            expression: cleanExpr,
            resultText: '= $formatted',
            numericValue: val,
            category: cleanExpr.contains('%') ? HistoryCategory.tips : HistoryCategory.math,
            badgeColor: HistoryBadgeColor.sky,
            timestamp: DateTime.now(),
          ),
        );
      } catch (_) {
        _result = 'Error';
      }
      notifyListeners();
      return;
    }

    const operators = ['+', '−', '×', '÷', '^', '%'];
    final isOp = operators.contains(key);

    if (_justEvaluated) {
      if (isOp) {
        final cleanRes = _result.replaceAll(',', '');
        _expression = key == '%' ? '$cleanRes%' : '$cleanRes $key ';
      } else {
        _expression = key;
      }
      _justEvaluated = false;
    } else if (_expression == '0' && !isOp && key != '.') {
      _expression = key;
    } else if (isOp && key != '%') {
      _expression = '${_expression.trimRight()} $key ';
    } else {
      _expression = '$_expression$key';
    }

    try {
      final evaluated = MathEngine.evaluate(_expression);
      _result = MathEngine.formatNumber(evaluated);
    } catch (_) {
      // Wait for next digit after trailing operator
    }
    notifyListeners();
  }

  void setHistoryQuery(String query) {
    _historyQuery = query;
    notifyListeners();
  }

  void setHistoryFilter(String filter) {
    _historyFilter = filter;
    notifyListeners();
  }

  void togglePin(String id) {
    _historyRepository.togglePin(id);
    notifyListeners();
  }

  void reuseHistoryItem(HistoryItem item) {
    _spokenPrompt = item.quote;
    _expression = item.expression ?? item.quote;
    _result = item.numericValue != null
        ? MathEngine.formatNumber(item.numericValue!, maxDecimals: 2)
        : item.resultText.replaceFirst(RegExp(r'^=\s*'), '');
    _justEvaluated = true;
    if (item.converterId != null) {
      _selectedConverter = item.converterId!;
      _activeTab = AppTab.convert;
    }
    _overlay = ActiveOverlay.none;
    notifyListeners();
  }
}
