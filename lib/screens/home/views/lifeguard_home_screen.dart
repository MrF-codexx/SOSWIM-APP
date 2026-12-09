import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotifyapp/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:spotifyapp/components/soswim_logo.dart';
import 'package:spotifyapp/screens/auth/blocs/sign_in_bloc/sign_in_bloc.dart';
import 'package:spotifyapp/screens/logs/views/log_screen.dart';

class LifeguardHomeScreen extends StatefulWidget {
  const LifeguardHomeScreen({super.key});

  @override
  State<LifeguardHomeScreen> createState() => _LifeguardHomeScreenState();
}

class _LifeguardHomeScreenState extends State<LifeguardHomeScreen> {
  String _selectedFilter = 'All';

  final List<_AlertItem> _alerts = [
    _AlertItem(
      id: 'AL-104',
      swimmerName: 'Omar Khaled',
      zone: 'Zone A - North Shore',
      severity: 'Warning',
      reason: 'High heart rate & irregular stroke cadence',
      riskPercentage: 68,
      status: 'Open',
    ),
    _AlertItem(
      id: 'AL-103',
      swimmerName: 'Laila Mansour',
      zone: 'Zone B - Deep Buoy',
      severity: 'Critical',
      reason: 'Manual wristband SOS pressed',
      riskPercentage: 91,
      status: 'Acknowledged',
    ),
  ];

