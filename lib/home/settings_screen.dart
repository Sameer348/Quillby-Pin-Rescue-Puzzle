import 'package:flutter/material.dart';

import '../legal.dart';
import '../save.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.save});
  final Save save;

  Future<void> _reset(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset progress?'),
        content: const Text('All levels, acorns and repairs will be erased. This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep my progress')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Erase')),
        ],
      ),
    );
    if (yes ?? false) save.reset();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListenableBuilder(
      listenable: save,
      builder: (context, _) => ListView(
        children: [
          SwitchListTile(title: const Text('Music'), value: save.music, onChanged: (v) => save.setSound(music: v)),
          SwitchListTile(title: const Text('Sounds'), value: save.sounds, onChanged: (v) => save.setSound(sounds: v)),
          SwitchListTile(title: const Text('Vibration'), value: save.buzz, onChanged: (v) => save.setSound(buzz: v)),
          const Divider(),
          for (final (title, parts) in const [('Privacy Policy', privacyPolicy), ('Terms of Use', terms)])
            ListTile(
              title: Text(title),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LegalScreen(title: title, parts: parts))),
            ),
          ListTile(
            title: const Text('Licenses'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showLicensePage(context: context, applicationName: appTitle),
          ),
          const Divider(),
          ListTile(title: const Text('Reset progress'), onTap: () => _reset(context)),
        ],
      ),
    ),
  );
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key, required this.title, required this.parts});
  final String title;
  final List<(String, String)> parts;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SelectionArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          const Text('$appTitle\nEffective date: $legalDate'),
          for (final (head, body) in parts) ...[
            const SizedBox(height: 20),
            Text(head, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(body, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ],
      ),
    ),
  );
}
