import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Text color that sits on top of the primary color.
Color onPrimaryOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? Colors.black
    : Colors.white;

// ======================================================
// SCREEN HEADER  (back arrow · eyebrow · title · more)
// ======================================================

class ScreenHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final VoidCallback? onBack;

  const ScreenHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
        child: Row(
          children: [
            IconButton(
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: Icon(Icons.arrow_back, color: c.text, size: 22),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow,
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 8,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    style: TextStyle(
                      color: c.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.more_horiz, color: c.text, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// STEP PROGRESS  (Room · Details · Visualize)
// ======================================================

class StepProgress extends StatelessWidget {
  /// 1 = Room, 2 = Details, 3 = Visualize
  final int currentStep;

  const StepProgress({super.key, required this.currentStep});

  static const List<String> _labels = ['Room', 'Details', 'Visualize'];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 10, 15, 0),
      child: Row(
        children: List.generate(_labels.length, (i) {
          final active = i < currentStep;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: i == _labels.length - 1 ? 0 : 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: active ? c.primary : c.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _labels[i],
                    style: TextStyle(
                      color: active ? c.primary : c.textSecondary,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ======================================================
// INFO BANNER  (shield + message)
// ======================================================

class InfoBanner extends StatelessWidget {
  final String text;
  final IconData icon;

  const InfoBanner({
    super.key,
    this.text = 'Visualization shows interior design only — structure (walls, columns, roofing) remains unchanged',
    this.icon = Icons.verified_user_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.primary.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.primary.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: c.primary, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c.text, fontSize: 9, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// BUTTONS
// ======================================================

class AppPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const AppPrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final enabled = onPressed != null;
    final fg = enabled ? onPrimaryOf(context) : c.textSecondary;

    return Material(
      color: enabled ? c.primary : c.surfaceLight,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          height: 44,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppOutlineButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const AppOutlineButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 40,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: c.text.withOpacity(0.85)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: c.text),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                color: c.text,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// SMALL PIECES
// ======================================================

class StatusChip extends StatelessWidget {
  final String label;

  const StatusChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.success.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: c.success, fontSize: 8)),
        ],
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: AppColors.of(context).text,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Room photo with a graceful fallback when the asset is missing.
class RoomImage extends StatelessWidget {
  final double height;
  final Alignment alignment;
  final double radius;
  final Uint8List? imageBytes;

  const RoomImage({
    super.key,
    this.height = 170,
    this.alignment = Alignment.center,
    this.radius = 12,
    this.imageBytes,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: imageBytes == null
            ? Container(
                color: c.surfaceLight,
                child: Icon(
                  Icons.add_photo_alternate_outlined,
                  color: c.textSecondary,
                  size: 36,
                ),
              )
            : Image.memory(
                imageBytes!,
                fit: BoxFit.cover,
                alignment: alignment,
                errorBuilder: (_, __, ___) => Container(
                  color: c.surfaceLight,
                  child: Icon(
                    Icons.broken_image_outlined,
                    color: c.textSecondary,
                    size: 36,
                  ),
                ),
              ),
      ),
    );
  }
}