  Future<void> _confirmSignOut(BuildContext context) async {
    final signInBloc = context.read<SignInBloc>();
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF072F5E),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.16),
            ),
          ),
          title: const Text(
            'Log out',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Are you sure you want to log out of Lifeguard Duty?',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0A3D7A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Log out',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );

    if (shouldSignOut == true) {
      signInBloc.add(SignOutRequired());
    }
  }

  void _openLogs(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LogScreen(),
      ),
    );
  }

  void _showLifeguardDetails(BuildContext context) {
    final lifeguard = context.read<AuthenticationBloc>().state.user?.lifeguard;
    if (lifeguard == null) return;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF072F5E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lifeguard Duty Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              _InfoRow(label: 'Full Name', value: lifeguard.fullName),
              _InfoRow(label: 'Email', value: lifeguard.email),
              _InfoRow(label: 'Phone', value: lifeguard.phoneNumber),
              _InfoRow(
                label: 'Duty Status',
                value: lifeguard.isActive ? 'Active' : 'Inactive',
              ),
            ],
          ),
        );
      },
    );
  }

  List<_AlertItem> get _filteredAlerts {
    if (_selectedFilter == 'All') return _alerts;
    if (_selectedFilter == 'Critical') {
      return _alerts.where((a) => a.severity == 'Critical').toList();
    }
    return _alerts.where((a) => a.status == _selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lifeguard = context.watch<AuthenticationBloc>().state.user?.lifeguard;
    final displayName = lifeguard?.fullName ?? 'Lifeguard';
    final openAlertsCount = _alerts.where((a) => a.status == 'Open').length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A4585),
              Color(0xFF062956),
              Color(0xFF031733),
            ],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top Header
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _HeaderIconButton(
                              icon: Icons.badge_outlined,
                              tooltip: 'Lifeguard Info',
                              onTap: () => _showLifeguardDetails(context),
                            ),
                          ),
                          const SoswimBadge(size: 56),
                          Align(
                            alignment: Alignment.centerRight,
                            child: _HeaderIconButton(
                              icon: Icons.logout_rounded,
                              tooltip: 'Log out',
                              onTap: () => _confirmSignOut(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // Duty Header
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'On Duty, $displayName',
                                  style: const TextStyle(
                                    fontSize: 23,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Stanley Beach • Lifeguard Command',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: Colors.white.withValues(alpha: 0.74),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2EC4B6)
                                  .withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFF69F0AE)
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                color: Color(0xFF69F0AE),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Summary Stat Cards (Active Swimmers & Open Alerts only)
                      Row(
                        children: [
                          const Expanded(
                            child: _StatCard(
                              icon: Icons.pool_rounded,
                              label: 'Active Swimmers',
                              value: '14',
                              accentColor: Color(0xFF48CAE4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: Icons.warning_amber_rounded,
                              label: 'Open Alerts',
                              value: openAlertsCount.toString(),
                              accentColor: openAlertsCount > 0
                                  ? const Color(0xFFFFB703)
                                  : const Color(0xFF69F0AE),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Duty Logs Action Card
                      InkWell(
                        onTap: () => _openLogs(context),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            color: Colors.white.withValues(alpha: 0.08),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF69F0AE)
                                      .withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.edit_note_rounded,
                                  color: Color(0xFF69F0AE),
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Duty Logs & Notes',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Record patrol observations or zone notes',
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.68),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),

                      const Text(
                        'Distress Alerts',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Filter Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: ['All', 'Open', 'Critical', 'Resolved']
                              .map((filter) {
                            final selected = _selectedFilter == filter;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: selected,
                                onSelected: (_) {
                                  setState(() => _selectedFilter = filter);
                                },
                                selectedColor: const Color(0xFF00B4D8),
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.08),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? const Color(0xFF031936)
                                      : Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                                side: BorderSide(
                                  color: selected
                                      ? const Color(0xFF00B4D8)
                                      : Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (_filteredAlerts.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white.withValues(alpha: 0.06),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Text(
                            'No alerts in "$_selectedFilter".',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        )
                      else
                        ..._filteredAlerts.map((alert) {
                          final isCritical = alert.severity == 'Critical';
                          final isResolved = alert.status == 'Resolved';
                          final accent = isResolved
                              ? const Color(0xFF69F0AE)
                              : isCritical
                                  ? Colors.redAccent
                                  : const Color(0xFFFFB703);

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color: Colors.white.withValues(alpha: 0.08),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      alert.swimmerName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: accent.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${alert.severity} • ${alert.riskPercentage}%',
                                        style: TextStyle(
                                          color: accent,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  alert.zone,
                                  style: const TextStyle(
                                    color: Color(0xFF48CAE4),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  alert.reason,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: alert.riskPercentage / 100.0,
                                    minHeight: 6,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.12),
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(accent),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Status: ${alert.status}',
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.7),
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    if (!isResolved)
                                      TextButton(
                                        onPressed: () {
                                          setState(() {
                                            alert.status =
                                                alert.status == 'Open'
                                                    ? 'Acknowledged'
                                                    : 'Resolved';
                                          });
                                        },
                                        child: Text(
                                          alert.status == 'Open'
                                              ? 'Acknowledge'
                                              : 'Mark Resolved',
                                          style: const TextStyle(
                                            color: Color(0xFF48CAE4),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              // Floating Glass Bottom Navigation Bar
              Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  6,
                  18,
                  MediaQuery.of(context).padding.bottom > 0
                      ? MediaQuery.of(context).padding.bottom + 6
                      : 14,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      const _GlassNavItem(
                        icon: Icons.dashboard_rounded,
                        label: 'Dashboard',
                        isSelected: true,
                      ),
                      const _GlassNavItem(
                        icon: Icons.warning_amber_rounded,
                        label: 'Alerts',
                        isSelected: false,
                      ),
                      _GlassNavItem(
                        icon: Icons.edit_note_rounded,
                        label: 'Logs',
                        isSelected: false,
                        onTap: () => _openLogs(context),
                      ),
                      _GlassNavItem(
                        icon: Icons.badge_outlined,
                        label: 'Duty Info',
                        isSelected: false,
                        onTap: () => _showLifeguardDetails(context),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _GlassNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? const Color(0xFF48CAE4)
        : Colors.white.withValues(alpha: 0.65);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertItem {
  final String id;
  final String swimmerName;
  final String zone;
  final String severity;
  final String reason;
  final int riskPercentage;
  String status;

  _AlertItem({
    required this.id,
    required this.swimmerName,
    required this.zone,
    required this.severity,
    required this.reason,
    required this.riskPercentage,
    required this.status,
  });
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: 0.08),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
