import 'package:flutter/material.dart';

/// path_provider has no web implementation; vault storage requires a real filesystem.
class WebUnsupportedApp extends StatelessWidget {
  const WebUnsupportedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Limage Vault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Not available in the browser',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                const Text(
                  'This app stores encrypted images in private app storage using '
                  'path_provider, which is not supported on Flutter Web. '
                  'Run on Android or Windows desktop instead:\n\n'
                  '• Android: flutter run -d <device_id> (USB/emulator)\n'
                  '• Windows: install Visual Studio "Desktop development with C++", '
                  'then flutter run -d windows',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
