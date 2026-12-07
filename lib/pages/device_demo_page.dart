import 'package:flutter/material.dart';

import '../cloud_config.dart';

/// Kerangka awal halaman Device Demo (Praktik 1).
/// Fitur kamera, GPS, draft, upload, dan sensor akan ditambahkan bertahap.
class DeviceDemoPage extends StatelessWidget {
  const DeviceDemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder · Device Demo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          CloudConfig.enabled
              ? 'Mode: lokal + Supabase (tanpa Worksheet 9)'
              : 'Mode: lokal/offline (Supabase belum dikonfigurasi)',
        ),
      ),
    );
  }
}
