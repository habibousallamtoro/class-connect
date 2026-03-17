import 'package:flutter/material.dart';

class HoverableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  final Color? baseColor;
  final Color? hoverColor;
  final BorderRadius borderRadius;
  final EdgeInsets padding;

  const HoverableCard({
    super.key,
    required this.child,
    this.onTap,
    this.baseColor,
    this.hoverColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.padding = const EdgeInsets.all(0),
  });

  @override
  State<HoverableCard> createState() => _HoverableCardState();
}

class _HoverableCardState extends State<HoverableCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hovered = _hover;

    final base = widget.baseColor ?? cs.surface;
    final hov = widget.hoverColor ?? cs.surface;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: hovered ? hov : base,
          borderRadius: widget.borderRadius,
          border: Border.all(color: cs.outline.withOpacity(.85)),
          boxShadow: [
            BoxShadow(
              blurRadius: hovered ? 22 : 14,
              offset: const Offset(0, 10),
              color: Colors.black.withOpacity(hovered ? 0.08 : 0.06),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: widget.borderRadius,
            onTap: widget.onTap,
            child: Padding(
              padding: widget.padding,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 160),
                scale: hovered ? 1.008 : 1.0,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}