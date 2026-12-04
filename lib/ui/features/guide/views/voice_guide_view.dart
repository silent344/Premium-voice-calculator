import 'package:material_ui/material_ui.dart';
import '../../../../domain/models/calculator_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../calculator/view_models/calculator_view_model.dart';

class VoiceGuideView extends StatelessWidget {
  const VoiceGuideView({super.key, required this.viewModel});

  final CalculatorViewModel viewModel;

  static const List<_GuideCategory> _categories = [
    _GuideCategory(
      title: 'Everyday Math & Percentages',
      subtitle: 'Numbers, tax, powers & square roots',
      badgeColor: HistoryBadgeColor.sky,
      icon: Icons.calculate_outlined,
      examples: [
        'Calculate 1,250 plus 18% tax',
        'Square root of 1,440 times 5',
        'Monthly savings 450 times 12 months',
      ],
    ),
    _GuideCategory(
      title: 'Tips, Bills & Discounts',
      subtitle: 'Restaurant splits and sale prices',
      badgeColor: HistoryBadgeColor.coral,
      icon: Icons.local_offer_outlined,
      examples: [
        'Fifteen percent tip on two hundred forty dollars, split by four',
        '25% discount on 2400',
      ],
    ),
    _GuideCategory(
      title: 'Currency Conversion',
      subtitle: 'Convert money & add tax or tip in one phrase',
      badgeColor: HistoryBadgeColor.coral,
      icon: Icons.currency_exchange_rounded,
      examples: [
        'Convert 150 USD to Euros and add 10%',
        '500 USD to INR',
      ],
    ),
    _GuideCategory(
      title: 'Length, Area, Data, Weight & Temp',
      subtitle: 'Feet to cm, sq ft, MB/GB, pounds & °C/°F',
      badgeColor: HistoryBadgeColor.mint,
      icon: Icons.straighten_rounded,
      examples: [
        '5 feet 8 inches in cm',
        '1200 sq ft to sq meters',
        '512 MB to GB',
        '165 pounds to kg',
        '98.6 Fahrenheit to Celsius',
      ],
    ),
    _GuideCategory(
      title: 'BMI & Age Calculators',
      subtitle: 'Health index and exact age breakdown',
      badgeColor: HistoryBadgeColor.periwinkle,
      icon: Icons.favorite_border_rounded,
      examples: [
        'BMI for 70 kg and 175 cm',
        'Age born 15 August 1998',
      ],
    ),
  ];

  static const List<(String, String)> _keywords = [
    ('plus / add', '+'),
    ('minus / less', '−'),
    ('times', '×'),
    ('divided by', '÷'),
    ('percent', '%'),
    ('square root of', '√'),
    ('squared', '²'),
    ('to / in', 'Convert'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5F9FF), Color(0xFFF1F7FF)],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Voice Guide',
                              style: TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: AppColors.slateNavy,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'How to say & what to say · Tap any phrase to try',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.mutedSlate,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: viewModel.closeOverlay,
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: Colors.white),
                            boxShadow: AppColors.keycapShadow,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.slateNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Guide Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                    children: [
                      // How to Use Voice (3-step card)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFFFFFF), Color(0xFFF0F9FF)],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: Colors.white),
                          boxShadow: AppColors.ambientCardShadow,
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'How to Use Voice Commands',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slateNavy,
                              ),
                            ),
                            SizedBox(height: 10),
                            _StepRow(
                              step: '1',
                              title: 'Tap the glowing Voice Pill',
                              desc: 'Press “Tap or say ‘Hey Calc’” on Home or Convert.',
                              chipColors: [Color(0xFF7DD3FC), Color(0xFF38BDF8)],
                            ),
                            SizedBox(height: 8),
                            _StepRow(
                              step: '2',
                              title: 'Speak naturally',
                              desc: 'Say full sentences with numbers, %, units, or dates.',
                              chipColors: [Color(0xFF6EE7B7), Color(0xFF34D399)],
                            ),
                            SizedBox(height: 8),
                            _StepRow(
                              step: '3',
                              title: 'Tap the Aqua Mic to apply',
                              desc: 'Saves to History, or tap chips like “Add 8% tax”.',
                              chipColors: [Color(0xFFA5B4FC), Color(0xFF818CF8)],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Keywords Cheat-Sheet
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: Colors.white),
                          boxShadow: AppColors.ambientCardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Words You Can Say',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.slateNavy,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: _keywords.map((pair) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F6FC),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slateNavy,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: '“${pair.$1}” ',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        TextSpan(
                                          text: pair.$2,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.cerulean,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Text(
                        'What to Say (Tap an Example to Try)',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slateNavy,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Categorized Examples
                      for (final cat in _categories) ...[
                        _GuideCategoryCard(
                          category: cat,
                          onTryPhrase: (phrase) =>
                              viewModel.openListening(seedPrompt: phrase),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ],
            ),

            // Bottom Floating Capsule Dock
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cyanAccent.withValues(alpha: 0.14),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      onPressed: viewModel.openHistory,
                      icon: const Icon(Icons.history_rounded, color: AppColors.mutedSlate),
                      tooltip: 'Voice History',
                    ),
                    GestureDetector(
                      onTap: () => viewModel.openListening(),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(colors: AppColors.aquaMicGradient),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.aquaBright.withValues(alpha: 0.18),
                              spreadRadius: 5,
                            ),
                            BoxShadow(
                              color: AppColors.aquaBright.withValues(alpha: 0.36),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.mic_none_rounded, color: Colors.white),
                      ),
                    ),
                    IconButton(
                      onPressed: viewModel.closeOverlay,
                      icon: const Icon(Icons.apps_rounded, color: AppColors.mutedSlate),
                      tooltip: 'Return to keypad',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.title,
    required this.desc,
    required this.chipColors,
  });

  final String step;
  final String title;
  final String desc;
  final List<Color> chipColors;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: chipColors),
          ),
          child: Text(
            step,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slateNavy,
                ),
              ),
              Text(
                desc,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.mutedSlate,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuideCategory {
  const _GuideCategory({
    required this.title,
    required this.subtitle,
    required this.badgeColor,
    required this.icon,
    required this.examples,
  });

  final String title;
  final String subtitle;
  final HistoryBadgeColor badgeColor;
  final IconData icon;
  final List<String> examples;
}

class _GuideCategoryCard extends StatelessWidget {
  const _GuideCategoryCard({
    required this.category,
    required this.onTryPhrase,
  });

  final _GuideCategory category;
  final ValueChanged<String> onTryPhrase;

  @override
  Widget build(BuildContext context) {
    final badgeColors = AppColors.badgeGradient(category.badgeColor);
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
        boxShadow: AppColors.ambientCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: badgeColors),
                ),
                child: Icon(category.icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateNavy,
                      ),
                    ),
                    Text(
                      category.subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < category.examples.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            GestureDetector(
              onTap: () => onTryPhrase(category.examples[i]),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F9FF),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2EEF9)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.mic_none_rounded,
                      size: 15,
                      color: AppColors.cerulean,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '“${category.examples[i]}”',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.slateNavy,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.play_arrow_rounded,
                      size: 17,
                      color: AppColors.cerulean,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
