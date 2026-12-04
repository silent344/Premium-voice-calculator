import 'package:material_ui/material_ui.dart';
import '../../../../domain/models/calculator_models.dart';
import '../../../core/theme/app_theme.dart';
import '../../calculator/view_models/calculator_view_model.dart';

class VoiceHistoryView extends StatelessWidget {
  const VoiceHistoryView({super.key, required this.viewModel});

  final CalculatorViewModel viewModel;

  static const List<String> _filters = [
    'All',
    'Currency',
    'Tips',
    'Pinned',
    'Math',
    'Converters',
  ];

  @override
  Widget build(BuildContext context) {
    final items = viewModel.filteredHistory;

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
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
                  child: Text(
                    'Voice History',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                      color: AppColors.slateNavy,
                    ),
                  ),
                ),

                // Search Pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.cyanAccent.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: viewModel.setHistoryQuery,
                      style: const TextStyle(fontSize: 14, color: AppColors.slateNavy),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        icon: Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
                        hintText: 'Search voice calculations...',
                        hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                      ),
                    ),
                  ),
                ),

                // Pastel Filter Chips
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: _filters.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final tab = _filters[index];
                      final isActive = viewModel.historyFilter == tab;
                      return GestureDetector(
                        onTap: () => viewModel.setHistoryFilter(tab),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: isActive
                                ? const LinearGradient(
                                    colors: [Color(0xFF7DD3FC), Color(0xFF60A5FA)],
                                  )
                                : null,
                            color: isActive
                                ? null
                                : (tab == 'Pinned'
                                    ? const Color(0xFFE0F2FE)
                                    : const Color(0xFFD1FAE5)),
                          ),
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                              color: AppColors.slateNavy,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 14),

                // Connected Timeline List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                    itemCount: items.isEmpty ? 1 : items.length,
                    itemBuilder: (context, index) {
                      if (items.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Text(
                            'No matching voice calculations yet. Tap the glowing mic below to speak one!',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.mutedSlate),
                          ),
                        );
                      }
                      final item = items[index];
                      final isLast = index == items.length - 1;
                      return _TimelineHistoryCard(
                        item: item,
                        showConnector: !isLast,
                        onReuse: () => viewModel.reuseHistoryItem(item),
                        onTogglePin: () => viewModel.togglePin(item.id),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Bottom Floating Frosted Capsule Dock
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
                      onPressed: () => viewModel.openListening(),
                      icon: const Icon(Icons.graphic_eq_rounded, color: AppColors.mutedSlate),
                      tooltip: 'Voice waveform',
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

class _TimelineHistoryCard extends StatelessWidget {
  const _TimelineHistoryCard({
    required this.item,
    required this.showConnector,
    required this.onReuse,
    required this.onTogglePin,
  });

  final HistoryItem item;
  final bool showConnector;
  final VoidCallback onReuse;
  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (showConnector)
          Positioned(
            left: 36,
            top: 56,
            bottom: -14,
            child: Container(
              width: 2.5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFBAE6FD), Color(0x80BAE6FD)],
                ),
              ),
            ),
          ),
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white),
            boxShadow: AppColors.ambientCardShadow,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: AppColors.badgeGradient(item.badgeColor),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.badgeGradient(item.badgeColor).last.withValues(alpha: 0.34),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.mic_none_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '“${item.quote}”',
                      style: const TextStyle(
                        fontSize: 14.5,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: AppColors.slateNavy,
                      ),
                    ),
                    if (item.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: item.tags.map((tag) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F6FC),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              tag.flag != null ? '${tag.flag} ${tag.label}' : tag.label,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slateNavy,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Text(
                      item.resultText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slateNavy,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _ActionPill(
                            label: 'Re-use',
                            active: false,
                            onTap: onReuse,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _ActionPill(
                            label: item.pinned ? 'Pinned' : 'Pin',
                            active: item.pinned,
                            onTap: onTogglePin,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFDBEAFE) : const Color(0xFFF3F7FD),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE6EFF9)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
            color: active ? const Color(0xFF0369A1) : AppColors.slateNavy,
          ),
        ),
      ),
    );
  }
}
