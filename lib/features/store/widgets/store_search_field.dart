import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/store_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Caja de búsqueda de la tienda.
class StoreSearchField extends StatelessWidget {
  const StoreSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.sourceName,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String sourceName;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 42,
      decoration: BoxDecoration(
        color: StoreStyle.searchBackground,
        border: Border.all(color: StoreStyle.searchInk, width: 2),
        boxShadow: const [
          BoxShadow(color: StoreStyle.searchInk, offset: Offset(3, 3)),
        ],
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        cursorColor: StoreStyle.searchCursor,
        style: const TextStyle(
          fontFamily: LakraFonts.marker,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: StoreStyle.searchInk,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 11),
          hintText: 'Buscar en $sourceName…',
          hintStyle: const TextStyle(
            fontFamily: LakraFonts.marker,
            fontSize: 18,
            color: StoreStyle.searchHint,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: StoreStyle.searchInk,
          ),
        ),
      ),
    );
  }
}
