import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/model/inbox_request_model.dart';
import 'package:vivahbharath_app/model/view_request.dart';
import 'package:vivahbharath_app/provider/home_provider.dart';
import 'package:vivahbharath_app/provider/inbox_provider.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';
import 'package:vivahbharath_app/view/custom/request_actions.dart';
import 'package:vivahbharath_app/view/dashboard/matche_screen.dart';
import 'package:vivahbharath_app/view/dashboard/search_screen.dart';
import 'package:vivahbharath_app/view/drawer/common_activity.dart';

enum RequestType {
  name('Name', 'name', Icons.badge_outlined),
  photo('Photo', 'photos', Icons.photo_camera_outlined),
  number('Number', 'number', Icons.call_outlined),
  horoscope('Horoscope', 'horoscope', Icons.auto_awesome_outlined);

  const RequestType(this.label, this.noun, this.icon);
  final String label;
  final String noun;
  final IconData icon;

  /// The request type sent to the API.
  ViewRequestType get api => switch (this) {
        RequestType.name => ViewRequestType.name,
        RequestType.photo => ViewRequestType.photo,
        RequestType.number => ViewRequestType.mobile,
        RequestType.horoscope => ViewRequestType.horoscope,
      };
}

RequestState _toState(ActStatus s) => RequestState.values.byName(s.name);

class ManageRequestScreen extends StatefulWidget {
  const ManageRequestScreen({
    super.key,
    this.initialTab = 0,
    this.initialType = RequestType.photo,
    this.initialFilter = ActStatus.pending,
    this.onView,
    this.onOpenProfile,
    this.showBottomNav = true,
  });

  /// 0 = Received, 1 = Sent.
  final int initialTab;
  final RequestType initialType;

  /// Which tile is selected first (null = all).
  final ActStatus? initialFilter;

  /// Open the approved name / photo / number / horoscope.
  final void Function(InboxRequest request)? onView;
  final void Function(InboxRequest request)? onOpenProfile;
  final bool showBottomNav;

  @override
  State<ManageRequestScreen> createState() => _ManageRequestScreenState();
}

class _ManageRequestScreenState extends State<ManageRequestScreen> {
  late int _tab =
      widget.initialFilter == ActStatus.withdrawn ? 1 : widget.initialTab;
  late RequestType _type = widget.initialType;
  late ActStatus? _filter = widget.initialFilter;
  final RequestFeed _feed = RequestFeed();

  bool get _received0 => _tab == 0;
  bool get _withdrawnView => _filter == ActStatus.withdrawn;
  RequestDirection get _dir =>
      _received0 ? RequestDirection.received : RequestDirection.sent;

