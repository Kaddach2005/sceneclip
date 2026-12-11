import 'package:flutter/material.dart';
import '../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final app = SceneClipApp.of(context);
    final isAr = app.locale.languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(t.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.t('language'), style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  RadioListTile<String>(
                    value: 'ar',
                    groupValue: app.locale.languageCode,
                    title: Text(t.t('arabic')),
                    onChanged: (v) => app.setLocale(const Locale('ar')),
                  ),
                  RadioListTile<String>(
                    value: 'en',
                    groupValue: app.locale.languageCode,
                    title: Text(t.t('english')),
                    onChanged: (v) => app.setLocale(const Locale('en')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.battery_alert_outlined),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t.t('huawei_guide'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(t.t('huawei_steps')),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withOpacity(0.4)),
                    ),
                    child: const SelectableText(
                      'Settings > Battery > App launch > SceneClip > Manage manually\n'
                      'ON: Auto-launch / Secondary launch / Run in background',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SceneClip MVP', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(t.t('export_note')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
