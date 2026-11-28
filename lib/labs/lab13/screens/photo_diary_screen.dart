import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

import '../../../theme/app_theme.dart';
import '../models/diary_entry.dart';
import '../services/diary_storage.dart';
import '../services/location_service.dart';
import '../widgets/diary_tile.dart';
import '../widgets/location_card.dart';
import '../widgets/photo_preview.dart';

class PhotoDiaryScreen extends StatefulWidget {
  const PhotoDiaryScreen({super.key});

  @override
  State<PhotoDiaryScreen> createState() => _PhotoDiaryScreenState();
}

class _PhotoDiaryScreenState extends State<PhotoDiaryScreen> {
  final _picker = ImagePicker();
  final _captionController = TextEditingController();

  String? _photoPath;
  Position? _position;
  bool _locating = false;
  List<DiaryEntry> _entries = [];

  bool get _canSave => _photoPath != null && _position != null;

  @override
  void initState() {
    super.initState();
    DiaryStorage.load().then((entries) {
      if (mounted) setState(() => _entries = entries);
    });
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _showMessage(
    String text, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: actionLabel == null
              ? null
              : SnackBarAction(label: actionLabel, onPressed: onAction!),
        ),
      );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final photo = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (photo == null) return;

      setState(() => _photoPath = photo.path);
      await _fetchLocation();
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied')) {
        _showMessage(
          'Access denied. Allow it in Settings.',
          actionLabel: 'Settings',
          onAction: Geolocator.openAppSettings,
        );
      } else if (source == ImageSource.camera) {
        _showMessage('No camera on this device. Use Gallery instead.');
      } else {
        _showMessage('Could not open the gallery.');
      }
    }
  }

  Future<void> _fetchLocation() async {
    setState(() => _locating = true);
    try {
      final position = await getCurrentPosition();
      if (mounted) setState(() => _position = position);
    } on LocationException catch (e) {
      switch (e.problem) {
        case LocationProblem.serviceDisabled:
          _showMessage(
            e.message,
            actionLabel: 'Turn on',
            onAction: Geolocator.openLocationSettings,
          );
        case LocationProblem.denied:
          _showMessage(e.message);
        case LocationProblem.deniedForever:
          _showMessage(
            e.message,
            actionLabel: 'Settings',
            onAction: Geolocator.openAppSettings,
          );
      }
    } catch (_) {
      _showMessage('Could not get your location. Try again.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _saveEntry() async {
    final caption = _captionController.text.trim();
    final position = _position!;

    final entry = DiaryEntry(
      photoPath: await DiaryStorage.keepPhoto(_photoPath!),
      caption: caption.isEmpty ? 'Untitled moment' : caption,
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      createdAt: DateTime.now(),
    );

    setState(() {
      _entries.insert(0, entry);
      _photoPath = null;
      _position = null;
      _captionController.clear();
    });
    _showMessage('Saved to your diary');
    await DiaryStorage.save(_entries);
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    setState(() => _entries.remove(entry));
    await DiaryStorage.save(_entries);
    await DiaryStorage.deletePhoto(entry.photoPath);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: storeAppBar(context, title: const Text('📸 Photo Journal')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PhotoPreview(photoPath: _photoPath),
          const SizedBox(height: 12),
          LocationCard(position: _position, loading: _locating),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('takePhotoButton'),
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('Take Photo'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('pickGalleryButton'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52),
                  ),
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            key: const Key('fetchGpsButton'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppColors.teal.withValues(alpha: 0.12),
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),
            onPressed: _locating ? null : _fetchLocation,
            icon: const Icon(Icons.my_location),
            label: const Text('Fetch Current GPS Location'),
          ),
          const Divider(height: 36),
          TextField(
            key: const Key('captionField'),
            controller: _captionController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Caption',
              hintText: 'Campus Quad at Narxoz',
              prefixIcon: Icon(Icons.edit_note),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('saveEntryButton'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppColors.orange,
            ),
            onPressed: _canSave ? _saveEntry : null,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save Entry to Diary'),
          ),
          if (!_canSave)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Add a photo and a GPS location to save.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            'Diary Entries (${_entries.length})',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (_entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('No entries yet.')),
            ),
          for (final entry in _entries)
            DiaryTile(entry: entry, onDelete: () => _deleteEntry(entry)),
        ],
      ),
    );
  }
}
