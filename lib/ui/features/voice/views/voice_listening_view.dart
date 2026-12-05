import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/aurora_wave_orb.dart';
import '../../calculator/view_models/calculator_view_model.dart';

class VoiceListeningView extends StatefulWidget {
  const VoiceListeningView({super.key, required this.viewModel});

  final CalculatorViewModel viewModel;

  @override
  State<VoiceListeningView> createState() => _VoiceListeningViewState();
}

class _VoiceListeningViewState extends State<VoiceListeningView> {
  final TextEditingController _commandController = TextEditingController();

  static const List<String> _samplePrompts = [
    'Fifteen percent tip on two hundred forty dollars, split by four',
    'Convert 150 USD to Euros and add 10%',
    '5 feet 8 inches in cm',
    'BMI for 70 kg and 175 cm',
    '25% discount on 2400',
    'Age born 15 August 1998',
    '1200 sq ft to sq meters',
    '512 MB to GB',
  ];

  @override
  void dispose() {
    _commandController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parsed = widget.viewModel.currentVoiceOutput;
    final paused = widget.viewModel.isPaused;

    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.55, -0.7),
          radius: 1.25,
          colors: [
            Color(0xFFCFFAFE),
            Color(0xFFEDE9FE),
            Colors.white,
          ],
          stops: [0.0, 0.36, 0.72],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final orbHeight = (constraints.maxHeight * 0.22).clamp(112.0, 176.0);
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
            // Top "Listening..." Pill + Help Guide Shortcut
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 36),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0).withValues(alpha: 0.8),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.skyBright.withValues(alpha: 0.14),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          paused ? 'Paused' : 'Listening...',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.slateNavy,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: paused ? const Color(0xFF94A3B8) : const Color(0xFF22D3EE),
                            boxShadow: paused
                                ? null
                                : [
                                    BoxShadow(
                                      color: const Color(0xFF22D3EE).withValues(alpha: 0.85),
                                      blurRadius: 8,
                                    ),
                                  ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.viewModel.openGuide,
                    child: Tooltip(
                      message: 'How to speak commands',
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.9),
                          border: Border.all(color: Colors.white),
                          boxShadow: AppColors.keycapShadow,
                        ),
                        child: const Icon(
                          Icons.help_outline_rounded,
                          size: 18,
                          color: AppColors.cerulean,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Flowing Pastel Aurora Wave + Glowing Iridescent Orb
            AuroraWaveOrb(
              soundLevel: widget.viewModel.soundLevel,
              isPaused: paused,
              height: orbHeight,
            ),

            // Live Transcription Card + Suggestion Pills + Bottom Controls
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: AppColors.ambientCardShadow,
                    ),
                    child: Column(
                      children: [
                        Text(
                          parsed.transcript,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16.5,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: AppColors.slateNavy,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDF3FA),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            parsed.parsedExpression,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF334155),
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          parsed.resultDisplay,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                            color: AppColors.slateNavy,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Quick text fallback input
                        Container(
                          padding: const EdgeInsets.fromLTRB(12, 3, 5, 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F9FF),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: const Color(0xFFE2ECF8)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commandController,
                                  style: const TextStyle(fontSize: 12.5),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    border: InputBorder.none,
                                    hintText: 'Or type command (e.g. 5 ft 8 in to cm)...',
                                    hintStyle: TextStyle(
                                      color: Color(0xFF94A3B8),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  onSubmitted: (val) {
                                    widget.viewModel.submitTypedVoiceCommand(val);
                                    _commandController.clear();
                                  },
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  widget.viewModel.submitTypedVoiceCommand(
                                    _commandController.text,
                                  );
                                  _commandController.clear();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: const LinearGradient(
                                      colors: AppColors.aquaMicGradient,
                                    ),
                                  ),
                                  child: const Text(
                                    'Run',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () {
                                  _commandController.clear();
                                  widget.viewModel.clearListeningTranscript();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    color: const Color(0xFFE2ECF8),
                                  ),
                                  child: const Text(
                                    'Clear',
                                    style: TextStyle(
                                      color: AppColors.indigoSlate,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Quick sample command strip
                  SizedBox(
                    height: 30,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _samplePrompts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final sample = _samplePrompts[index];
                        return GestureDetector(
                          onTap: () => widget.viewModel.submitTypedVoiceCommand(sample),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: const Color(0xFFE2EDF9)),
                            ),
                            child: Text(
                              sample,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.indigoSlate,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 2x2 Pastel Quick Suggestion Chips
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    mainAxisExtent: 38,
                    children: parsed.suggestions.map((chip) {
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.viewModel.handleSuggestionTap(chip);
                        },
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              colors: AppColors.chipGradient(chip.tone),
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          child: Text(
                            chip.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slateNavy,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 14),

                  // Bottom Circular Pause / Aqua Mic Confirm / Cancel Dock
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CircleCtrlButton(
                        icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                        onTap: widget.viewModel.togglePauseListening,
                      ),
                      const SizedBox(width: 34),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          widget.viewModel.confirmVoiceResult();
                        },
                        child: Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: AppColors.aquaMicGradient,
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.78),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.skyBright.withValues(alpha: 0.16),
                                spreadRadius: 7,
                              ),
                              BoxShadow(
                                color: AppColors.aquaBright.withValues(alpha: 0.42),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.mic_none_rounded,
                            color: Colors.white,
                            size: 27,
                          ),
                        ),
                      ),
                      const SizedBox(width: 34),
                      _CircleCtrlButton(
                        icon: Icons.close_rounded,
                        onTap: widget.viewModel.closeOverlay,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CircleCtrlButton extends StatelessWidget {
  const _CircleCtrlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: Colors.white),
          boxShadow: [
            BoxShadow(
              color: AppColors.slateNavy.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.slateNavy, size: 22),
      ),
    );
  }
}
