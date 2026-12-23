import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/design_widgets.dart';
import 'generating_visualization.dart';

class DimensionsPromptScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  final Uint8List? roomImageBytes;
  final String roomImageName;

  const DimensionsPromptScreen({
    super.key,
    this.onNavigate,
    this.roomImageBytes,
    this.roomImageName = 'room.jpg',
  });

  @override
  State<DimensionsPromptScreen> createState() => _DimensionsPromptScreenState();
}

class _DimensionsPromptScreenState extends State<DimensionsPromptScreen> {
  final _length = TextEditingController(text: '6.00');
  final _width = TextEditingController(text: '4.00');
  final _height = TextEditingController(text: '2.80');
  final _prompt = TextEditingController(
    text:
        'Modern minimalist living room, warm lighting, neutral tones, '
        'wooden flooring',
  );
  String _selectedDirection = 'Modern minimalist';
  static const _directions = ['Modern minimalist', 'Warm neutrals'];

  /// Door / window openings measured from the photo (m²).
  static const double _openings = 6.0;

  @override
  void initState() {
    super.initState();
    for (final ctrl in [_length, _width, _height]) {
      ctrl.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _length.dispose();
    _width.dispose();
    _height.dispose();
    _prompt.dispose();
    super.dispose();
  }

  double _v(TextEditingController ctrl) => double.tryParse(ctrl.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    final l = _v(_length), w = _v(_width), h = _v(_height);
    final floor = l * w;
    final gross = 2 * (l + w) * h;
    final net = (gross - _openings).clamp(0, double.infinity);

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(
            eyebrow: 'CLIENT · DESIGN STUDIO',
            title: 'Define your interior',
          ),
          const StepProgress(currentStep: 2),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(15, 18, 15, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Measure the space',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Rivera Residence · Living room · all units in meters',
                    style: TextStyle(color: c.textSecondary, fontSize: 8),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _dimField(c, 'Length (m)', _length)),
                      const SizedBox(width: 8),
                      Expanded(child: _dimField(c, 'Width (m)', _width)),
                      const SizedBox(width: 8),
                      Expanded(child: _dimField(c, 'Height (m)', _height)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _calcCard(c, l, w, h, floor, gross, net.toDouble()),
                  const SizedBox(height: 18),
                  Text(
                    'Your design prompt',
                    style: TextStyle(color: c.text, fontSize: 9),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: c.primary),
                    ),
                    child: TextField(
                      controller: _prompt,
                      maxLines: 3,
                      style: TextStyle(color: c.text, fontSize: 10),
                      cursorColor: c.primary,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Describe finishes, furniture, decor and lighting only.',
                    style: TextStyle(color: c.textSecondary, fontSize: 8),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'SELECTED DIRECTION',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 7,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _directions
                        .map(
                          (direction) => _chip(
                            c,
                            direction,
                            selected: direction == _selectedDirection,
                            onTap: () =>
                                setState(() => _selectedDirection = direction),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Selected direction: $_selectedDirection',
                    key: const ValueKey('selected-design-direction'),
                    style: TextStyle(color: c.textSecondary, fontSize: 8),
                  ),
                  const SizedBox(height: 14),
                  const InfoBanner(
                    text:
                        'Furniture, decor and lighting can change. Openings and '
                        'all building elements are preserved.',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
            child: AppPrimaryButton(
              label: 'Generate 360° View',
              icon: Icons.auto_awesome,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GeneratingVisualizationScreen(
                      onNavigate: widget.onNavigate,
                      roomImageBytes: widget.roomImageBytes,
                      roomImageName: widget.roomImageName,
                      selectedDirection: _selectedDirection,
                      designPrompt:
                          'Create a photorealistic 360-degree equirectangular '
                          'panorama with a 2:1 aspect ratio. Preserve the exact '
                          'room structure, walls, doors, windows, columns, '
                          'camera position and room dimensions; change only '
                          'interior finishes, furniture, decor and lighting. '
                          'Style direction: $_selectedDirection. Room '
                          'dimensions: ${_length.text} m long, ${_width.text} '
                          'm wide, ${_height.text} m high. Design brief: '
                          '${_prompt.text.trim()}',
                    ),
                  ),
                );
              },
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

  Widget _dimField(
    AppPalette c,
    String label,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: c.text, fontSize: 8)),
        const SizedBox(height: 6),
        Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: c.border),
          ),
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(color: c.text, fontSize: 10),
            cursorColor: c.primary,
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.only(top: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _calcCard(
    AppPalette c,
    double l,
    double w,
    double h,
    double floor,
    double gross,
    double net,
  ) {
    String f(double v) => v.toStringAsFixed(2);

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
          _calcRow(
            c,
            'Floor area · ${l.toStringAsFixed(0)} × ${w.toStringAsFixed(0)}',
            '${f(floor)} m²',
          ),
          _calcRow(
            c,
            'Gross walls · 2 × (${l.toStringAsFixed(0)} + ${w.toStringAsFixed(0)}) × ${h.toStringAsFixed(1)}',
            '${f(gross)} m²',
          ),
          _calcRow(c, 'Measured openings', '${f(_openings)} m²'),
          _calcRow(
            c,
            'Net paintable walls',
            '${f(net)} m²',
            highlight: true,
            last: true,
          ),
        ],
      ),
    );
  }

  Widget _calcRow(
    AppPalette c,
    String label,
    String value, {
    bool highlight = false,
    bool last = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(color: c.textSecondary, fontSize: 8),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: highlight ? c.primary : c.text,
              fontSize: 8,
              fontWeight: highlight ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    AppPalette c,
    String label, {
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? c.primary.withOpacity(0.12) : c.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? c.primary : Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? c.primary : c.text,
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
