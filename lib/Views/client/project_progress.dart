import 'package:material_ui/material_ui.dart';

import '../../Services/auth_service.dart';
import '../../Services/project_service.dart';
import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/client_widgets.dart';
import '../../Widgets/design_widgets.dart';
import 'project_schedule.dart';

class ProjectProgressScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  const ProjectProgressScreen({super.key, this.onNavigate});

  @override
  State<ProjectProgressScreen> createState() => _ProjectProgressScreenState();
}

class _ProjectProgressScreenState extends State<ProjectProgressScreen> {
  late Future<List<Map<String, dynamic>>> _projectsFuture;

  @override
  void initState() {
    super.initState();
    _projectsFuture = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final user = await AuthService.getUser() ?? await AuthService.getCachedUser();
    final userId = AuthService.userIdFrom(user == null ? null : {'user': user});
    if (userId == null) return [];
    return ProjectService.getProjects(userId);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(eyebrow: 'CLIENT · PROJECTS', title: 'Project progress'),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _projectsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: c.primary));
                }
                if (snapshot.hasError) {
                  return _message(c, 'Unable to load projects', '${snapshot.error}\n\nNote: backend currently expects projects.user_id; API may need alignment.');
                }
                final projects = snapshot.data ?? const [];
                if (projects.isEmpty) {
                  return _message(c, 'No projects yet', 'Your project will appear here after your inquiry is approved and a project is created by DND.');
                }
                final project = projects.last;
                final projectId = int.tryParse('${project['project_id'] ?? ''}');
                return _ProjectDetail(project: project, projectId: projectId, onNavigate: widget.onNavigate);
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(currentIndex: 2, onTap: widget.onNavigate ?? (_) => Navigator.of(context).popUntil((r) => r.isFirst)),
    );
  }

  Widget _message(AppPalette c, String title, String body) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AppCard(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(color: c.text, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(body, style: TextStyle(color: c.textSecondary, fontSize: 9, height: 1.5)),
          ]),
        ),
      ),
    );
  }
}

class _ProjectDetail extends StatelessWidget {
  final Map<String, dynamic> project;
  final int? projectId;
  final ValueChanged<int>? onNavigate;
  const _ProjectDetail({required this.project, required this.projectId, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final name = (project['details'] ?? 'Project').toString();
    final status = (project['project_status'] ?? 'Ongoing').toString();
    final started = (project['date_started'] ?? '—').toString();
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(15, 14, 15, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('PROJECT #${project['project_id'] ?? ''}', style: TextStyle(color: c.textSecondary, fontSize: 8, letterSpacing: 0.6)),
          AppPill(label: status, color: status.toLowerCase() == 'completed' ? c.success : c.primary),
        ]),
        const SizedBox(height: 10),
        Text(name, style: TextStyle(color: c.text, fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('Started: $started', style: TextStyle(color: c.textSecondary, fontSize: 9)),
        const SizedBox(height: 16),
        if (projectId == null)
          NoteBox(text: 'Project ID is missing; cannot load progress logs.')
        else
          FutureBuilder<List<Map<String, dynamic>>>(
            future: ProgressService.getProgress(projectId!),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()));
              }
              if (snapshot.hasError) {
                return NoteBox(icon: Icons.error_outline, iconColor: c.error, text: 'Could not load progress: ${snapshot.error}');
              }
              final logs = snapshot.data ?? const [];
              if (logs.isEmpty) return const NoteBox(text: 'No progress updates have been posted for this project yet.');
              final latest = logs.last;
              final percentRaw = latest['percent_complete'];
              final percent = percentRaw is num ? percentRaw.toDouble() : double.tryParse('$percentRaw') ?? 0;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppCard(
                  borderColor: c.primary,
                  color: c.primary.withOpacity(0.05),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('Overall progress', style: TextStyle(color: c.text, fontSize: 10)),
                      Text('${percent.toStringAsFixed(0)}%', style: TextStyle(color: c.primary, fontSize: 30, fontWeight: FontWeight.w300)),
                    ]),
                    const SizedBox(height: 8),
                    AppProgressBar(value: (percent / 100).clamp(0, 1)),
                    const SizedBox(height: 14),
                    KeyValueRow(label: 'Latest update', value: (latest['date_logged'] ?? '—').toString(), last: true),
                  ]),
                ),
                const SizedBox(height: 20),
                const SectionLabel('Latest site update'),
                const SizedBox(height: 10),
                AppCard(child: Text((latest['progress_notes'] ?? '').toString(), style: TextStyle(color: c.textSecondary, fontSize: 9, height: 1.5))),
                const SizedBox(height: 14),
                AppOutlineButton(
                  label: 'View schedule',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectScheduleScreen(onNavigate: onNavigate, projectId: projectId, projectName: name))),
                ),
              ]);
            },
          ),
      ]),
    );
  }
}
