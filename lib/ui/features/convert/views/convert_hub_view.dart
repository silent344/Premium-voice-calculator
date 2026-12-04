import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../../../domain/models/calculator_models.dart';
import '../../../../domain/services/converters.dart';
import '../../../../domain/services/math_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../calculator/view_models/calculator_view_model.dart';

class ConvertHubView extends StatefulWidget {
  const ConvertHubView({super.key, required this.viewModel});

  final CalculatorViewModel viewModel;

  @override
  State<ConvertHubView> createState() => _ConvertHubViewState();
}

enum _FieldTarget { primary, secondary, tertiary }

class _ConvertHubViewState extends State<ConvertHubView> {
  String _amountStr = '10';
  String _fromUnit = 'ft';
  String _toUnit = 'cm';
  String _extraPctStr = '10';

  String _feetStr = '5';
  String _inchStr = '8';

  String _weightStr = '70';
  String _heightStr = '175';

  DateTime _birthDate = DateTime(1998, 8, 15);

  String _priceStr = '2400';
  String _discountStr = '25';
  String _taxStr = '0';

  _FieldTarget _focused = _FieldTarget.primary;
  ConverterId? _lastConverter;
  Map<String, Object>? _lastAppliedPrefill;

  @override
  void didUpdateWidget(covariant ConvertHubView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFromViewModel();
  }

  @override
  void initState() {
    super.initState();
    _syncFromViewModel();
  }

  void _syncFromViewModel() {
    final conv = widget.viewModel.selectedConverter;
    final prefill = widget.viewModel.converterPrefill;

    if (conv != _lastConverter && prefill == null) {
      _lastConverter = conv;
      _focused = _FieldTarget.primary;
      switch (conv) {
        case ConverterId.currency:
          _amountStr = '150';
          _fromUnit = 'USD';
          _toUnit = 'EUR';
          _extraPctStr = '10';
        case ConverterId.length:
          _amountStr = '10';
          _fromUnit = 'ft';
          _toUnit = 'cm';
        case ConverterId.area:
          _amountStr = '1200';
          _fromUnit = 'sqft';
          _toUnit = 'sqm';
        case ConverterId.data:
          _amountStr = '512';
          _fromUnit = 'MB';
          _toUnit = 'GB';
        case ConverterId.weight:
          _amountStr = '165';
          _fromUnit = 'lb';
          _toUnit = 'kg';
        case ConverterId.temperature:
          _amountStr = '98.6';
          _fromUnit = 'F';
          _toUnit = 'C';
        case ConverterId.bmi:
        case ConverterId.age:
        case ConverterId.discount:
          break;
      }
    }

    if (prefill != null && prefill != _lastAppliedPrefill) {
      _lastAppliedPrefill = prefill;
      _lastConverter = conv;
      if (prefill['amount'] != null) _amountStr = '${prefill['amount']}';
      if (prefill['from'] != null) _fromUnit = '${prefill['from']}';
      if (prefill['to'] != null) _toUnit = '${prefill['to']}';
      if (prefill['extraPct'] != null) _extraPctStr = '${prefill['extraPct']}';
      if (prefill['feet'] != null) _feetStr = '${prefill['feet']}';
      if (prefill['inches'] != null) _inchStr = '${prefill['inches']}';
      if (prefill['weightKg'] != null) _weightStr = '${prefill['weightKg']}';
      if (prefill['heightCm'] != null) _heightStr = '${prefill['heightCm']}';
      if (prefill['price'] != null) _priceStr = '${prefill['price']}';
      if (prefill['discount'] != null) _discountStr = '${prefill['discount']}';
      if (prefill['birthDate'] is String) {
        final parsed = DateTime.tryParse(prefill['birthDate']! as String);
        if (parsed != null) _birthDate = parsed;
      }
    }
  }

