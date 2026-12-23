import 'package:material_ui/material_ui.dart';

import '../../Widgets/client_bottom_nav.dart';
import '../../Widgets/client_widgets.dart';
import '../../Widgets/design_widgets.dart';
import '../../theme/app_colors.dart';
import 'project_progress.dart';

class EstimateQuotationScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigate;

  const EstimateQuotationScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(
            eyebrow: 'CLIENT · PRJ-026',
            title: 'Estimate & quotation',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rivera Residence',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Supplier-based interior materials · Revision 02',
                    style: TextStyle(color: c.textSecondary, fontSize: 9),
                  ),
                  const SizedBox(height: 16),
                  const SectionLabel('Materials estimate'),
                  const SizedBox(height: 10),
                  _materialRow(
                    c,
                    'Oak-look LVP flooring',
                    'Vic Enterprises · 26 m²',
                    formatPeso(28600),
                  ),
                  const SizedBox(height: 8),
                  _materialRow(
                    c,
                    'Warm white interior paint',
                    'Vic Enterprises · 2 × 4 L',
                    formatPeso(6240),
                  ),
                  const SizedBox(height: 8),
                  _materialRow(
                    c,
                    'Oak slat accent panels',
                    'Vic Enterprises · 8 panels',
                    formatPeso(11208),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        const KeyValueRow(
                          label: 'Materials subtotal',
                          value: '₱46,048.00',
                        ),
                        KeyValueRow(
                          label: 'Supplier',
                          value: 'Vic Enterprises',
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const SectionLabel('Project quotation'),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'QUOTATION · Q-026-014',
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 7,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const StatusChip(label: 'Ready for review'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const KeyValueRow(
                          label: 'Materials',
                          value: '₱46,048.00',
                        ),
                        const KeyValueRow(
                          label: 'Labor & installation',
                          value: '₱28,500.00',
                        ),
                        const KeyValueRow(
                          label: 'Project total',
                          value: '₱74,548.00',
                          bold: true,
                          last: true,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sample quotation for review only. Final pricing '
                          'requires administrator confirmation.',
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 8,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppOutlineButton(
                    label: 'Request a revision (contact DND)',
                    icon: Icons.edit_outlined,
                    onPressed: () => showComingSoon(
                      context,
                      'Quotation revision request',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
            child: AppPrimaryButton(
              label: 'Accept quotation',
              icon: Icons.check,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ContractScreen(onNavigate: onNavigate),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(
        currentIndex: 2,
        onTap: onNavigate ??
            (_) => Navigator.of(context).popUntil((route) => route.isFirst),
      ),
    );
  }

  Widget _materialRow(
    AppPalette c,
    String name,
    String source,
    String price,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(Icons.inventory_2_outlined, size: 16, color: c.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 9,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  source,
                  style: TextStyle(color: c.textSecondary, fontSize: 7),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: TextStyle(
              color: c.text,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class ContractScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;

  const ContractScreen({super.key, this.onNavigate});

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  bool _accepted = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        children: [
          const ScreenHeader(
            eyebrow: 'CLIENT · PRJ-026',
            title: 'Contract',
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(15, 16, 15, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Interior finishes agreement',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rivera Residence · Contract CN-026-014',
                    style: TextStyle(color: c.textSecondary, fontSize: 9),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      children: const [
                        KeyValueRow(
                          label: 'Contract status',
                          value: 'Pending client review',
                        ),
                        KeyValueRow(
                          label: 'Quoted project total',
                          value: '₱74,548.00',
                        ),
                        KeyValueRow(
                          label: 'Target completion',
                          value: '20 Nov 2026',
                        ),
                        KeyValueRow(
                          label: 'Scope',
                          value: 'Interior finishes only',
                          last: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const NoteBox(
                    icon: Icons.description_outlined,
                    text:
                        'Review the work scope, pricing and schedule with '
                        'DND before signing. This prototype does not create '
                        'a legally binding contract.',
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _accepted ? 'Review recorded locally' : 'Terms to review',
                    style: TextStyle(
                      color: c.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The project covers approved interior finishes, '
                    'materials and installation at the listed project '
                    'location. Any changes to the agreed scope or dates '
                    'must be reviewed with the DND coordinator.',
                    style: TextStyle(
                      color: c.textSecondary,
                      fontSize: 9,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
            child: AppPrimaryButton(
              label: _accepted ? 'View project progress' : 'Accept sample terms',
              icon: _accepted ? Icons.arrow_forward : Icons.draw_outlined,
              onPressed: () {
                if (!_accepted) {
                  setState(() => _accepted = true);
                  return;
                }
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ProjectProgressScreen(onNavigate: widget.onNavigate),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: ClientBottomNav(
        currentIndex: 2,
        onTap: widget.onNavigate ??
            (_) => Navigator.of(context).popUntil((route) => route.isFirst),
      ),
    );
  }
}

