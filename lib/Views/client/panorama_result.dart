import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/design_widgets.dart';
import 'client_workflow.dart';

class PanoramaResultScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  final Uint8List? roomImageBytes;
  final String selectedDirection;
  final String designPrompt;

  const PanoramaResultScreen({
    super.key,
    this.onNavigate,
    this.roomImageBytes,
    this.selectedDirection = 'Modern minimalist',
    this.designPrompt = '',
  });

  @override
  State<PanoramaResultScreen> createState() => _PanoramaResultScreenState();
}

class _PanoramaResultScreenState extends State<PanoramaResultScreen> {
  static const List<int> _angles = [0, 90, 180, 270];
  int _angleIndex = 1; // 90°

  int get _angle => _angles[_angleIndex];

  void _step(int delta) {
    setState(() {
      _angleIndex = (_angleIndex + delta) % _angles.length;
      if (_angleIndex < 0) _angleIndex += _angles.length;
    });
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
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
            title: 'Your space, reimagined',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.selectedDirection,
                        style: TextStyle(
                          color: c.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const StatusChip(label: 'Saved'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rivera Residence · Design 02',
                    style: TextStyle(color: c.textSecondary, fontSize: 8),
                  ),
                  const SizedBox(height: 12),
                  _viewer(c),
                  const SizedBox(height: 12),
                  _angleSelector(c),
                  const SizedBox(height: 12),
                  const InfoBanner(),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Room',
                        style: TextStyle(color: c.textSecondary, fontSize: 8),
                      ),
                      Text(
                        '6 × 4 × 2.8 m',
                        style: TextStyle(color: c.text, fontSize: 8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.designPrompt.isEmpty
                        ? 'AI concept, not a construction instruction.'
                        : '${widget.designPrompt} AI concept, not a construction instruction.',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 8,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: AppOutlineButton(
                          label: 'Saved design',
                          icon: Icons.bookmark_border,
                          onPressed: () => _showSnack('Design already saved.'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppOutlineButton(
                          label: 'Share',
                          icon: Icons.share_outlined,
                          onPressed: () => _showSnack('Sharing coming soon.'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
            child: AppPrimaryButton(
              label: 'Explore matched materials',
              icon: Icons.arrow_forward,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      EstimateQuotationScreen(onNavigate: widget.onNavigate),
                ),
              ),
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

  // ------------------------------------------------------
  // Panorama viewer
  // ------------------------------------------------------
  Widget _viewer(AppPalette c) {
    // Shift the visible part of the image based on the selected angle.
    final alignX = (_angle / 270) * 2 - 1;

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -100) _step(1);
        if (v > 100) _step(-1);
      },
      child: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: RoomImage(
              key: ValueKey(_angle),
              height: 220,
              alignment: Alignment(alignX, 0),
              imageBytes: widget.roomImageBytes,
            ),
          ),

          // 360° tag
          Positioned(
            top: 10,
            left: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.threesixty, size: 10, color: c.primary),
                  const SizedBox(width: 4),
                  const Text(
                    '360° PANORAMA',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 7,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Fullscreen
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.fullscreen,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),

          // Bottom control bar
          Positioned(
            left: 8,
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _step(-1),
                    icon: const Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          'Living area · $_angle°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Swipe to look around',
                          style: TextStyle(color: Colors.white70, fontSize: 6),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _step(1),
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------
  // 0° / 90° / 180° / 270°
  // ------------------------------------------------------
  Widget _angleSelector(AppPalette c) {
    return Row(
      children: List.generate(_angles.length, (i) {
        final selected = i == _angleIndex;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i == _angles.length - 1 ? 0 : 8),
            child: InkWell(
              onTap: () => setState(() => _angleIndex = i),
              borderRadius: BorderRadius.circular(5),
              child: Container(
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? c.primary.withOpacity(0.15) : c.surface,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: selected ? c.primary : c.border.withOpacity(0.5),
                  ),
                ),
                child: Text(
                  '${_angles[i]}°',
                  style: TextStyle(
                    color: selected ? c.primary : c.textSecondary,
                    fontSize: 8,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