  void _handleFingerKey(String key) {
    HapticFeedback.lightImpact();
    final conv = widget.viewModel.selectedConverter;

    String current;
    void Function(String) apply;

    if (conv == ConverterId.bmi) {
      if (_focused == _FieldTarget.secondary) {
        current = _heightStr;
        apply = (v) => _heightStr = v;
      } else {
        current = _weightStr;
        apply = (v) => _weightStr = v;
      }
    } else if (conv == ConverterId.discount) {
      if (_focused == _FieldTarget.secondary) {
        current = _discountStr;
        apply = (v) => _discountStr = v;
      } else if (_focused == _FieldTarget.tertiary) {
        current = _taxStr;
        apply = (v) => _taxStr = v;
      } else {
        current = _priceStr;
        apply = (v) => _priceStr = v;
      }
    } else if (conv == ConverterId.currency && _focused == _FieldTarget.secondary) {
      current = _extraPctStr;
      apply = (v) => _extraPctStr = v;
    } else if (conv == ConverterId.length && _focused == _FieldTarget.secondary) {
      current = _feetStr;
      apply = (v) => _feetStr = v;
    } else if (conv == ConverterId.length && _focused == _FieldTarget.tertiary) {
      current = _inchStr;
      apply = (v) => _inchStr = v;
    } else {
      current = _amountStr;
      apply = (v) => _amountStr = v;
    }

    setState(() {
      if (key == 'AC') {
        apply('0');
      } else if (key == 'BACK') {
        apply(current.length <= 1 ? '0' : current.substring(0, current.length - 1));
      } else if (key == '.') {
        if (!current.contains('.')) apply('$current.');
      } else if (key == '00') {
        apply(current == '0' ? '0' : '${current}00');
      } else {
        apply(current == '0' ? key : '$current$key');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.viewModel.selectedConverter;
    final meta = Converters.catalog.firstWhere(
      (c) => c.id == selected,
      orElse: () => Converters.catalog.first,
    );
    final units = Converters.unitsFor(selected);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 2, 18, 14),
      child: Column(
        children: [
          // Horizontal Converter Selector Pills
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: Converters.catalog.length,
              separatorBuilder: (_, __) => const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final item = Converters.catalog[index];
                final active = item.id == selected;
                return GestureDetector(
                  onTap: () => widget.viewModel.selectConverter(item.id),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: active
                          ? LinearGradient(colors: AppColors.chipGradient(item.accent))
                          : null,
                      color: active ? null : Colors.white.withValues(alpha: 0.88),
                      border: Border.all(color: Colors.white),
                      boxShadow: AppColors.keycapShadow,
                    ),
                    child: Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: active ? AppColors.slateNavy : AppColors.indigoSlate,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // Main Converter Card
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  if (units != null) _buildLinearCard(selected, meta, units),
                  if (selected == ConverterId.bmi) _buildBmiCard(),
                  if (selected == ConverterId.age) _buildAgeCard(context),
                  if (selected == ConverterId.discount) _buildDiscountCard(),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Voice Trigger Pill inside Convert Hub
          GestureDetector(
            onTap: () => widget.viewModel.openListening(seedPrompt: meta.voiceHint),
            child: Container(
              height: 44,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(colors: AppColors.voicePillGradient),
                border: Border.all(color: Colors.white),
                boxShadow: AppColors.keycapShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.mic_none_rounded, size: 17, color: AppColors.slateNavy),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Speak: “${meta.voiceHint}”',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (selected != ConverterId.age) ...[
            const SizedBox(height: 8),
            _buildMiniFingerKeypad(),
          ],
        ],
      ),
    );
  }

  Widget _buildLinearCard(
    ConverterId id,
    ConverterMeta meta,
    List<UnitOption> units,
  ) {
    final amount = double.tryParse(_amountStr) ?? 0;
    final extraPct = double.tryParse(_extraPctStr) ?? 0;

    final rawConverted = id == ConverterId.temperature
        ? Converters.convertTemperature(amount, _fromUnit, _toUnit)
        : Converters.convertLinear(amount, _fromUnit, _toUnit, units);
    final finalVal = id == ConverterId.currency
        ? rawConverted * (1 + extraPct / 100)
        : rawConverted;
    final toMeta = Converters.findUnit(units, _toUnit);

    final ft = double.tryParse(_feetStr) ?? 0;
    final inches = double.tryParse(_inchStr) ?? 0;
    final ftInCm = ft * 30.48 + inches * 2.54;

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _UnitDropdown(
                  label: 'From',
                  value: _fromUnit,
                  units: units,
                  onChanged: (v) => setState(() => _fromUnit = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16, left: 6, right: 6),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      final prev = _fromUnit;
                      _fromUnit = _toUnit;
                      _toUnit = prev;
                    });
                  },
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFEFF6FF),
                      border: Border.all(color: const Color(0xFFDBEAFE)),
                    ),
                    child: const Icon(
                      Icons.swap_horiz_rounded,
                      size: 18,
                      color: AppColors.cerulean,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _UnitDropdown(
                  label: 'To',
                  value: _toUnit,
                  units: units,
                  onChanged: (v) => setState(() => _toUnit = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _SelectableNumBox(
                  label: 'Amount (Finger / Voice)',
                  value: _amountStr,
                  selected: _focused == _FieldTarget.primary,
                  onTap: () => setState(() => _focused = _FieldTarget.primary),
                ),
              ),
              if (id == ConverterId.currency) ...[
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _SelectableNumBox(
                    label: '+ Tax / Tip %',
                    value: _extraPctStr,
                    selected: _focused == _FieldTarget.secondary,
                    onTap: () => setState(() => _focused = _FieldTarget.secondary),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          _ResultBanner(
            label: id == ConverterId.currency && extraPct > 0
                ? '${meta.title} Result (+$_extraPctStr%)'
                : '${meta.title} Result',
            value: id == ConverterId.currency
                ? MathEngine.formatCurrency(finalVal, symbol: toMeta?.symbol ?? '')
                : '${MathEngine.formatNumber(finalVal, maxDecimals: 4)} ${toMeta?.symbol ?? _toUnit}',
          ),
          if (id == ConverterId.length) ...[
            const SizedBox(height: 10),
            const Text(
              'Quick Height: Feet + Inches → cm',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedSlate,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _SelectableNumBox(
                    label: 'Feet',
                    value: _feetStr,
                    selected: _focused == _FieldTarget.secondary,
                    compact: true,
                    onTap: () => setState(() => _focused = _FieldTarget.secondary),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _SelectableNumBox(
                    label: 'Inches',
                    value: _inchStr,
                    selected: _focused == _FieldTarget.tertiary,
                    compact: true,
                    onTap: () => setState(() => _focused = _FieldTarget.tertiary),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.skyWash,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '= ${MathEngine.formatNumber(ftInCm, maxDecimals: 1)} cm',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0369A1),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBmiCard() {
    final weight = double.tryParse(_weightStr) ?? 70;
    final height = double.tryParse(_heightStr) ?? 175;
    final bmi = Converters.calculateBmi(weight, height);
    final pct = ((bmi.bmi - 14) / 24).clamp(0.04, 0.96);

    return _GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SelectableNumBox(
                  label: 'Weight (kg)',
                  value: _weightStr,
                  selected: _focused == _FieldTarget.primary,
                  onTap: () => setState(() => _focused = _FieldTarget.primary),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SelectableNumBox(
                  label: 'Height (cm)',
                  value: _heightStr,
                  selected: _focused == _FieldTarget.secondary,
                  onTap: () => setState(() => _focused = _FieldTarget.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ResultBanner(
            label: 'Body Mass Index · ${bmi.category}',
            value: '${bmi.bmi.toStringAsFixed(1)} BMI',
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.centerLeft,
                      children: [
                        Container(
                          height: 10,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF7DD3FC),
                                Color(0xFF34D399),
                                Color(0xFFFBBF24),
                                Color(0xFFFB7185),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: constraints.maxWidth * pct - 7,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(color: AppColors.slateNavy, width: 3),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  'Healthy range: ${bmi.minIdealKg.toStringAsFixed(1)}–${bmi.maxIdealKg.toStringAsFixed(1)} kg',
                  style: const TextStyle(fontSize: 12, color: AppColors.indigoSlate),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgeCard(BuildContext context) {
    final age = Converters.calculateAge(_birthDate);
    final dobText =
        '${_birthDate.year}-${_birthDate.month.toString().padLeft(2, '0')}-${_birthDate.day.toString().padLeft(2, '0')}';

    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Date of Birth',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedSlate,
            ),
          ),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _birthDate,
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _birthDate = picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FBFF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2EEF9)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dobText,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slateNavy,
                    ),
                  ),
                  const Icon(Icons.calendar_month_rounded, color: AppColors.cerulean),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (age != null)
            _ResultBanner(
              label: 'Exact Age',
              value: '${age.years} yrs, ${age.months} mos, ${age.days} days',
              footer: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _TagChip('Total: ${age.totalDays} days', const Color(0xFFF1F6FC)),
                    _TagChip(
                      'Next birthday in ${age.nextBirthdayDays} days',
                      const Color(0xFFDCFCE7),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDiscountCard() {
    final price = double.tryParse(_priceStr) ?? 0;
    final discount = double.tryParse(_discountStr) ?? 0;
    final tax = double.tryParse(_taxStr) ?? 0;
    final saved = price * (discount / 100);
    final afterDisc = price - saved;
    final finalPrice = afterDisc * (1 + tax / 100);

    return _GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _SelectableNumBox(
                  label: 'Original Price',
                  value: _priceStr,
                  selected: _focused == _FieldTarget.primary,
                  onTap: () => setState(() => _focused = _FieldTarget.primary),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: _SelectableNumBox(
                  label: 'Discount %',
                  value: _discountStr,
                  selected: _focused == _FieldTarget.secondary,
                  onTap: () => setState(() => _focused = _FieldTarget.secondary),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: _SelectableNumBox(
                  label: 'Tax %',
                  value: _taxStr,
                  selected: _focused == _FieldTarget.tertiary,
                  onTap: () => setState(() => _focused = _FieldTarget.tertiary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ResultBanner(
            label: 'Final Sale Price (Save ${MathEngine.formatNumber(saved, maxDecimals: 2)})',
            value: MathEngine.formatNumber(finalPrice, maxDecimals: 2),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniFingerKeypad() {
    const rows = [
      ['7', '8', '9', 'AC'],
      ['4', '5', '6', 'BACK'],
      ['1', '2', '3', '.'],
    ];

    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              for (var i = 0; i < row.length; i++) ...[
                if (i > 0) const SizedBox(width: 7),
                Expanded(
                  child: _MiniKey(
                    label: row[i],
                    isAccent: row[i] == 'AC' || row[i] == 'BACK',
                    onTap: () => _handleFingerKey(row[i]),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
        ],
        Row(
          children: [
            Expanded(
              child: _MiniKey(
                label: '0',
                onTap: () => _handleFingerKey('0'),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              flex: 3,
              child: _MiniKey(
                label: '00',
                onTap: () => _handleFingerKey('00'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
        boxShadow: AppColors.ambientCardShadow,
      ),
      child: child,
    );
  }
}

class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({
    required this.label,
    required this.value,
    required this.units,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<UnitOption> units;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = units.any((u) => u.code == value) ? value : units.first.code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.mutedSlate,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8FF),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2EEF9)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: safeValue,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.slateNavy,
              ),
              items: units.map((u) {
                return DropdownMenuItem<String>(
                  value: u.code,
                  child: Text(
                    '${u.flag != null ? '${u.flag} ' : ''}${u.code} · ${u.label}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SelectableNumBox extends StatelessWidget {
  const _SelectableNumBox({
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.mutedSlate,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: compact ? 8 : 10,
            ),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              color: selected ? Colors.white : const Color(0xFFF8FBFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.skyBright : const Color(0xFFE2EEF9),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 15 : 19,
                fontWeight: FontWeight.w600,
                color: AppColors.slateNavy,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({
    required this.label,
    required this.value,
    this.footer,
  });

  final String label;
  final String value;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF8FF), Color(0xFFECFDF5)],
        ),
        border: Border.all(
          color: const Color(0xFFBAE6FD).withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.cerulean,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppColors.slateNavy,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          if (footer != null) footer!,
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip(this.text, this.bg);

  final String text;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.slateNavy,
        ),
      ),
    );
  }
}

class _MiniKey extends StatelessWidget {
  const _MiniKey({
    required this.label,
    required this.onTap,
    this.isAccent = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isAccent ? AppColors.operatorSurface : Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.white),
          boxShadow: AppColors.keycapShadow,
        ),
        child: label == 'BACK'
            ? const Icon(Icons.backspace_outlined, size: 16, color: AppColors.cerulean)
            : Text(
                label,
                style: TextStyle(
                  fontSize: isAccent ? 14 : 17,
                  fontWeight: isAccent ? FontWeight.w600 : FontWeight.w500,
                  color: isAccent ? AppColors.cerulean : AppColors.slateNavy,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
      ),
    );
  }
}
