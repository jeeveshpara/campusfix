// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Respects system accessibility settings while giving CampusFix crisp,
/// deterministic entrance motion (`fade + subtle upward slide`).
class AnimatedEntrance extends StatelessWidget {
  const AnimatedEntrance({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 280),
    this.offsetY = 12,
  });

  final Widget child;
  final Duration duration;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * offsetY),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Interactive surface wrapper adding subtle pointer hover lift and border glow
/// on desktop/web while preserving native Material ripple feedback on touch.
class HoverLiftCard extends StatefulWidget {
  const HoverLiftCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 16,
    this.accentColor,
    this.backgroundColor,
    this.borderColor,
    this.padding,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color? accentColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final EdgeInsetsGeometry? padding;

  @override
  State<HoverLiftCard> createState() => _HoverLiftCardState();
}

class _HoverLiftCardState extends State<HoverLiftCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final accent = widget.accentColor ?? scheme.primary;
    final baseBorder =
        widget.borderColor ??
        (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));
    final surface = widget.backgroundColor ?? scheme.surface;
    final radius = BorderRadius.circular(widget.borderRadius);

    final decorated = AnimatedContainer(
      duration: disableMotion
          ? Duration.zero
          : const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      transform: (!disableMotion && _hovered && widget.onTap != null)
          ? Matrix4.translationValues(0, -2, 0)
          : Matrix4.identity(),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: radius,
        border: Border.all(
          color: _hovered && widget.onTap != null
              ? accent.withValues(alpha: 0.48)
              : baseBorder,
        ),
        boxShadow: _hovered && widget.onTap != null && !isDark
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.09),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : const [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: widget.onTap != null
            ? InkWell(
                onTap: widget.onTap,
                borderRadius: radius,
                child: widget.padding != null
                    ? Padding(padding: widget.padding!, child: widget.child)
                    : widget.child,
              )
            : (widget.padding != null
                  ? Padding(padding: widget.padding!, child: widget.child)
                  : widget.child),
      ),
    );

    return MouseRegion(
      onEnter: (_) {
        if (!_hovered) setState(() => _hovered = true);
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: decorated,
    );
  }
}

/// Preserves scroll/form state of all indexed tabs like [IndexedStack] while
/// adding a subtle fade + micro-slide transition on tab changes.
class AnimatedFadeIndexedStack extends StatelessWidget {
  const AnimatedFadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
    this.duration = const Duration(milliseconds: 210),
  });

  final int index;
  final List<Widget> children;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final effectiveDuration = disableMotion ? Duration.zero : duration;

    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < children.length; i++)
          _IndexedTabPane(
            active: i == index,
            duration: effectiveDuration,
            child: children[i],
          ),
      ],
    );
  }
}

class _IndexedTabPane extends StatelessWidget {
  const _IndexedTabPane({
    required this.active,
    required this.duration,
    required this.child,
  });

  final bool active;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !active,
      child: TickerMode(
        enabled: active,
        child: Offstage(
          offstage: !active,
          child: AnimatedOpacity(
            opacity: active ? 1 : 0,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: child,
          ),
        ),
      ),
    );
  }
}
