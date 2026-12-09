import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/logo_badge.dart';

/// Branded launch screen. Shows the logo and wordmark on the teal gradient
/// for [duration], then fades into whatever [next] builds.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.next,
    this.duration = const Duration(seconds: 3),
  });

  final WidgetBuilder next;
  final Duration duration;

  static const Key splashKey = Key('splash-screen');

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Drives both the intro animation and the progress bar; when it completes
  // the splash is done, so there is no separate timer to cancel.
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    _progress
      ..addStatusListener(_onStatus)
      ..forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, _, _) => widget.next(context),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    // The intro plays over the first ~0.8 s regardless of total duration.
    final introEnd = (800 / widget.duration.inMilliseconds).clamp(0.05, 1.0);
    final intro = CurvedAnimation(
      parent: _progress,
      curve: Interval(0, introEnd, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(
      parent: _progress,
      curve: Interval(0, introEnd, curve: Curves.easeOut),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Scaffold(
        key: SplashScreen.splashKey,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark ? AppColors.heroDark : AppColors.heroLight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(),
                ScaleTransition(
                  scale: Tween(begin: 0.6, end: 1.0).animate(intro),
                  child: FadeTransition(
                    opacity: fade,
                    child: const LogoBadge(size: 104, inverted: true),
                  ),
                ),
                const SizedBox(height: Gap.l),
                FadeTransition(
                  opacity: fade,
                  child: Column(
                    children: [
                      Text(
                        'Tippora',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(height: Gap.xs),
                      Text(
                        'Split smart, tip right.',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Gap.xxl * 2,
                    0,
                    Gap.xxl * 2,
                    Gap.xxl,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: AnimatedBuilder(
                        animation: _progress,
                        builder: (context, _) => LinearProgressIndicator(
                          value: _progress.value,
                          minHeight: 4,
                          color: AppColors.amber,
                          backgroundColor: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
