import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:panorama_viewer/panorama_viewer.dart';

import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/design_widgets.dart';
import 'client_workflow.dart';

class PanoramaResultScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  final Uint8List generatedImageBytes;
  final String selectedDirection;

  const PanoramaResultScreen({
    super.key,
    required this.generatedImageBytes,
    this.onNavigate,
    this.selectedDirection = 'Modern minimalist',
  });

  @override
  State<PanoramaResultScreen> createState() => _PanoramaResultScreenState();
}

class _PanoramaResultScreenState extends State<PanoramaResultScreen> {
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
                      const StatusChip(label: 'AI generated'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Drag the panorama to explore your room in 360°.',
                    style: TextStyle(color: c.textSecondary, fontSize: 8),
                  ),
                  const SizedBox(height: 12),
                  _viewer(c),
                  const SizedBox(height: 12),
                  const InfoBanner(),
                  const SizedBox(height: 14),
                  Text(
                    'AI-generated interior concept. Existing structural '
                    'elements should be verified before construction.',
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PanoramaViewer(
              key: const ValueKey('room-panorama'),
              child: Image.memory(
                widget.generatedImageBytes,
                gaplessPlayback: true,
              ),
            ),
            Positioned(top: 10, left: 10, child: _panoramaBadge(c)),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                tooltip: 'Open fullscreen panorama',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FullscreenPanoramaScreen(
                      imageBytes: widget.generatedImageBytes,
                      title: widget.selectedDirection,
                    ),
                  ),
                ),
                icon: const Icon(Icons.fullscreen, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withOpacity(0.55),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _panoramaBadge(AppPalette c) {
    return Container(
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
            'AI 360° PANORAMA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 7,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class FullscreenPanoramaScreen extends StatelessWidget {
  final Uint8List imageBytes;
  final String title;

  const FullscreenPanoramaScreen({
    super.key,
    required this.imageBytes,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PanoramaViewer(
            child: Image.memory(imageBytes, gaplessPlayback: true),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  tooltip: 'Close fullscreen panorama',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.close, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black.withOpacity(0.55),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.55),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$title · Drag to look around',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
