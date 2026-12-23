import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class AdminMenuScreen extends StatefulWidget {
  final String displayName;

  const AdminMenuScreen({super.key, this.displayName = 'there'});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  int _selectedIndex = 0;

  static const _sections = [
    _AdminSection('Overview', Icons.dashboard_outlined),
    _AdminSection('Inquiries', Icons.inbox_outlined),
    _AdminSection('Projects', Icons.apartment_outlined),
    _AdminSection('Users', Icons.people_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Admin workspace'),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(Icons.admin_panel_settings, color: colors.primary),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _overview(colors),
          _unavailableSection(
            colors,
            title: 'Inquiry management',
            description:
                'Review client requests, inspect reference photos, and update '
                'their status.',
            icon: Icons.inbox_outlined,
          ),
          _unavailableSection(
            colors,
            title: 'Project management',
            description:
                'Review projects, track progress, and update project status.',
            icon: Icons.apartment_outlined,
          ),
          _unavailableSection(
            colors,
            title: 'User management',
            description:
                'Browse client and administrator accounts and manage access.',
            icon: Icons.people_outline,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          for (final section in _sections)
            NavigationDestination(
              icon: Icon(section.icon),
              label: section.label,
            ),
        ],
      ),
    );
  }

  Widget _overview(AppPalette colors) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'DND BUILDAI · ADMIN',
          style: TextStyle(
            color: colors.primary,
            fontSize: 9,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Welcome, ${widget.displayName}.',
          style: TextStyle(
            color: colors.text,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Your administration workspace.',
          style: TextStyle(color: colors.textSecondary, fontSize: 12),
        ),
        const SizedBox(height: 20),
        _connectionNotice(colors),
        const SizedBox(height: 22),
        Text(
          'Workspace',
          style: TextStyle(
            color: colors.text,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        for (var index = 1; index < _sections.length; index++) ...[
          _sectionCard(colors, _sections[index]),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _connectionNotice(AppPalette colors) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.primary.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Admin data is not connected',
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'This is a UI-only workspace. The current API has no '
                  'admin-wide inquiry, project, or user endpoints, so no '
                  'counts or records are shown.',
                  style: TextStyle(
                    color: colors.textSecondary,
                    fontSize: 10,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(AppPalette colors, _AdminSection section) {
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          setState(() {
            _selectedIndex = _sections.indexOf(section);
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(section.icon, color: colors.primary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  section.label,
                  style: TextStyle(
                    color: colors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unavailableSection(
    AppPalette colors, {
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: colors.primary, size: 42),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.text,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.textSecondary,
                fontSize: 11,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            _connectionNotice(colors),
            const SizedBox(height: 14),
            Text(
              'No records loaded',
              style: TextStyle(color: colors.textSecondary, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSection {
  final String label;
  final IconData icon;

  const _AdminSection(this.label, this.icon);
}
