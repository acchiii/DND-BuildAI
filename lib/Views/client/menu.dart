import 'package:material_ui/material_ui.dart';

import '../../Services/auth_service.dart';
import '../../Services/inquiry_service.dart';
import '../../theme/app_colors.dart';
import '../../Widgets/client_bottom_nav.dart';
import '../login.dart';
import 'client_notifications.dart';
import 'inquiry.dart';
import 'inquiry_status.dart';
import 'project_progress.dart';
import 'room_upload.dart';

class MenuScreen extends StatefulWidget {
  final int initialIndex;
  final String displayName;

  const MenuScreen({super.key, this.initialIndex = 0, this.displayName = 'there'});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex >= 0 && widget.initialIndex < 4 ? widget.initialIndex : 0;
  }

  void _onNavigationTap(int index) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _HomeDashboard(displayName: widget.displayName, onNavigate: _onNavigationTap),
          RoomUploadScreen(onNavigate: _onNavigationTap),
          ProjectProgressScreen(onNavigate: _onNavigationTap),
          ClientNotificationsScreen(onNavigate: _onNavigationTap),
        ],
      ),
      bottomNavigationBar: _selectedIndex == 0
          ? ClientBottomNav(currentIndex: _selectedIndex, onTap: _onNavigationTap)
          : null,
    );
  }
}

class _HomeDashboard extends StatefulWidget {
  final String displayName;
  final ValueChanged<int> onNavigate;

  const _HomeDashboard({required this.displayName, required this.onNavigate});

