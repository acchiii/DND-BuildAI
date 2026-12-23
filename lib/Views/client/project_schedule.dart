import 'package:material_ui/material_ui.dart';

import '../../Services/project_service.dart';
import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/client_widgets.dart';
import '../../Widgets/design_widgets.dart';

class ProjectScheduleScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  final int? projectId;
  final String? projectName;
  const ProjectScheduleScreen({super.key, this.onNavigate, this.projectId, this.projectName});

  @override
  State<ProjectScheduleScreen> createState() => _ProjectScheduleScreenState();
}

class _ProjectScheduleScreenState extends State<ProjectScheduleScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    if (widget.projectId == null) return [];
    return ScheduleService.getSchedule(widget.projectId!);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(eyebrow: 'CLIENT · SCHEDULE', title: 'Project schedule'),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snapshot) {
                if (widget.projectId == null) {
                  return Center(child: Text('No project selected.', style: TextStyle(color: c.textSecondary, fontSize: 10)));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: c.primary));
                }
                if (snapshot.hasError) {
                  return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Unable to load schedule.\n${snapshot.error}', style: TextStyle(color: c.textSecondary, fontSize: 10), textAlign: TextAlign.center)));
                }
                final items = snapshot.data ?? const [];
                return ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(15, 16, 15, 20),
                  children: [
                    Text(widget.projectName ?? 'Project', style: TextStyle(color: c.text, fontSize: 17, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Schedule milestones from DND', style: TextStyle(color: c.textSecondary, fontSize: 9)),
                    const SizedBox(height: 18),
                    if (items.isEmpty)
                      const NoteBox(text: 'No schedule items have been posted yet.')
                    else
                      ...items.map((s) => _taskRow(c, s)),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(currentIndex: 2, onTap: widget.onNavigate ?? (_) => Navigator.of(context).popUntil((r) => r.isFirst)),
    );
  }

  Widget _taskRow(AppPalette c, Map<String, dynamic> s) {
    final start = (s['start_date'] ?? '').toString();
    final end = (s['end_date'] ?? '').toString();
    final milestone = (s['milestone'] ?? 'Milestone').toString();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.calendar_today_outlined, size: 14, color: c.primary),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(milestone, style: TextStyle(color: c.text, fontSize: 10, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text('$start to $end', style: TextStyle(color: c.textSecondary, fontSize: 8)),
          ])),
        ]),
      ),
    );
  }
}
