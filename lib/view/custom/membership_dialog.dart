import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/model/current_subscription_model.dart'
    as sub;
import 'package:vivahbharath_app/provider/drawer_provider.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';

/// One quota row in the membership popup ("Interests · 1 of 200 used").
class MembershipQuota {
  const MembershipQuota({
    required this.label,
    required this.icon,
    this.used = 0,
    this.limit = 0,
  });

  final String label;
  final IconData icon;
  final int used;
  final int limit;

  int get left => (limit - used).clamp(0, limit < 0 ? 0 : limit);
  double get progress => limit <= 0 ? 0 : (used / limit).clamp(0.0, 1.0);
}

// ─────────────────────────────────────────────────────────────────────────────
//  subscription/current → UI helpers (also used by the profile screen)
// ─────────────────────────────────────────────────────────────────────────────

/// Icon for each usage key sent by `subscription/current`.
IconData membershipIconFor(String key) {
  switch (key) {
    case 'interests':
      return Icons.favorite_border_rounded;
    case 'profile_views':
      return Icons.visibility_outlined;
    case 'contact_views':
      return Icons.call_outlined;
    case 'requests':
      return Icons.mark_email_unread_outlined;
    case 'shortlists':
      return Icons.star_border_rounded;
    default:
      return Icons.check_circle_outline_rounded;
  }
}

/// Fallback labels when the API leaves `label` empty.
const Map<String, String> _defaultLabels = {
  'interests': 'Interests',
  'profile_views': 'Profile views',
  'contact_views': 'Contact views',
  'requests': 'Requests',
  'shortlists': 'Shortlists',
};

/// The usage blocks of a plan in display order, keyed by API name.
/// Blocks the API didn't send are left out.
List<MapEntry<String, sub.ContactViews>> membershipUsageEntries(
    sub.Usage? usage) {
  if (usage == null) return const [];
  final all = <String, sub.ContactViews?>{
    'interests': usage.interests,
    'profile_views': usage.profileViews,
    'contact_views': usage.contactViews,
    'requests': usage.requests,
    'shortlists': usage.shortlists,
  };
  return [
    for (final e in all.entries)
      if (e.value != null) MapEntry(e.key, e.value!),
  ];
}

/// Label for one usage block: the API's label, else a readable default.
String membershipLabelFor(String key, sub.ContactViews v) {
  final label = v.label?.trim() ?? '';
  return label.isNotEmpty ? label : (_defaultLabels[key] ?? key);
}

/// Builds the popup's quota rows from the `subscription/current` usage.
List<MembershipQuota> membershipQuotasFrom(sub.Usage? usage) => [
      for (final e in membershipUsageEntries(usage))
        MembershipQuota(
          label: membershipLabelFor(e.key, e.value),
          icon: membershipIconFor(e.key),
          used: e.value.used ?? 0,
          limit: e.value.limit ?? 0,
        ),
    ];

