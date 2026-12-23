import 'package:material_ui/material_ui.dart';

import '../../Services/auth_service.dart';
import '../../Services/project_service.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/client_widgets.dart';
import '../../Widgets/design_widgets.dart';
import '../../theme/app_colors.dart';

class ClientNotificationsScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;
  const ClientNotificationsScreen({super.key, this.onNavigate});

  @override
  State<ClientNotificationsScreen> createState() => _ClientNotificationsScreenState();
}

class _ClientNotificationsScreenState extends State<ClientNotificationsScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final user = await AuthService.getUser() ?? await AuthService.getCachedUser();
    final userId = AuthService.userIdFrom(user == null ? null : {'user': user});
    if (userId == null) return [];
    return NotificationService.getNotifications(userId);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(eyebrow: 'CLIENT · INBOX', title: 'Notifications'),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: c.primary));
                }
                if (snapshot.hasError) {
                  return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('Unable to load notifications.\n${snapshot.error}', style: TextStyle(color: c.textSecondary, fontSize: 10), textAlign: TextAlign.center)));
                }
                final items = snapshot.data ?? const [];
                if (items.isEmpty) {
                  return Center(child: Text('No notifications yet.', style: TextStyle(color: c.textSecondary, fontSize: 10)));
                }
                return RefreshIndicator(
                  onRefresh: () async { setState(() { _future = _load(); }); await _future; },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.fromLTRB(15, 16, 15, 20),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) {
                      final n = items[index];
                      final title = (n['notification_title'] ?? 'Notification').toString();
                      final msg = (n['notification_message'] ?? '').toString();
                      final type = (n['notification_type'] ?? '').toString();
                      return AppCard(
                        padding: const EdgeInsets.all(13),
                        child: Row(children: [
                          Icon(Icons.notifications_none_rounded, size: 18, color: c.primary),
                          const SizedBox(width: 11),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(title, style: TextStyle(color: c.text, fontSize: 9, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 5),
                            Text(msg.isEmpty ? type : msg, style: TextStyle(color: c.textSecondary, fontSize: 8, height: 1.4)),
                          ])),
                        ]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(currentIndex: 3, onTap: widget.onNavigate ?? (_) => Navigator.of(context).popUntil((route) => route.isFirst)),
    );
  }
}