  InboxProvider get _home => context.read<InboxProvider>();

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool resetCounts = false}) => _feed.load(
        _home,
        _dir,
        _filter == null ? null : _toState(_filter!),
        _type.api,
        onChange: _changed,
        resetCounts: resetCounts,
      );

  void _pickFilter(ActStatus? s) {
    if (s == _filter) return;
    final tabChanged = s == ActStatus.withdrawn && _tab != 1;
    setState(() {
      _filter = s;
      if (s == ActStatus.withdrawn) _tab = 1; // withdrawn = sent only
    });
    _load(resetCounts: tabChanged);
  }

  void _pickTab(int i) {
    if (i == _tab) return;
    setState(() => _tab = i);
    _load(resetCounts: true);
  }

  void _pickType(RequestType t) {
    if (t == _type) return;
    setState(() => _type = t);
    _load(resetCounts: true);
  }

  void _toast(String msg) {
    if (mounted) showActivityToast(context, msg);
  }

  /// Shows [error] or [success], and reloads the list after a change.
  Future<void> _after(String? error, String success) async {
    _toast(error ?? success);
    if (error == null) await _load();
  }

  Future<void> _approve(InboxRequest r) async =>
      _after(await _feed.accept(r, _changed), '${_type.label} shared');

  Future<void> _decline(InboxRequest r) async =>
      _after(await _feed.decline(r, _changed), 'Request declined');

  Future<void> _withdraw(InboxRequest r) async {
    final ok = await confirmAction(
      context,
      title: 'Withdraw your request?',
      message:
          'Your ${_type.label.toLowerCase()} request will be removed for both of you. You can send it again later from their profile.',
      confirm: 'Withdraw',
    );
    if (!ok || !mounted) return;
    await _after(await _feed.withdraw(r, _changed), 'Request withdrawn');
  }

  Future<void> _delete(InboxRequest r) async {
    final ok = await confirmAction(
      context,
      title: 'Delete this withdrawn request?',
      message: 'It will be removed from your Withdrawn list.',
      confirm: 'Delete',
    );
    if (!ok || !mounted) return;
    await _after(await _feed.delete(r, _changed), 'Removed from Withdrawn');
  }

  Future<void> _deleteDeclined(InboxRequest r) async {
    final ok = await confirmAction(
      context,
      title: 'Delete this declined request?',
      message: 'It will be removed from your list only.',
      confirm: 'Delete',
    );
    if (!ok || !mounted) return;
    await _after(
        await _feed.deleteDeclined(r, _changed), 'Request deleted');
  }

  Future<void> _revoke(InboxRequest r) async {
    final ok = await confirmAction(
      context,
      title: 'Revoke access?',
      message: 'This member will no longer be able to see your ${_type.noun}.',
      confirm: 'Revoke',
    );
    if (!ok || !mounted) return;
    await _after(await _feed.decline(r, _changed), 'Access revoked');
  }

  (String, String) get _header {
    final n = _type.noun;
    if (_received0) {
      return switch (_filter) {
        ActStatus.pending => ('Pending List', 'Members waiting for your approval'),
        ActStatus.accepted => ('Accepted List', 'Members you shared your $n with'),
        ActStatus.declined => ('Declined List', 'Requests you declined'),
        _ => ('All Requests', 'Members who asked to see your $n'),
      };
    }
    return switch (_filter) {
      ActStatus.pending => ('Pending List', 'Waiting for their approval'),
      ActStatus.accepted => ('Accepted List', 'Members who shared their $n'),
      ActStatus.declined => ('Declined List', 'Members who declined your request'),
      ActStatus.withdrawn => ('Withdrawn List', 'Requests you withdrew'),
      null => ('All Requests', "Requests you've sent"),
    };
  }

  @override
  Widget build(BuildContext context) {
    final rows = _feed.items;
    final (title, subtitle) = _header;
    final received = _received0 && !_withdrawnView;
    final counts = <ActStatus, int>{
      for (final s in ActStatus.values) s: _feed.count(_toState(s)),
    };

    return ActivityPage(
      title: 'Manage Request',
      children: [
        const SearchTopBar(title: 'Manage your request'),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                ActStatRow(
                  counts: counts,
                  selected: _filter,
                  onPick: _pickFilter,
                ),
                const SizedBox(height: 18),
                ActListHeader(
                  title: title,
                  subtitle: subtitle,
                  onShowAll: _filter == null ? null : () => _pickFilter(null),
                ),
                const SizedBox(height: 12),

                // Request type tiles. The server only counts the selected type.
                Row(
                  children: [
                    for (final t in RequestType.values) ...[
                      if (t != RequestType.name) const SizedBox(width: 8),
                      Expanded(
                        child: _TypeTile(
                          type: t,
                          pending: t == _type && !_withdrawnView
                              ? _feed.count(RequestState.pending)
                              : 0,
                          selected: t == _type,
                          onTap: () => _pickType(t),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                if (!_withdrawnView) ...[
                  ActSegmented(
                    labels: const ['Received', 'Sent'],
                    index: _tab,
                    onPick: _pickTab,
                  ),
                  const SizedBox(height: 14),
                ],

                if (received && rows.isNotEmpty) ...[
                  _Info(
                    text:
                        'Approving lets only that member see your ${_type.noun}. You can revoke access anytime.',
                  ),
                  const SizedBox(height: 12),
                ],
                if (rows.isEmpty && (_feed.loading || !_feed.loaded))
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (rows.isEmpty && _feed.error != null) ...[
                  ActEmpty(icon: Icons.wifi_off_rounded, text: _feed.error!),
                  TextButton(
                    onPressed: _load,
                    child: const Text('Try again'),
                  ),
                ] else if (rows.isEmpty)
                  ActEmpty(icon: _type.icon, text: _emptyText()),
                for (final r in rows) ...[
                  ActivityCard(
                    person: requestPersonOf(r),
                    highlight: !r.isSent && r.status == RequestState.pending,
                    noteIcon: r.status == RequestState.withdrawn
                        ? Icons.undo_rounded
                        : _type.icon,
                    note: _note(r),
                    actions: _actions(r),
                    onTap: () => widget.onOpenProfile?.call(r),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _note(InboxRequest r) {
    final when = r.timeAgo;
    final t = _type.label.toLowerCase();
    if (r.status == RequestState.withdrawn) {
      return r.isSent
          ? 'You withdrew your $t request · sent $when'
          : 'Withdrew their $t request · sent $when';
    }
    return r.isSent
        ? 'You asked to see their ${_type.noun} · $when'
        : 'Asked to see your ${_type.noun} · $when';
  }

  String _emptyText() {
    final dir = _received0 ? 'received' : 'sent';
    final t = _type.label.toLowerCase();
    return switch (_filter) {
      ActStatus.pending => 'No pending $dir $t requests.',
      ActStatus.accepted => 'No accepted $dir $t requests.',
      ActStatus.declined => 'No declined $dir $t requests.',
      ActStatus.withdrawn => 'No withdrawn $t requests.',
      null => 'No $dir $t requests.',
    };
  }

  Widget _actions(InboxRequest r) {
    if (_feed.isBusy(r)) {
      return actStatus('Updating…', Icons.hourglass_top_rounded, ActTone.waiting);
    }
    final received = !r.isSent;
    switch (r.status) {
      case RequestState.pending:
        if (received) {
          return r.canRespond
              ? actPair(
                  actOutline('Decline', Icons.close_rounded, () => _decline(r)),
                  actPrimary('Approve', Icons.check_rounded, () => _approve(r)),
                )
              : actStatus('Pending', Icons.schedule_rounded, ActTone.waiting);
        }
        final waiting =
            actStatus('Awaiting response', Icons.schedule_rounded, ActTone.waiting);
        return r.canWithdraw
            ? actPair(waiting,
                actOutline('Withdraw', Icons.undo_rounded, () => _withdraw(r)))
            : waiting;
      case RequestState.accepted:
        if (received) {
          return r.canRespond
              ? actStatusWithLink('${_type.label} shared', ActTone.ok,
                  'Revoke access', () => _revoke(r))
              : actStatus(
                  '${_type.label} shared', Icons.check_rounded, ActTone.ok);
        }
        return actPair(
          actStatus('Approved', Icons.check_rounded, ActTone.ok),
          actPrimary('View ${_type.noun}', Icons.visibility_outlined,
              () => widget.onView?.call(r)),
        );
      case RequestState.declined:
        final declined = received && r.canRespond
            ? actStatusWithLink(
                'Declined', ActTone.bad, 'Approve', () => _approve(r))
            : actStatus('Declined', Icons.close_rounded, ActTone.bad);
        if (!canDeleteDeclinedRequest(r)) return declined;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            declined,
            const SizedBox(height: 8),
            actOutline('Delete', Icons.delete_outline_rounded,
                () => _deleteDeclined(r)),
          ],
        );
      case RequestState.withdrawn:
        final pill = actStatus('Withdrawn', Icons.undo_rounded, ActTone.waiting);
        return canDeleteWithdrawnRequest(r)
            ? actPair(
                pill,
                actOutline(
                    'Delete', Icons.delete_outline_rounded, () => _delete(r)))
            : pill;
    }
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.type,
    required this.pending,
    required this.selected,
    required this.onTap,
  });

  final RequestType type;
  final int pending;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.navy;
    return Semantics(
      selected: selected,
      button: true,
      label: '${type.label} requests, $pending pending',
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: selected ? AppColors.tealMid : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                  color:
                      selected ? AppColors.tealMid : AppColors.blueTintBorder),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onTap,
              child: SizedBox(
                height: 66,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    matchIcon(type.icon, type.label.toLowerCase(),
                        size: 21,
                        color: selected ? Colors.white : AppColors.tealMid),
                    const SizedBox(height: 5),
                    Text(
                      type.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (pending > 0)
            Positioned(
              top: -6,
              right: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  '$pending',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blueTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          matchIcon(Icons.lock_outline_rounded, 'lock',
              size: 16, color: AppColors.link),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 12.5, height: 1.4, color: AppColors.link),
            ),
          ),
        ],
      ),
    );
  }
}