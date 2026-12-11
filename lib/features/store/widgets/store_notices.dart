import 'package:flutter/material.dart';

import 'package:lakra_launcher/shared/animations/pulse.dart';
import 'package:lakra_launcher/shared/widgets/empty_state.dart';
import 'package:lakra_launcher/shared/widgets/grit_button.dart';
import 'package:lakra_launcher/theme/components/store_style.dart';
import 'package:lakra_launcher/theme/typography.dart';

/// Texto que parpadea mientras llega el catálogo.
class StoreLoading extends StatelessWidget {
  const StoreLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Pulse(
        child: Text(
          'ABRIENDO LA TIENDA…',
          style: TextStyle(
            fontFamily: LakraFonts.poster,
            fontWeight: FontWeight.w900,
            fontSize: 28,
            letterSpacing: 3,
            color: StoreStyle.spinner,
          ),
        ),
      ),
    );
  }
}

/// Aviso de error o de búsqueda sin resultados.
class StoreMessage extends StatelessWidget {
  const StoreMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmptyState(icon: icon, title: title, detail: detail),
          if (onRetry != null)
            GritButton(
              tooltip: 'Reintentar',
              label: 'REINTENTAR',
              onPressed: onRetry,
              size: 40,
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
