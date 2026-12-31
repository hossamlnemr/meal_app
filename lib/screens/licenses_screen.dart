import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meal_app/data/photo_credits.dart';
import 'package:meal_app/providers/locale_provider.dart';

class LicensesScreen extends ConsumerWidget {
  const LicensesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('licenses', ref))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(tr('licenses_intro', ref),
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.description_outlined),
            label: Text(tr('open_source_licenses', ref)),
            onPressed: () => showLicensePage(
              context: context,
              applicationName: tr('app_title', ref),
              applicationVersion: '1.0.0',
            ),
          ),
          const SizedBox(height: 24),
          Text(tr('photo_credits', ref),
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(tr('photo_credits_note', ref),
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          for (final credit in photoCredits)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(credit.dish),
              subtitle: Text('${credit.author} • ${credit.license}'),
            ),
        ],
      ),
    );
  }
}
