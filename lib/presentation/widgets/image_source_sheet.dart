import 'package:flutter/material.dart';

enum ImageSourceChoice { camera, gallery, liveScan }

/// Bottom sheet offering the three ways to start a food recognition flow.
Future<ImageSourceChoice?> showImageSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSourceChoice>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Ambil dari Kamera'),
            onTap: () => Navigator.of(context).pop(ImageSourceChoice.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Pilih dari Galeri'),
            onTap: () => Navigator.of(context).pop(ImageSourceChoice.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.videocam),
            title: const Text('Scan Langsung'),
            onTap: () => Navigator.of(context).pop(ImageSourceChoice.liveScan),
          ),
        ],
      ),
    ),
  );
}
