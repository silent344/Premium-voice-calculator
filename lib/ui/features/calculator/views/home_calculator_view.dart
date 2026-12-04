import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../../../domain/models/calculator_models.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/calculator_view_model.dart';

class HomeCalculatorView extends StatelessWidget {
  const HomeCalculatorView({super.key, required this.viewModel});

  final CalculatorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final resultText = viewModel.result;
    final resultFontSize = resultText.length > 13
        ? 28.0
        : resultText.length > 8
            ? 36.0
            : 48.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      child: Column(
        children: [
          // Frosted Display Card
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 156),
            padding: const EdgeInsets.fromLTRB(16, 14, 18, 16),
            decoration: BoxDecoration(
              color: AppColors.porcelain.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white, width: 1.4),
              boxShadow: AppColors.ambientCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Spoken prompt pill
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => viewModel.openListening(
                      seedPrompt: viewModel.spokenPrompt,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE7F4FF), Color(0xFFECF9FF)],
                        ),
                        border: Border.all(
                          color: const Color(0xFFB3E5FC).withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.mic_none_rounded,
                            size: 16,
                            color: Color(0xFF0369A1),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              viewModel.spokenPrompt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.slateNavy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Expression + Result
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      viewModel.expression,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mutedSlate,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      resultText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: resultFontSize,
                        height: 1.08,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -1.2,
                        color: AppColors.slateNavy,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Hero Floating Voice Pill (Voice mode) OR Scientific strip (Standard mode)
          if (viewModel.activeTab == AppTab.standard)
            Row(
              children: ['√(', '(', ')', '^', '%'].map((fn) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _MiniSciButton(
                      label: fn,
                      onTap: () => viewModel.pressKey(fn),
                    ),
                  ),
                );
              }).toList(),
            )
          else
            _GlowingVoicePill(
              onTap: () => viewModel.openListening(),
            ),

          const SizedBox(height: 12),

          // 4x5 Tactile Squircle Keypad
          Expanded(
            child: Column(
              children: [
                _buildRow([
                  _KeySpec.utility('AC'),
                  _KeySpec.utility('+/-'),
                  _KeySpec.utility('%'),
                  _KeySpec.operator('÷', Icons.percent), // custom glyph below
                ]),
                const SizedBox(height: 10),
                _buildRow([
                  _KeySpec.digit('7'),
                  _KeySpec.digit('8'),
                  _KeySpec.digit('9'),
                  _KeySpec.operator('×', Icons.close_rounded),
                ]),
                const SizedBox(height: 10),
                _buildRow([
                  _KeySpec.digit('4'),
                  _KeySpec.digit('5'),
                  _KeySpec.digit('6'),
                  _KeySpec.operator('−', Icons.remove_rounded),
                ]),
                const SizedBox(height: 10),
                _buildRow([
                  _KeySpec.digit('1'),
                  _KeySpec.digit('2'),
                  _KeySpec.digit('3'),
                  _KeySpec.operator('+', Icons.add_rounded),
                ]),
                const SizedBox(height: 10),
                _buildRow([
                  _KeySpec.digit('0'),
                  _KeySpec.digit('.'),
                  _KeySpec.backspace(),
                  _KeySpec.equals(),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(List<_KeySpec> keys) {
    return Expanded(
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _SquircleKeyButton(
                spec: keys[i],
                onTap: () {
                  HapticFeedback.lightImpact();
                  viewModel.pressKey(keys[i].value);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GlowingVoicePill extends StatefulWidget {
  const _GlowingVoicePill({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_GlowingVoicePill> createState() => _GlowingVoicePillState();
}

class _GlowingVoicePillState extends State<_GlowingVoicePill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const heightsLeft = [7.0, 12.0, 16.0, 10.0];
    const heightsRight = [10.0, 16.0, 12.0, 7.0];

    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        widget.onTap();
      },
      child: Container(
        height: 54,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: const LinearGradient(
            begin: Alignment(-0.9, -0.2),
            end: Alignment(0.9, 0.2),
            colors: AppColors.voicePillGradient,
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.94),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.skyBright.withValues(alpha: 0.24),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
            BoxShadow(
              color: AppColors.periwinkle.withValues(alpha: 0.18),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: AnimatedBuilder(
          animation: _waveCtrl,
          builder: (context, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildBars(heightsLeft, _waveCtrl.value),
                  const SizedBox(width: 6),
                  const Icon(Icons.mic_none_rounded, size: 19, color: AppColors.slateNavy),
                  const SizedBox(width: 6),
                  _buildBars(heightsRight, 1.0 - _waveCtrl.value),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Tap or say ‘Hey Calc’',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateNavy,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBars(List<double> baseHeights, double t) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < baseHeights.length; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 1.3),
            width: 2.5,
            height: baseHeights[i] * (0.72 + 0.42 * ((t + i * 0.2) % 1.0)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.cyanAccent, Color(0xFF6366F1)],
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniSciButton extends StatelessWidget {
  const _MiniSciButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.operatorSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white),
          boxShadow: AppColors.keycapShadow,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.cerulean,
          ),
        ),
      ),
    );
  }
}

enum _KeyKind { digit, utility, operator, backspace, equals }

class _KeySpec {
  const _KeySpec._(this.value, this.kind, {this.icon});

  factory _KeySpec.digit(String v) => _KeySpec._(v, _KeyKind.digit);
  factory _KeySpec.utility(String v) => _KeySpec._(v, _KeyKind.utility);
  factory _KeySpec.operator(String v, IconData icon) =>
      _KeySpec._(v, _KeyKind.operator, icon: icon);
  factory _KeySpec.backspace() =>
      const _KeySpec._('BACK', _KeyKind.backspace, icon: Icons.backspace_outlined);
  factory _KeySpec.equals() => const _KeySpec._('=', _KeyKind.equals);

  final String value;
  final _KeyKind kind;
  final IconData? icon;
}

class _SquircleKeyButton extends StatelessWidget {
  const _SquircleKeyButton({required this.spec, required this.onTap});

  final _KeySpec spec;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEquals = spec.kind == _KeyKind.equals;
    final isOperator = spec.kind == _KeyKind.operator;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: (!isEquals && !isOperator)
              ? AppColors.porcelain.withValues(alpha: 0.96)
              : null,
          gradient: isEquals
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.equalsGradient,
                )
              : isOperator
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.operatorSurface,
                        AppColors.operatorSurfaceEnd,
                      ],
                    )
                  : null,
          border: Border.all(
            color: isEquals
                ? Colors.white.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.98),
          ),
          boxShadow: isEquals
              ? [
                  BoxShadow(
                    color: AppColors.aquaMint.withValues(alpha: 0.30),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : AppColors.keycapShadow,
        ),
        alignment: Alignment.center,
        child: _buildLabel(),
      ),
    );
  }

  Widget _buildLabel() {
    if (spec.kind == _KeyKind.backspace) {
      return const Icon(
        Icons.backspace_outlined,
        size: 21,
        color: AppColors.slateNavy,
      );
    }
    if (spec.kind == _KeyKind.operator && spec.value != '÷') {
      return Icon(spec.icon, size: 24, color: AppColors.cerulean);
    }
    if (spec.kind == _KeyKind.equals) {
      return const Text(
        '=',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      );
    }
    return Text(
      spec.value,
      style: TextStyle(
        fontSize: spec.kind == _KeyKind.utility ? 19 : 23,
        fontWeight: FontWeight.w500,
        color: spec.kind == _KeyKind.operator
            ? AppColors.cerulean
            : AppColors.slateNavy,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
