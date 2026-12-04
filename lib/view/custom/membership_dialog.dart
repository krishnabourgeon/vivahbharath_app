import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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

/// Placeholder quotas until the API sends real usage numbers.
// TODO: fill used/limit from the subscription API once the backend sends them.
const List<MembershipQuota> defaultMembershipQuotas = [
  MembershipQuota(label: 'Interests', icon: Icons.favorite_border_rounded),
  MembershipQuota(label: 'Name requests', icon: Icons.badge_outlined),
  MembershipQuota(label: 'Photo requests', icon: Icons.photo_outlined),
  MembershipQuota(label: 'Horoscope requests', icon: Icons.auto_awesome_outlined),
  MembershipQuota(label: 'Number requests', icon: Icons.dialpad_rounded),
  MembershipQuota(label: 'Contacts', icon: Icons.call_outlined),
  MembershipQuota(label: 'Shortlists', icon: Icons.star_border_rounded),
  MembershipQuota(label: 'Messages', icon: Icons.chat_bubble_outline_rounded),
];

const _coralA = Color(0xFF1B6670);
const _coralB = Color(0xFF0E4A55);
const _coral = Color(0xFF2F858C);
const _tint = Color(0xFFFDECE8);
const _border = Color(0xFFF6D9D2);
const _ink = Color(0xFF15263D);
const _muted = Color(0xFF7A8594);

/// Opens the "Your membership" popup.
Future<void> showMembershipDialog(
  BuildContext context, {
  required String planName,
  DateTime? validTill,
  List<MembershipQuota> quotas = defaultMembershipQuotas,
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

class MembershipDialog extends StatelessWidget {
  const MembershipDialog({
    super.key,
    required this.planName,
    this.validTill,
    this.quotas = defaultMembershipQuotas,
  });

  final String planName;
  final DateTime? validTill;
  final List<MembershipQuota> quotas;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String _date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Two columns on normal phones and up, one on very narrow screens.
    final columns = width < 340 ? 1 : 2;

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
                _header(context),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                    child: Column(
                      children: [
                        _grid(columns),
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

  Widget _header(BuildContext context) {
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
                        child: Text('Valid till ${_date(validTill!)}',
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

  Widget _grid(int columns) {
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
