import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lakra_launcher/app/lakra_launcher_app.dart';
import 'package:lakra_launcher/app/launch_options.dart';
import 'package:lakra_launcher/app/window_setup.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  LaunchOptions.startHidden = args.contains(LaunchOptions.hiddenFlag);
  LaunchOptions.isPortable = args.contains(LaunchOptions.portableFlag);
  LaunchOptions.portableExePath = LaunchOptions.portableExeFrom(args);
  await setUpWindow();
  runApp(const ProviderScope(child: LakraLauncherApp()));
}
