import 'package:flutter/material.dart';

import 'package:lakra_launcher/theme/components/store_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Caja de búsqueda de la tienda: solo una línea inferior.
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
      height: 40,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: StoreStyle.searchLine)),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        cursorColor: StoreStyle.searchCursor,
        style: TextStyle(
          fontFamily: LakraFonts.label,
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: StoreStyle.searchInk,
        ),
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          hintText: 'Buscar en $sourceName…',
          hintStyle: TextStyle(
            fontFamily: LakraFonts.label,
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: StoreStyle.searchHint,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: StoreStyle.searchHint,
          ),
        ),
      ),
    );
  }
}
