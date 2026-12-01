import 'package:flutter_riverpod/flutter_riverpod.dart';

enum LauncherMode { desktop, bigPicture }

final launcherModeProvider = StateProvider<LauncherMode>(
  (ref) => LauncherMode.desktop,
);