  @override
  State<_HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<_HomeDashboard> {
  late Future<List<Map<String, dynamic>>> _inquiriesFuture;

  @override
  void initState() {
    super.initState();
    _inquiriesFuture = _loadInquiries();
  }

  Future<List<Map<String, dynamic>>> _loadInquiries() async {
    final user = await AuthService.getUser(refresh: false) ?? await AuthService.getCachedUser();
    final userId = AuthService.userIdFrom(user == null ? null : {'user': user});
    if (userId == null) return [];
    return InquiryService.getInquiries(userId);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 12, 15, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CLIENT WORKSPACE', style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 9, letterSpacing: 1.8)),
                        const SizedBox(height: 4),
                        Text('DND BuildAI', style: TextStyle(color: AppColors.of(context).text, fontSize: 17, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    IconButton(
                      onPressed: _logout,
                      icon: Icon(Icons.logout, color: AppColors.of(context).text, size: 20),
                      tooltip: 'Sign out',
                    ),
                  ],
                ),
                const SizedBox(height: 13),
                Text('WELCOME', style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 9, letterSpacing: 0.7)),
                const SizedBox(height: 6),
                Text('Good day, ${widget.displayName}.', style: TextStyle(color: AppColors.of(context).text, fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 5),
                Text("Here's where your project stands today.", style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _inquiriesFuture = _loadInquiries();
                });
                await _inquiriesFuture;
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(15, 17, 15, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _inquiriesFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return _loadingCard(context);
                        }
                        final inquiries = snapshot.data ?? const [];
                        if (snapshot.hasError) {
                          return _messageCard(context, 'Could not load inquiries.', snapshot.error.toString());
                        }
                        if (inquiries.isEmpty) {
                          return _messageCard(context, 'No inquiries yet', 'Start by sending your project inquiry to DND.');
                        }
                        final latest = inquiries.last;
                        return InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => InquiryStatusScreen(onNavigate: widget.onNavigate, subject: (latest['project_type'] ?? 'Inquiry').toString(), project: 'Inquiry #${latest['inquiry_id'] ?? ''}', service: (latest['project_type'] ?? 'Service').toString(), location: (latest['preferred_location'] ?? '').toString(), description: (latest['description'] ?? '').toString(), status: (latest['status'] ?? 'Pending').toString(), inquiryId: latest['inquiry_id']?.toString(), dateSubmitted: latest['date_submitted']?.toString())),
                          ),
                          borderRadius: BorderRadius.circular(15),
                          child: _buildProjectCard(context, latest),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Text('Your workspace', style: TextStyle(color: AppColors.of(context).text, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 9,
                      mainAxisSpacing: 9,
                      childAspectRatio: 2,
                      children: [
                        _workspaceCard(context, Icons.chat_bubble_outline, 'Send inquiry', () => Navigator.push(context, MaterialPageRoute(builder: (_) => InquiryScreen(onNavigate: widget.onNavigate)))),
                        _workspaceCard(context, Icons.crop_free_rounded, 'Design studio', () => Navigator.push(context, MaterialPageRoute(builder: (_) => RoomUploadScreen(onNavigate: widget.onNavigate)))),
                        _workspaceCard(context, Icons.timeline_outlined, 'Project progress', () => widget.onNavigate(2)),
                        _workspaceCard(context, Icons.notifications_none_outlined, 'Notifications', () => widget.onNavigate(3)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text('Recent inquiries', style: TextStyle(color: AppColors.of(context).text, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _inquiriesFuture,
                      builder: (context, snapshot) {
                        final inquiries = snapshot.data ?? const [];
                        if (inquiries.isEmpty) return const SizedBox.shrink();
                        final recent = inquiries.reversed.take(3).toList();
                        return Column(children: recent.map((i) => _inquiryRow(context, i)).toList());
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.of(context).surface, borderRadius: BorderRadius.circular(15)),
      child: Center(child: CircularProgressIndicator(color: AppColors.of(context).primary)),
    );
  }

  Widget _messageCard(BuildContext context, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.of(context).surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.of(context).border.withOpacity(0.5))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: TextStyle(color: AppColors.of(context).text, fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 10, height: 1.4)),
      ]),
    );
  }

  Widget _buildProjectCard(BuildContext context, Map<String, dynamic> inquiry) {
    final status = (inquiry['status'] ?? 'Pending').toString();
    final title = (inquiry['project_type'] ?? 'Inquiry').toString();
    final location = (inquiry['preferred_location'] ?? '').toString();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.of(context).primary.withOpacity(0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('LATEST INQUIRY', style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 8, letterSpacing: 0.8)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppColors.of(context).primary.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
            child: Text(status, style: TextStyle(color: AppColors.of(context).primary, fontSize: 8, fontWeight: FontWeight.w500)),
          ),
        ]),
        const SizedBox(height: 10),
        Text(title, style: TextStyle(color: AppColors.of(context).text, fontSize: 15, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(location.isEmpty ? 'No location provided' : location, style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 9)),
        const SizedBox(height: 10),
        Text((inquiry['description'] ?? '').toString(), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 10, height: 1.4)),
      ]),
    );
  }

  Widget _workspaceCard(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: AppColors.of(context).surface, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          Icon(icon, color: AppColors.of(context).primary, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: TextStyle(color: AppColors.of(context).text, fontSize: 10))),
        ]),
      ),
    );
  }

  Widget _inquiryRow(BuildContext context, Map<String, dynamic> inquiry) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => InquiryStatusScreen(onNavigate: widget.onNavigate, subject: (inquiry['project_type'] ?? 'Inquiry').toString(), project: 'Inquiry #${inquiry['inquiry_id'] ?? ''}', service: (inquiry['project_type'] ?? 'Service').toString(), location: (inquiry['preferred_location'] ?? '').toString(), description: (inquiry['description'] ?? '').toString(), status: (inquiry['status'] ?? 'Pending').toString(), inquiryId: inquiry['inquiry_id']?.toString(), dateSubmitted: inquiry['date_submitted']?.toString()))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.of(context).surface, borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text((inquiry['project_type'] ?? 'Inquiry').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.of(context).text, fontSize: 10, fontWeight: FontWeight.w500)),
            const SizedBox(height: 3),
            Text((inquiry['preferred_location'] ?? '').toString(), maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.of(context).textSecondary, fontSize: 8)),
          ])),
          Text((inquiry['status'] ?? 'Pending').toString(), style: TextStyle(color: AppColors.of(context).primary, fontSize: 8)),
        ]),
      ),
    );
  }
}
