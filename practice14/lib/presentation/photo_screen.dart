import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class PhotoScreen extends StatefulWidget {
  const PhotoScreen({super.key});

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  File? _photo;
  String? _message;
  bool _showSettingsButton = false;

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    if (status.isPermanentlyDenied) {
      setState(() {
        _message = 'Camera access is blocked. Allow it in the app settings.';
        _showSettingsButton = true;
      });
      return;
    }
    if (!status.isGranted) {
      setState(() {
        _message = 'Camera permission denied. You can try again any time.';
        _showSettingsButton = false;
      });
      return;
    }

    final picked = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 1080,
    );
    if (!mounted || picked == null) return;
    setState(() {
      _photo = File(picked.path);
      _message = null;
      _showSettingsButton = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile photo')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 80,
                backgroundImage: _photo == null ? null : FileImage(_photo!),
                child:
                    _photo == null ? const Icon(Icons.person, size: 80) : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.photo_camera),
                label: const Text('Take photo'),
              ),
              if (_message != null) ...[
                const SizedBox(height: 16),
                Text(_message!, textAlign: TextAlign.center),
              ],
              if (_showSettingsButton)
                TextButton(
                  onPressed: openAppSettings,
                  child: const Text('Open settings'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
