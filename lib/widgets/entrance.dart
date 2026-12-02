import 'package:flutter/material.dart';

/// Fades and slides [child] in, driven by a shared [animation] so sections
/// can be staggered without timers.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.animation,
    required this.index,
    required this.child,
    this.count = 7,
  });

  final Animation<double> animation;
  final int index;
  final int count;
  final Widget child;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn> {
  late final CurvedAnimation _curved;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    final start = (widget.index / (widget.count + 2)).clamp(0.0, 1.0);
    final end = (start + 0.45).clamp(0.0, 1.0);
    _curved = CurvedAnimation(
      parent: widget.animation,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    _offset = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(_curved);
  }

  @override
  void dispose() {
    _curved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curved,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}
