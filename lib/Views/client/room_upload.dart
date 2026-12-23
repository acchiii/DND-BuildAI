import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/design_widgets.dart';
import 'dimensions_prompt.dart';

class RoomUploadScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;

  const RoomUploadScreen({super.key, this.onNavigate});

  @override
  State<RoomUploadScreen> createState() => _RoomUploadScreenState();
}

class _RoomUploadScreenState extends State<RoomUploadScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  Uint8List? _imageBytes;
  String? _imageName;
  bool _isPickingImage = false;

  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isPickingImage = true);
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _imageName = image.name;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open the image picker: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  void _continue() {
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose or capture a room photo first.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DimensionsPromptScreen(
          onNavigate: widget.onNavigate,
          roomImageBytes: _imageBytes!,
          roomImageName: _imageName ?? 'room.jpg',
        ),
      ),
    );
  }

  String _formattedSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(
            eyebrow: 'CLIENT · DESIGN STUDIO',
            title: 'Start with your room',
          ),
          const StepProgress(currentStep: 1),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 18, 15, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A new look. Same space.',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add a clear, wide photo of your living room. Keep walls, '
                    'openings and the ceiling visible.',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 10,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  RoomImage(height: 160, imageBytes: _imageBytes),
                  const SizedBox(height: 10),
                  if (_imageName != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _imageName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: c.text, fontSize: 9),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${_formattedSize(_imageBytes!.length)} · Photo selected',
                                style: TextStyle(
                                  color: c.textSecondary,
                                  fontSize: 7,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const StatusChip(label: 'Ready'),
                      ],
                    )
                  else
                    Text(
                      'No photo selected',
                      style: TextStyle(color: c.textSecondary, fontSize: 8),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppOutlineButton(
                          label: 'Camera',
                          icon: Icons.photo_camera_outlined,
                          onPressed: _isPickingImage
                              ? null
                              : () => _pickImage(ImageSource.camera),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppOutlineButton(
                          label: 'Gallery',
                          icon: Icons.collections_outlined,
                          onPressed: _isPickingImage
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const InfoBanner(),
                  const SizedBox(height: 18),
                  const SectionLabel('For a better visualization'),
                  const SizedBox(height: 10),
                  _tip(
                    c,
                    Icons.wb_sunny_outlined,
                    'Use daylight and avoid blurred photos.',
                  ),
                  const SizedBox(height: 8),
                  _tip(
                    c,
                    Icons.crop_free_rounded,
                    'JPG or PNG · up to 10 MB per image',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
            child: AppPrimaryButton(
              label: 'Continue to room details',
              icon: Icons.arrow_forward,
              onPressed: _isPickingImage ? null : _continue,
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(
        currentIndex: 1,
        onTap:
            widget.onNavigate ??
            (_) => Navigator.of(context).popUntil((r) => r.isFirst),
      ),
    );
  }

  Widget _tip(AppPalette c, IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 13, color: c.textSecondary),
        const SizedBox(width: 10),
        Text(text, style: TextStyle(color: c.textSecondary, fontSize: 8)),
      ],
    );
  }
}
