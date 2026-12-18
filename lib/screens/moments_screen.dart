import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/reading_moment.dart';
import '../services/image_service.dart';
import '../services/location_service.dart';
import '../theme/season_palette.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/responsive_center.dart';

/// Moments tab (LW13): a small photo diary about reading.
///
/// 1. Take a photo (camera) or pick one (gallery)  -> image_picker
/// 2. Write a caption
/// 3. Optionally add the GPS position              -> geolocator
/// 4. Save. The photo file lives in the documents folder; the entry
///    (path, caption, time, optional lat/lon) is saved as JSON in
///    SharedPreferences, so the diary is still there after a restart.
///
/// GPS is optional: every moment can be saved without a location.
class MomentsScreen extends StatefulWidget {
  const MomentsScreen({
    super.key,
    required this.prefs,
    required this.onOpenCart,
  });

  final SharedPreferences prefs;
  final VoidCallback onOpenCart;

  static const String momentsKey = 'reading_moments';

  @override
  State<MomentsScreen> createState() => _MomentsScreenState();
}

class _MomentsScreenState extends State<MomentsScreen> {
  final ImageService _imageService = ImageService();
  final LocationService _locationService = LocationService();
  final TextEditingController _captionController = TextEditingController();

  List<ReadingMoment> _moments = [];
  String? _pendingPhotoPath; // photo chosen but not saved yet
  Position? _position;
  LocationException? _locationProblem;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _moments = ReadingMoment.decodeList(
      widget.prefs.getString(MomentsScreen.momentsKey),
    );
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // ---------- photo ----------

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final path = await _imageService.pickPhoto(source);
      if (!mounted) return;
      if (path == null) {
        _showMessage('No photo selected.'); // the user cancelled
        return;
      }
      setState(() => _pendingPhotoPath = path);
    } on ImageServiceException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    }
  }

  // ---------- GPS (optional) ----------

  Future<void> _addLocation() async {
    setState(() {
      _isLocating = true;
      _locationProblem = null;
    });
    try {
      final position = await _locationService.getCurrentPosition();
      if (!mounted) return;
      setState(() => _position = position);
    } on LocationException catch (e) {
      if (!mounted) return;
      setState(() => _locationProblem = e);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _removeLocation() {
    setState(() {
      _position = null;
      _locationProblem = null;
    });
  }

  // ---------- save / delete ----------

  Future<void> _saveMoment() async {
    final photoPath = _pendingPhotoPath;
    if (photoPath == null) return;

    final moment = ReadingMoment(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      imagePath: photoPath,
      caption: _captionController.text.trim(),
      createdAt: DateTime.now(),
      latitude: _position?.latitude,
      longitude: _position?.longitude,
    );

    setState(() {
      _moments.insert(0, moment); // newest first
      _pendingPhotoPath = null;
      _position = null;
      _locationProblem = null;
    });
    _captionController.clear();
    await _persist();
    if (!mounted) return;
    _showMessage('Moment saved.');
  }

  Future<void> _deleteMoment(ReadingMoment moment) async {
    setState(() => _moments.removeWhere((m) => m.id == moment.id));
    await _persist();
    await _imageService.deletePhoto(moment.imagePath);
    if (!mounted) return;
    _showMessage('Moment deleted.');
  }

  Future<void> _persist() async {
    await widget.prefs.setString(
      MomentsScreen.momentsKey,
      ReadingMoment.encodeList(_moments),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    String two(int n) => n.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}, '
        '${two(date.hour)}:${two(date.minute)}';
  }

  // ---------- UI ----------

  Widget _photoPreview(String path, {double height = 200}) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.file(
        File(path),
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          width: double.infinity,
          color: p.beige,
          alignment: Alignment.center,
          child: Icon(Icons.broken_image_outlined, color: p.coffee),
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    final p = context.palette;
    final position = _position;
    final problem = _locationProblem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (position != null) ...[
          Text(
            'Latitude: ${position.latitude.toStringAsFixed(5)}\n'
            'Longitude: ${position.longitude.toStringAsFixed(5)}\n'
            'Accuracy: ${position.accuracy.toStringAsFixed(0)} m',
            style: TextStyle(color: p.coffee, height: 1.4),
          ),
          TextButton.icon(
            onPressed: _removeLocation,
            icon: const Icon(Icons.location_off_outlined),
            label: const Text('Remove location'),
          ),
        ] else ...[
          OutlinedButton.icon(
            onPressed: _isLocating ? null : _addLocation,
            icon: _isLocating
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(_isLocating ? 'Getting location...' : 'Add my location (optional)'),
          ),
          if (problem != null) ...[
            const SizedBox(height: 8),
            Text(problem.message, style: TextStyle(color: p.terracotta)),
            if (problem.problem == LocationProblem.serviceDisabled)
              TextButton(
                onPressed: _locationService.openLocationSettings,
                child: const Text('Open location settings'),
              ),
            if (problem.problem == LocationProblem.permanentlyDenied)
              TextButton(
                onPressed: _locationService.openAppSettings,
                child: const Text('Open app settings'),
              ),
          ],
        ],
      ],
    );
  }

  Widget _buildNewMomentCard() {
    final p = context.palette;
    final photo = _pendingPhotoPath;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.creamLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New moment', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (photo != null) ...[
            _photoPreview(photo),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => _pickPhoto(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Camera'),
              ),
              OutlinedButton.icon(
                onPressed: () => _pickPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
            ],
          ),
          if (photo != null) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _captionController,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Caption or reading note',
                hintText: 'What are you reading right now?',
              ),
            ),
            const SizedBox(height: 12),
            _buildLocationSection(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveMoment,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save moment'),
              ),
            ),
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'Take a photo of your book, your tea or your reading corner.',
              style: TextStyle(color: p.coffee, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMomentCard(ReadingMoment moment) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.creamLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.beige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _photoPreview(moment.imagePath, height: 180),
          const SizedBox(height: 10),
          if (moment.caption.isNotEmpty)
            Text(moment.caption, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatDate(moment.createdAt) +
                      (moment.hasLocation
                          ? '\n${moment.latitude!.toStringAsFixed(4)}, '
                              '${moment.longitude!.toStringAsFixed(4)}'
                          : ''),
                  style: TextStyle(color: p.coffee, fontSize: 12, height: 1.4),
                ),
              ),
              IconButton(
                tooltip: 'Delete moment',
                onPressed: () => _deleteMoment(moment),
                icon: Icon(Icons.delete_outline, color: p.terracotta),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Moments'),
        actions: [CartBadgeButton(onPressed: widget.onOpenCart)],
      ),
      body: ResponsiveCenter(
        maxWidth: 700,
        child: kIsWeb
            ? const EmptyState(
                icon: Icons.phone_android,
                title: 'Moments needs a phone',
                message: 'The camera, photo files and GPS work in the Android '
                    'or iOS app. Run the project on an emulator or a phone.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _buildNewMomentCard(),
                  const SizedBox(height: 20),
                  Text('Your diary',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  if (_moments.isEmpty)
                    const EmptyState(
                      icon: Icons.photo_album_outlined,
                      title: 'No moments yet',
                      message: 'Your saved reading moments will appear here.',
                    )
                  else
                    for (final moment in _moments) ...[
                      _buildMomentCard(moment),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
      ),
    );
  }
}
