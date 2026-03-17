import 'package:flutter/material.dart';

class HoverableCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  final Color baseColor;
  final Color hoverColor;
  final BorderRadius borderRadius;
  final EdgeInsets padding;

  const HoverableCard({
    super.key,
    required this.child,
    this.onTap,
    this.baseColor = Colors.white,
    this.hoverColor = const Color(0xFFF8FAFC),
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding = const EdgeInsets.all(0),
  });

  @override
  State<HoverableCard> createState() => _HoverableCardState();
}

class _HoverableCardState extends State<HoverableCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final hovered = _hover;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: hovered ? widget.hoverColor : widget.baseColor,
          borderRadius: widget.borderRadius,
          boxShadow: [
            BoxShadow(
              blurRadius: hovered ? 18 : 10,
              spreadRadius: 0,
              offset: const Offset(0, 6),
              color: Colors.black.withOpacity(hovered ? 0.10 : 0.06),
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
                scale: hovered ? 1.01 : 1.0,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}