import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../ads/ad_manager.dart';
import '../../widgets/unified_banner_ad.dart';

/// A full-height destination that works with scrollable Android ad views.
class AdDiagnosticsScreen extends StatelessWidget {
  const AdDiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ads = context.watch<AdManager>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ad Diagnostics')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12),
          children: [
            for (final entry in ads.diagnostics.entries)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SelectableText('${entry.key}: ${entry.value}'),
              ),
            if (ads.canShowAds)
              const LayoutBuilder(builder: _buildSampleBanner),
          ],
        ),
      ),
    );
  }

  static Widget _buildSampleBanner(BuildContext context, BoxConstraints constraints) {
    if (constraints.maxWidth < 320) return const SizedBox.shrink();
    return const Center(child: UnifiedBannerAd(useGoogleSample: true));
  }
}
