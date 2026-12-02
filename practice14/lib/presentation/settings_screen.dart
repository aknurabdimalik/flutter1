import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/dev_settings.dart';
import '../core/env.dart';
import 'about_screen.dart';
import 'photo_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.devSettings});

  final DevSettings devSettings;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _pickHost() async {
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('API host (debug only)'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Use the build value (Env.host)'),
          ),
          for (final host in DevSettings.presets)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, host),
              child: Text(host),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await widget.devSettings.setHostOverride(picked);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved. Restart the app to apply.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Profile photo'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const PhotoScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
            ),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.developer_mode),
              title: const Text('Developer: API host'),
              subtitle: Text(
                widget.devSettings.hostOverride ?? 'build value: ${Env.host}',
              ),
              onTap: _pickHost,
            ),
        ],
      ),
    );
  }
}