/// Parses the plan's `end_date` (`yyyy-MM-dd` or a full ISO timestamp).
DateTime? membershipEndDate(sub.Plan? plan) {
  final raw = plan?.endDate?.trim();
  if (raw == null || raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Feb 2027".
String formatMembershipDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';

const _coralB = Color(0xFF0E4A55);
const _coral = Color(0xFF2F858C);
const _tint = Color(0xFFFDECE8);
const _border = Color(0xFFF6D9D2);
const _ink = Color(0xFF15263D);
const _muted = Color(0xFF7A8594);

/// Opens the "Your membership" popup.
///
/// Plan name, expiry and quotas come from `subscription/current`, fetched when
/// the popup opens. [planName] is shown while that loads (or if the API sends
/// no plan name). Pass [quotas] to skip the API and show fixed numbers.
Future<void> showMembershipDialog(
  BuildContext context, {
  String? planName,
  DateTime? validTill,
  List<MembershipQuota>? quotas,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black54,
    builder: (_) => MembershipDialog(
      planName: planName,
      validTill: validTill,
      quotas: quotas,
    ),
  );
}

class MembershipDialog extends StatefulWidget {
  const MembershipDialog({
    super.key,
    this.planName,
    this.validTill,
    this.quotas,
  });

  final String? planName;
  final DateTime? validTill;

  /// Fixed quotas. When null the dialog loads them from the API.
  final List<MembershipQuota>? quotas;

  @override
  State<MembershipDialog> createState() => _MembershipDialogState();
}

class _MembershipDialogState extends State<MembershipDialog> {
  bool get _useApi => widget.quotas == null;

  @override
  void initState() {
    super.initState();
    if (_useApi) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<DrawerProvider>().currentSubscription();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Two columns on normal phones and up, one on very narrow screens.
    final columns = width < 340 ? 1 : 2;

    final drawer = _useApi ? context.watch<DrawerProvider>() : null;
    final plan = drawer?.currentSubscriptionModel?.data?.plan;
    final apiName = plan?.name?.trim() ?? '';
    final fallbackName = widget.planName?.trim() ?? '';
    final planName = apiName.isNotEmpty
        ? apiName
        : fallbackName.isNotEmpty
            ? fallbackName
            : 'Your plan';
    final validTill = membershipEndDate(plan) ?? widget.validTill;
    final quotas = widget.quotas ?? membershipQuotasFrom(plan?.usage);

    final Widget content;
    if (drawer != null && quotas.isEmpty) {
      // Nothing to show yet: still loading, failed, or no usage on the plan.
      final error = drawer.currentSubscriptionError;
      content = _StatusBox(
        loading: drawer.currentSubscriptionLoading ||
            (drawer.currentSubscriptionModel == null && error == null),
        message: error ?? 'No usage details for this plan yet.',
        onRetry: error == null ? null : () => drawer.currentSubscription(),
      );
    } else {
      content = _grid(columns, quotas);
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Material(
            color: const Color(0xFFFFF8F6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context, planName, validTill),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      children: [
                        content,
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _coral,
                              side: const BorderSide(color: _coral),
                              shape: const StadiumBorder(),
                              backgroundColor: Colors.white,
                            ),
                            child: Text('Close',
                                style: GoogleFonts.dmSans(
                                    fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, String planName, DateTime? validTill) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 8, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.tealB, _coralB],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR MEMBERSHIP',
                    style: GoogleFonts.dmSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Colors.white.withValues(alpha: 0.9))),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(planName,
                        style: GoogleFonts.fraunces(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    if (validTill != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                            'Valid till ${formatMembershipDate(validTill)}',
                            style: GoogleFonts.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: Colors.white)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _grid(int columns, List<MembershipQuota> quotas) {
    final rows = <Widget>[];
    for (var i = 0; i < quotas.length; i += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: 10),
              Expanded(
                child: i + c < quotas.length
                    ? _QuotaTile(quota: quotas[i + c])
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ));
    }
    return Column(children: rows);
  }
}

class _StatusBox extends StatelessWidget {
  const _StatusBox({
    required this.loading,
    required this.message,
    this.onRetry,
  });

  final bool loading;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: _coral)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.dmSans(fontSize: 13, color: _muted)),
                  if (onRetry != null)
                    TextButton(
                      onPressed: onRetry,
                      style: TextButton.styleFrom(foregroundColor: _coral),
                      child: Text('Retry',
                          style: GoogleFonts.dmSans(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
      ),
    );
  }
}

class _QuotaTile extends StatelessWidget {
  const _QuotaTile({required this.quota});
  final MembershipQuota quota;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _tint,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(quota.icon, size: 16, color: _coral),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(quota.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                            height: 1.2)),
                    const SizedBox(height: 2),
                    Text('${quota.used} of ${quota.limit} used',
                        style: GoogleFonts.dmSans(fontSize: 11, color: _muted)),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${quota.left}',
                      style: GoogleFonts.dmSans(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                          height: 1.1)),
                  Text('left',
                      style: GoogleFonts.dmSans(fontSize: 10, color: _muted)),
                ],
              ),
            ],
          ),
          const Spacer(),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: quota.progress,
              minHeight: 4,
              backgroundColor: const Color(0xFFF4E3DF),
              valueColor: const AlwaysStoppedAnimation(_coral),
            ),
          ),
        ],
      ),
    );
  }
}
