import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Full-screen decrypted image view (pinch to zoom). No file written to disk.
class VaultImageViewerScreen extends StatelessWidget {
  const VaultImageViewerScreen({
    super.key,
    required this.loadBytes,
  });

  final Future<Uint8List> Function() loadBytes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: AppTheme.screenBackgroundGradient(scheme),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Photo'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(),
          ),
          flexibleSpace: Container(
            decoration: AppTheme.appBarGradient(scheme),
          ),
        ),
        body: FutureBuilder<Uint8List>(
          future: loadBytes(),
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return Center(
                child: CircularProgressIndicator(
                  color: scheme.primary.withValues(alpha: 0.8),
                  strokeWidth: 2,
                ),
              );
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image_outlined, size: 48, color: scheme.error),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load image',
                      style: TextStyle(color: scheme.onSurface.withValues(alpha: 0.8)),
                    ),
                  ],
                ),
              );
            }
            return InteractiveViewer(
              minScale: 0.35,
              maxScale: 5,
              boundaryMargin: const EdgeInsets.all(48),
              child: Center(
                child: Image.memory(
                  snapshot.data!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
