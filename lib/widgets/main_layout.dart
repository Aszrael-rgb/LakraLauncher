import 'package:flutter/material.dart';

/// Marco de contenido: ocupa toda la ventana, sin margen transparente.
class MainLayout extends StatelessWidget {
  const MainLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
