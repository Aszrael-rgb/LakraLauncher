import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/header_style.dart';
import 'package:lakra_launcher/theme/motion.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Búsqueda de la cabecera; se ensancha al enfocarla.
class HeaderSearch extends StatelessWidget {
  const HeaderSearch({
    super.key,
    required this.compact,
    required this.controller,
    required this.focusNode,
    required this.hasQuery,
    required this.onChanged,
    required this.onSubmitted,
    required this.onKeyboard,
    required this.onClear,
  });

  final bool compact;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onKeyboard;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: focusNode,
      builder: (context, child) {
        final focused = focusNode.hasFocus;
        final target = compact
            ? (focused ? 210.0 : 150.0)
            : (focused ? 340.0 : 230.0);
        return TweenAnimationBuilder<double>(
          tween: Tween(end: target),
          duration: Motion.medium,
          curve: Curves.easeOutCubic,
          builder: (context, width, _) => SizedBox(
            width: width,
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: focused ? HeaderStyle.accent : HeaderStyle.line,
                    width: focused ? 2 : 1,
                  ),
                ),
              ),
              child: child,
            ),
          ),
        );
      },
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        cursorColor: HeaderStyle.accent,
        style: TextStyle(
          fontFamily: LakraFonts.label,
          fontWeight: FontWeight.w600,
          fontSize: 15,
          letterSpacing: 1.2,
          color: HeaderStyle.text,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: HeaderStyle.muted,
          ),
          hintText: 'BUSCAR',
          hintStyle: TextStyle(
            fontFamily: LakraFonts.label,
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 2.5,
            color: HeaderStyle.muted,
          ),
          suffixIcon: compact
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Teclado en pantalla (X)',
                      onPressed: onKeyboard,
                      color: HeaderStyle.text,
                      icon: const Icon(Icons.keyboard_alt_outlined, size: 19),
                    ),
                    if (hasQuery)
                      IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: onClear,
                        color: HeaderStyle.text,
                        icon: const Icon(Icons.close_rounded, size: 19),
                      ),
                  ],
                ),
          suffixIconConstraints: const BoxConstraints(minWidth: 48),
        ),
      ),
    );
  }
}
