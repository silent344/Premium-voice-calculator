import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'domain/models/calculator_models.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/calculator/view_models/calculator_view_model.dart';
import 'ui/features/calculator/views/home_calculator_view.dart';
import 'ui/features/convert/views/convert_hub_view.dart';
import 'ui/features/guide/views/voice_guide_view.dart';
import 'ui/features/history/views/voice_history_view.dart';
import 'ui/features/voice/views/voice_listening_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  runApp(const VoiceCalculatorApp());
}

class VoiceCalculatorApp extends StatefulWidget {
  const VoiceCalculatorApp({super.key});

  @override
  State<VoiceCalculatorApp> createState() => _VoiceCalculatorAppState();
}

class _VoiceCalculatorAppState extends State<VoiceCalculatorApp> {
  final CalculatorViewModel _viewModel = CalculatorViewModel();

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hey Calc — Voice Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: VoiceCalculatorShell(viewModel: _viewModel),
    );
  }
}

class VoiceCalculatorShell extends StatelessWidget {
  const VoiceCalculatorShell({super.key, required this.viewModel});

  final CalculatorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          body: LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth > 520;
              final frameWidth = isDesktop ? 420.0 : constraints.maxWidth;
              final frameHeight = isDesktop
                  ? (constraints.maxHeight <= 680
                      ? constraints.maxHeight
                      : (constraints.maxHeight - 32).clamp(640.0, 860.0))
                  : constraints.maxHeight;

              final appShell = Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF6FAFF),
                      Color(0xFFF4F8FF),
                      Color(0xFFECFDF5),
                    ],
                    stops: [0.0, 0.58, 1.0],
                  ),
                ),
                child: Stack(
                  children: [
                    // Ambient soft sky-mint top radial glow
                    Positioned(
                      top: -60,
                      right: -40,
                      child: Container(
                        width: 240,
                        height: 240,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFCCFBF1).withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 80,
                      left: -60,
                      child: Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.skyWash.withValues(alpha: 0.55),
                        ),
                      ),
                    ),

                    // Main Shell (Standard / Voice / Convert)
                    SafeArea(
                      child: Column(
                        children: [
                          _TopNavRow(viewModel: viewModel),
                          Expanded(
                            child: viewModel.activeTab == AppTab.convert
                                ? ConvertHubView(viewModel: viewModel)
                                : HomeCalculatorView(viewModel: viewModel),
                          ),
                        ],
                      ),
                    ),

                    // Screen 3 Overlay: Smart Voice History
                    if (viewModel.overlay == ActiveOverlay.history)
                      Positioned.fill(
                        child: VoiceHistoryView(viewModel: viewModel),
                      ),

                    // Voice Guide Overlay: How to Say & What to Say
                    if (viewModel.overlay == ActiveOverlay.guide)
                      Positioned.fill(
                        child: VoiceGuideView(viewModel: viewModel),
                      ),

                    // Screen 2 Overlay: Active Voice Listening
                    if (viewModel.overlay == ActiveOverlay.listening)
                      Positioned.fill(
                        child: VoiceListeningView(viewModel: viewModel),
                      ),
                  ],
                ),
              );

              if (!isDesktop) return appShell;

              return Container(
                width: double.infinity,
                height: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF3F9FF),
                      Color(0xFFFFFFFF),
                      Color(0xFFEDF7FF),
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: frameWidth,
                  height: frameHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: Colors.white, width: 4),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cyanAccent.withValues(alpha: 0.14),
                        blurRadius: 48,
                        offset: const Offset(0, 20),
                      ),
                      BoxShadow(
                        color: AppColors.slateNavy.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: appShell,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TopNavRow extends StatelessWidget {
  const _TopNavRow({required this.viewModel});

  final CalculatorViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.segmentedTrack.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: 'Standard',
                    active: viewModel.activeTab == AppTab.standard,
                    onTap: () => viewModel.setTab(AppTab.standard),
                  ),
                  _TabPill(
                    label: 'Voice',
                    active: viewModel.activeTab == AppTab.voice,
                    onTap: () => viewModel.setTab(AppTab.voice),
                  ),
                  _TabPill(
                    label: 'Convert',
                    active: viewModel.activeTab == AppTab.convert,
                    onTap: () => viewModel.setTab(AppTab.convert),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: viewModel.openGuide,
            child: Tooltip(
              message: 'Voice Guide',
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.8),
                  border: Border.all(color: Colors.white),
                  boxShadow: AppColors.keycapShadow,
                ),
                child: const Icon(
                  Icons.help_outline_rounded,
                  size: 19,
                  color: AppColors.slateNavy,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: viewModel.openHistory,
            child: Tooltip(
              message: 'Voice History',
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.8),
                  border: Border.all(color: Colors.white),
                  boxShadow: AppColors.keycapShadow,
                ),
                child: const Icon(
                  Icons.history_rounded,
                  size: 19,
                  color: AppColors.slateNavy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.cyanAccent.withValues(alpha: 0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              color: active ? AppColors.cerulean : AppColors.indigoSlate,
            ),
          ),
        ),
      ),
    );
  }
}
