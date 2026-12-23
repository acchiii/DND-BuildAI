import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../Services/api_service.dart';
import '../../Services/design_service.dart';
import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/design_widgets.dart';
import 'panorama_result.dart';

class GeneratingVisualizationScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  final Uint8List? roomImageBytes;
  final String roomImageName;
  final String selectedDirection;
  final String designPrompt;

  const GeneratingVisualizationScreen({
    super.key,
    this.onNavigate,
    this.roomImageBytes,
    this.roomImageName = 'room.jpg',
    this.selectedDirection = 'Modern minimalist',
    this.designPrompt = '',
  });

  @override
  State<GeneratingVisualizationScreen> createState() =>
      _GeneratingVisualizationScreenState();
}

class _GeneratingVisualizationScreenState
    extends State<GeneratingVisualizationScreen> {
  bool _isGenerating = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_generateDesign());
    });
  }

  Future<void> _generateDesign() async {
    final sourceImage = widget.roomImageBytes;
    if (sourceImage == null || sourceImage.isEmpty) {
      setState(() {
        _isGenerating = false;
        _errorMessage = 'Select a room photo before generating a design.';
      });
      return;
    }

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final result = await DesignService.generate360(
        roomImageBytes: sourceImage,
        filename: widget.roomImageName,
        prompt: widget.designPrompt,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PanoramaResultScreen(
            onNavigate: widget.onNavigate,
            generatedImageBytes: result.imageBytes,
            selectedDirection: widget.selectedDirection,
            designPrompt: widget.designPrompt,
          ),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = error.message;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isGenerating = false;
        _errorMessage = 'Unable to generate the room design: $error';
      });
    }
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
            title: 'Creating your 360° view',
          ),
          const StepProgress(currentStep: 3),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 26, 15, 16),
              child: Column(
                children: [
                  if (_errorMessage case final message?) ...[
                    _errorState(c, message),
                  ] else ...[
                    _loader(c),
                    const SizedBox(height: 22),
                    Text(
                      'Generating your room design',
                      style: TextStyle(
                        color: c.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Creating a 360° panorama in the '
                      '${widget.selectedDirection.toLowerCase()} style.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 9),
                    ),
                    const SizedBox(height: 18),
                    _checklist(c),
                    const SizedBox(height: 14),
                    const InfoBanner(),
                    const SizedBox(height: 18),
                    Text(
                      'This can take a few minutes while the AI creates your '
                      'panoramic room design.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 8,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 4),
            child: AppPrimaryButton(
              label: _errorMessage == null
                  ? 'Generating 360° view…'
                  : 'Retry generation',
              onPressed: _errorMessage == null ? null : () => _generateDesign(),
            ),
          ),
          if (_isGenerating)
            TextButton(
              onPressed: () => Navigator.maybePop(context),
              child: Text(
                'Cancel generation',
                style: TextStyle(color: c.textSecondary, fontSize: 9),
              ),
            )
          else
            const SizedBox(height: 36),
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

  Widget _errorState(AppPalette c, String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.error.withOpacity(0.35)),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: c.error, size: 34),
          const SizedBox(height: 10),
          Text(
            'Could not generate the 360° design',
            style: TextStyle(
              color: c.error,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: c.text, fontSize: 9, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _loader(AppPalette c) {
    return SizedBox(
      width: 130,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: c.primary,
              backgroundColor: c.primary.withOpacity(0.15),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.view_in_ar_outlined, size: 52, color: c.primary),
              const SizedBox(height: 6),
              Text('360°', style: TextStyle(color: c.primary, fontSize: 8)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _checklist(AppPalette c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          _row(c, 'Room photo & dimensions checked', done: true),
          const SizedBox(height: 14),
          _row(c, 'Existing structure locked', done: true),
          const SizedBox(height: 14),
          _row(c, 'Rendering panoramic interior', done: false),
        ],
      ),
    );
  }

  Widget _row(AppPalette c, String label, {required bool done}) {
    return Row(
      children: [
        done
            ? Icon(Icons.check, size: 13, color: c.primary)
            : SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1.6,
                  color: c.primary,
                ),
              ),
        const SizedBox(width: 12),
        Text(
          label,
          style: TextStyle(color: done ? c.textSecondary : c.text, fontSize: 8),
        ),
      ],
    );
  }
}
