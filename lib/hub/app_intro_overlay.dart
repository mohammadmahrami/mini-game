import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';

/// Short (~1.1s) animated cold-start intro overlay with soft fade & scale
/// of the Mini Game emblem and title. Removes itself cleanly on completion.
class AppIntroOverlay extends StatefulWidget {
  const AppIntroOverlay({
    super.key,
    required this.onCompleted,
  });

  final VoidCallback onCompleted;

  @override
  State<AppIntroOverlay> createState() => _AppIntroOverlayState();
}

class _AppIntroOverlayState extends State<AppIntroOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _fadeIn;
  late final Animation<double> _fadeOut;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _scale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _fadeIn = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _fadeOut = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.75, 1.0, curve: Curves.easeIn),
      ),
    );
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.onCompleted();
      }
    });
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppThemeScope.colorsOf(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        return IgnorePointer(
          ignoring: _ctrl.value > 0.8,
          child: Opacity(
            opacity: _fadeOut.value,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.1,
                  colors: [c.bgTop, c.bgBottom],
                ),
              ),
              child: Center(
                child: Opacity(
                  opacity: _fadeIn.value,
                  child: Transform.scale(
                    scale: _scale.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 78,
                          height: 78,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [c.accentStrong, c.accent],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: c.accent.withValues(alpha: 0.42),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.extension_rounded,
                            color: c.onAccent,
                            size: 42,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          AppConfig.appName,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                            color: c.accentStrong,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'v${AppConfig.appVersion}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
