import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/design_widgets.dart';
import 'room_upload.dart';

enum _StepState { done, pending }

class _TimelineEntry {
  final String title;
  final String subtitle;
  final _StepState state;

  const _TimelineEntry(this.title, this.subtitle, this.state);
}

class InquiryStatusScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigate;
  final String subject;
  final String project;
  final String service;
  final String location;
  final String description;
  final String? referenceFileName;
  final String status;
  final String? inquiryId;
  final String? dateSubmitted;

  const InquiryStatusScreen({
    super.key,
    this.onNavigate,
    this.subject = 'Inquiry',
    this.project = 'New project',
    this.service = 'Service',
    this.location = '',
    this.description = '',
    this.referenceFileName,
    this.status = 'Pending',
    this.inquiryId,
    this.dateSubmitted,
  });

  List<_TimelineEntry> get _timeline {
    final normalized = status.toLowerCase();
    final reviewed = normalized == 'approved' || normalized == 'declined';
    return [
      _TimelineEntry('Inquiry received', dateSubmitted ?? 'Submitted', _StepState.done),
      _TimelineEntry('Assigned for review', 'DND project coordinator', reviewed ? _StepState.done : _StepState.pending),
      _TimelineEntry('Design & materials review', reviewed ? 'Review completed' : 'Your request is being reviewed', reviewed ? _StepState.done : _StepState.pending),
      _TimelineEntry(
        normalized == 'approved' ? 'Inquiry approved' : normalized == 'declined' ? 'Inquiry declined' : 'DND response',
        normalized == 'pending' ? 'Expected in-app update' : 'Status updated',
        reviewed ? _StepState.done : _StepState.pending,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          ScreenHeader(
            eyebrow: inquiryId == null ? 'CLIENT · INQUIRY' : 'CLIENT · INQ-$inquiryId',
            title: 'Inquiry details',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _summaryCard(c),
                  const SizedBox(height: 20),
                  const SectionLabel('Your request'),
                  const SizedBox(height: 8),
                  Text(
                    description.isEmpty ? 'No description provided.' : description,
                    style: TextStyle(color: c.textSecondary, fontSize: 10, height: 1.5),
                  ),
                  const SizedBox(height: 10),
                  if (referenceFileName != null) ...[
                    Row(
                      children: [
                        Icon(Icons.attach_file, size: 13, color: c.textSecondary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            referenceFileName!,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: c.textSecondary, fontSize: 8),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  const SectionLabel('Status timeline'),
                  const SizedBox(height: 12),
                  ..._timeline.map((e) => _timelineRow(c, e)),
                  const SizedBox(height: 8),
                  _messageCard(c),
                  const SizedBox(height: 14),
                  AppOutlineButton(
                    label: 'Open design studio',
                    icon: Icons.crop_free_rounded,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RoomUploadScreen(onNavigate: onNavigate)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(
        currentIndex: 0,
        onTap: onNavigate ?? (_) => Navigator.of(context).popUntil((r) => r.isFirst),
      ),
    );
  }

  Widget _summaryCard(AppPalette c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.primary.withOpacity(0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'STATUS · ${status.toUpperCase()}',
            style: TextStyle(color: c.textSecondary, fontSize: 7, letterSpacing: 0.6),
          ),
          const SizedBox(height: 10),
          Text(subject, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          _kv(c, 'Project', project),
          const SizedBox(height: 8),
          _kv(c, 'Service', service),
          const SizedBox(height: 8),
          _kv(c, 'Location', location.isEmpty ? '—' : location),
        ],
      ),
    );
  }

  Widget _kv(AppPalette c, String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: TextStyle(color: c.textSecondary, fontSize: 9)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(v, textAlign: TextAlign.right, style: TextStyle(color: c.text, fontSize: 9, fontWeight: FontWeight.w500)),
        ),
      ],
    );
  }

  Widget _timelineRow(AppPalette c, _TimelineEntry e) {
    final done = e.state == _StepState.done;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(shape: BoxShape.circle, color: done ? c.primary.withOpacity(0.18) : c.surfaceLight),
            child: Icon(done ? Icons.check : Icons.schedule, size: 12, color: done ? c.primary : c.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.title, style: TextStyle(color: c.text, fontSize: 10, fontWeight: FontWeight.w500)),
                const SizedBox(height: 3),
                Text(e.subtitle, style: TextStyle(color: c.textSecondary, fontSize: 8)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageCard(AppPalette c) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(12)),
      child: Text(
        status.toLowerCase() == 'pending'
            ? 'DND has received your inquiry. You will get an in-app update when it is reviewed.'
            : 'This inquiry status was updated by DND.',
        style: TextStyle(color: c.textSecondary, fontSize: 9, height: 1.5),
      ),
    );
  }
}
