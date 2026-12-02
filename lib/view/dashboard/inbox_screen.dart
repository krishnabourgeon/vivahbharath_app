import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/model/inbox_interest_model.dart';
import 'package:vivahbharath_app/model/inbox_request_model.dart';
import 'package:vivahbharath_app/model/view_request.dart';
import 'package:vivahbharath_app/provider/home_provider.dart';
import 'package:vivahbharath_app/provider/inbox_provider.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';
import 'package:vivahbharath_app/view/custom/profile_badges.dart';
import 'package:vivahbharath_app/view/custom/request_actions.dart';
import 'package:vivahbharath_app/view/dashboard/matche_screen.dart';
import 'package:vivahbharath_app/view/dashboard/search_screen.dart';
import 'package:vivahbharath_app/view/drawer/common_activity.dart'
    show openChatWith, confirmAction;
import 'package:vivahbharath_app/view/drawer/manage_interset_screen.dart'
    show InterestFeed, activityPersonOf;

// ─────────────────────────────────────────────────────────────────────────────
//  Model
// ─────────────────────────────────────────────────────────────────────────────
enum InboxSection {
  interests('Interests', ['Received', 'Sent']),
  requests('Requests', ['Received', 'Sent']),
  shortlisted('Shortlisted', ['Shortlisted Me', 'Shortlisted By Me']),
  contacts('Contact Numbers View', ['By You', 'By Others']);

  const InboxSection(this.label, this.views);
  final String label;
  final List<String> views;
}

enum InboxStatus { pending, accepted, declined }

enum RequestKind {
  name('Name', 'name', Icons.badge_outlined),
  photo('Photo', 'photos', Icons.photo_camera_outlined),
  number('Number', 'number', Icons.call_outlined),
  horoscope('Horoscope', 'horoscope', Icons.auto_awesome_outlined);

  const RequestKind(this.label, this.noun, this.icon);
  final String label;
  final String noun; // "Asked to see your photos"
  final IconData icon;

  /// The request type sent to the API.
  ViewRequestType get api => switch (this) {
        RequestKind.name => ViewRequestType.name,
        RequestKind.photo => ViewRequestType.photo,
        RequestKind.number => ViewRequestType.mobile,
        RequestKind.horoscope => ViewRequestType.horoscope,
      };

  /// Kind of an API request (`name` / `photo` / `number` / `horoscope`).
  static RequestKind? ofApi(String typeKey) => switch (typeKey) {
        'name' => RequestKind.name,
        'photo' => RequestKind.photo,
        'number' => RequestKind.number,
        'horoscope' => RequestKind.horoscope,
        _ => null,
      };
}

enum HistoryRange {
  all('All time', 100000),
  today('Today', 0),
  week('Last 7 days', 7),
  month('Last 30 days', 30);

  const HistoryRange(this.label, this.maxDays);
  final String label;
  final int maxDays;
}

class InboxPerson {
  InboxPerson({
    required this.name,
    required this.lastSeen,
    required this.line1,
    required this.line2,
    required this.line3,
    this.id = 'VB[ID]',
    this.nameHidden = false,
    this.featured = false,
    this.verified = true,
    this.paid = false,
    this.photoRequested = false,
    this.online = false,
    this.shortlisted = false,
    this.photoUrl,
  });

  final String id;
  final String name;
  final String lastSeen;
  final String line1; // 25 Yrs · 5'2" · Hindu · Nair
  final String line2; // Masters Degree · Teacher
  final String line3; // Kozhikode · Kerala · India
  final bool nameHidden;
  final bool featured;
  final bool verified;
  final bool paid;
  final bool photoRequested;
  final bool online;
  final String? photoUrl;
  bool shortlisted;
}

class InboxEntry {
  InboxEntry(
    this.person, {
    required this.when,
    this.daysAgo = 0,
    this.status = InboxStatus.pending,
    this.kind,
    this.phone,
    this.api,
    this.request,
  });

  /// Interest entries built from `GET inbox/interests`.
  factory InboxEntry.fromInterest(Interest i) => InboxEntry(
        InboxPerson(
          id: i.profileId.isEmpty ? 'VB[ID]' : i.profileId,
          name: i.name,
          nameHidden: i.isNameHidden,
          lastSeen: i.isOnline ? 'Online now' : i.lastSeen,
          line1: i.line1,
          line2: i.line2,
          line3: i.line3,
          verified: i.verified,
          online: i.isOnline,
          shortlisted: i.isShortlisted,
          photoUrl: i.photo,
        ),
        when: i.timeAgo,
        status: switch (i.status) {
          InterestState.accepted => InboxStatus.accepted,
          InterestState.declined => InboxStatus.declined,
          _ => InboxStatus.pending,
        },
        api: i,
      );

  /// Request entries built from `GET inbox/requests`.
  factory InboxEntry.fromRequest(InboxRequest r, RequestKind fallbackKind) =>
      InboxEntry(
        InboxPerson(
          id: r.profileId.isEmpty ? 'VB[ID]' : r.profileId,
          name: r.name,
          nameHidden: r.isNameHidden,
          lastSeen: r.isOnline ? 'Online now' : r.lastSeen,
          line1: r.line1,
          line2: r.line2,
          line3: r.line3,
          verified: r.verified,
          online: r.isOnline,
          shortlisted: r.isShortlisted,
          photoUrl: r.photo,
        ),
        when: r.timeAgo,
        status: switch (r.status) {
          RequestState.accepted => InboxStatus.accepted,
          RequestState.declined => InboxStatus.declined,
          _ => InboxStatus.pending,
        },
        kind: RequestKind.ofApi(r.typeKey) ?? fallbackKind,
        request: r,
      );

  final InboxPerson person;
  final Interest? api; // interests only
  final InboxRequest? request; // requests only
  final String when; // "2 days ago", "today"
  final int daysAgo; // used by the Shortlisted History filter
  InboxStatus status;
  final RequestKind? kind; // requests only
  final String? phone; // contact numbers only
}

// ── Non-interest sections ────────────────────────────────────────────────────
// Interests and Requests load from the API (HomeProvider.inboxMatches /
// HomeProvider.getRequest). Shortlisted and Contact views have no API wired
// yet, so they start empty.
class InboxData {
  final List<InboxEntry> shortlistedMe = [];
  final List<InboxEntry> shortlistedByMe = [];
  final List<InboxEntry> contactsByYou = [];
  final List<InboxEntry> contactsByOthers = [];

  /// Contact views on the current package (0 until loaded from the API).
  int contactViewsUsed = 0;
  int contactViewsTotal = 0;
  String packageName = '';
}

// ─────────────────────────────────────────────────────────────────────────────
//  Screen
// ─────────────────────────────────────────────────────────────────────────────
class InboxScreen extends StatefulWidget {
  const InboxScreen({
    super.key,
    this.initialSection = InboxSection.interests,
    this.initialView = 0,
  });

  final InboxSection initialSection;

  /// 0 = Received / Shortlisted Me / By You, 1 = Sent / Shortlisted By Me / By Others.
  final int initialView;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final InboxData _data = InboxData();
  late InboxSection _section = widget.initialSection;
  late int _view = widget.initialView;
  InboxStatus? _status; // null = All
  RequestKind _kind = RequestKind.photo;
  HistoryRange _history = HistoryRange.all;
  final Set<InboxPerson> _interestSentTo = {};

  bool get _received => _view == 0;
  bool get _isInterests => _section == InboxSection.interests;
  bool get _isRequests => _section == InboxSection.requests;

  /// Sections whose list, counts and status filter come from the server.
  bool get _isServer => _isInterests || _isRequests;

  // ── Interests (API, shared with Manage Interest) ──────────────────────────
  InboxProvider get _home => context.read<InboxProvider>();
  final InterestFeed _feed = InterestFeed();
  final Expando<InboxEntry> _entries = Expando();

  InterestDirection get _iDir =>
      _received ? InterestDirection.received : InterestDirection.sent;
  InterestState? get _iStatus => switch (_status) {
        InboxStatus.pending => InterestState.pending,
        InboxStatus.accepted => InterestState.accepted,
        InboxStatus.declined => InterestState.declined,
        null => null,
      };

  /// Inbox has no Withdrawn filter, so withdrawn interests are left out here
  /// (they are listed under Manage Interest → Withdrawn).
  List<InboxEntry> get _interestEntries => [
        for (final i in _feed.items)
          if (i.status != InterestState.withdrawn)
            _entries[i] ??= InboxEntry.fromInterest(i),
      ];

  // ── Requests (API, shared with Manage Request) ───────────────────────────
  final RequestFeed _rFeed = RequestFeed();
  final Expando<InboxEntry> _rEntries = Expando();

  RequestDirection get _rDir =>
      _received ? RequestDirection.received : RequestDirection.sent;
  RequestState? get _rStatus => switch (_status) {
        InboxStatus.pending => RequestState.pending,
        InboxStatus.accepted => RequestState.accepted,
        InboxStatus.declined => RequestState.declined,
        null => null,
      };

  /// Inbox has no Withdrawn filter, so withdrawn requests are left out here
  /// (they are listed under Manage Request → Withdrawn).
  List<InboxEntry> get _requestEntries => [
        for (final r in _rFeed.items)
          if (r.status != RequestState.withdrawn)
            _rEntries[r] ??= InboxEntry.fromRequest(r, _kind),
      ];

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _loadInterests({bool resetCounts = false}) async {
    if (!_isInterests) return;
    await _feed.load(_home, _iDir, _iStatus,
        onChange: _changed, resetCounts: resetCounts);
  }

  Future<void> _loadRequests({bool resetCounts = false}) async {
    if (!_isRequests) return;
    await _rFeed.load(_home, _rDir, _rStatus, _kind.api,
        onChange: _changed, resetCounts: resetCounts);
  }

  /// Loads the current section from the API (no-op for local sections).
  Future<void> _load({bool resetCounts = false}) async {
    if (_isInterests) return _loadInterests(resetCounts: resetCounts);
    if (_isRequests) return _loadRequests(resetCounts: resetCounts);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Status count for the chips and hero: server counts for interests and
  /// requests.
  int _statusCount(InboxStatus s) {
    if (_isRequests) {
      return _rFeed.count(switch (s) {
        InboxStatus.pending => RequestState.pending,
        InboxStatus.accepted => RequestState.accepted,
        InboxStatus.declined => RequestState.declined,
      });
    }
    if (!_isInterests) return _count(_base, s);
    return _feed.count(switch (s) {
      InboxStatus.pending => InterestState.pending,
      InboxStatus.accepted => InterestState.accepted,
      InboxStatus.declined => InterestState.declined,
    });
  }

  int get _allCount => _isServer
      ? InboxStatus.values.fold(0, (n, s) => n + _statusCount(s))
      : _base.length;

  List<InboxEntry> get _source => switch (_section) {
        InboxSection.interests => _interestEntries,
        InboxSection.requests => _requestEntries,
        InboxSection.shortlisted =>
          _received ? _data.shortlistedMe : _data.shortlistedByMe,
        InboxSection.contacts =>
          _received ? _data.contactsByYou : _data.contactsByOthers,
      };

  /// Entries before the status filter (requests are already narrowed to the
  /// kind by the server).
  List<InboxEntry> get _base {
    var l = _source;
    if (_section == InboxSection.shortlisted && !_received) {
      l = l.where((e) => e.daysAgo <= _history.maxDays).toList();
    }
    return l;
  }

  /// Interests and requests are already filtered by the server.
  List<InboxEntry> get _visible => _status == null || _isServer
      ? _base
      : _base.where((e) => e.status == _status).toList();

  int _count(List<InboxEntry> l, InboxStatus s) =>
      l.where((e) => e.status == s).length;

  void _pickSection(InboxSection s) {
    setState(() {
      _section = s;
      _view = 0;
      _status = null;
    });
    _load(resetCounts: true);
  }

  void _pickView(int v) {
    setState(() {
      _view = v;
      _status = null;
    });
    _load(resetCounts: true);
  }

  void _pickStatus(InboxStatus? s) {
    setState(() => _status = s);
    _load();
  }

  void _pickKind(RequestKind k) {
    if (k == _kind) return;
    setState(() {
      _kind = k;
      _status = null;
    });
    _loadRequests(resetCounts: true);
  }

  /// Shows [error] or [success], and reloads the list after a change.
  Future<void> _afterInterest(String? error, String success) async {
    if (mounted) _toast(error ?? success);
    if (error == null) await _loadInterests();
  }

  Future<void> _acceptInterest(Interest i) async => _afterInterest(
      await _feed.accept(i, _changed), 'Interest accepted. You can now chat.');

  Future<void> _declineInterest(Interest i) async =>
      _afterInterest(await _feed.decline(i, _changed), 'Interest declined');

  /// Shows [error] or [success], and reloads the requests after a change.
  Future<void> _afterRequest(String? error, String success) async {
    if (mounted) _toast(error ?? success);
    if (error == null) await _loadRequests();
  }

  Future<void> _approveRequest(InboxRequest r, RequestKind k) async =>
      _afterRequest(await _rFeed.accept(r, _changed), '${k.label} shared');

  Future<void> _declineRequest(InboxRequest r) async =>
      _afterRequest(await _rFeed.decline(r, _changed), 'Request declined');

  Future<void> _revokeRequest(InboxRequest r, RequestKind k) async {
    final ok = await confirmAction(
      context,
      title: 'Revoke access?',
      message: 'This member will no longer be able to see your ${k.noun}.',
      confirm: 'Revoke',
    );
    if (!ok || !mounted) return;
    await _afterRequest(await _rFeed.decline(r, _changed), 'Access revoked');
  }

  Future<void> _deleteDeclinedRequest(InboxRequest r) async {
    final ok = await confirmAction(
      context,
      title: 'Delete this declined request?',
      message: 'It will be removed from your list only.',
      confirm: 'Delete',
    );
    if (!ok || !mounted) return;
    await _afterRequest(
        await _rFeed.deleteDeclined(r, _changed), 'Request deleted');
  }

  Future<void> _withdrawRequest(InboxRequest r, RequestKind k) async {
    final ok = await confirmAction(
      context,
      title: 'Withdraw your request?',
      message:
          'Your ${k.label.toLowerCase()} request will be removed for both of you. You can send it again later from their profile.',
      confirm: 'Withdraw',
    );
    if (!ok || !mounted) return;
    await _afterRequest(
        await _rFeed.withdraw(r, _changed), 'Request withdrawn');
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  void _toast(String msg, {VoidCallback? onUndo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        duration: const Duration(milliseconds: 3500),
        content: Text(msg, style: const TextStyle(fontSize: 13)),
        action: onUndo == null
            ? null
            : SnackBarAction(
                label: 'Undo',
                textColor: AppColors.goldBorder,
                onPressed: onUndo,
              ),
      ));
  }

  void _removeFrom(List<InboxEntry> list, InboxEntry e, String msg) {
    final i = list.indexOf(e);
    setState(() {
      list.removeAt(i);
      e.person.shortlisted = false;
    });
    _toast(msg, onUndo: () => setState(() {
          list.insert(i, e);
          e.person.shortlisted = true;
        }));
  }

  void _sendInterest(InboxPerson p) {
    setState(() => _interestSentTo.add(p));
    _toast('Interest sent');
  }

  void _toggleShortlist(InboxPerson p) {
    setState(() => p.shortlisted = !p.shortlisted);
    _toast(p.shortlisted
        ? 'Added to your shortlist'
        : 'Removed from your shortlist');
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final rows = _visible;
    // Load state of the API-backed sections (null for local sections).
    final ({bool loading, bool loaded, String? error})? page = _isInterests
        ? (loading: _feed.loading, loaded: _feed.loaded, error: _feed.error)
        : _isRequests
            ? (
                loading: _rFeed.loading,
                loaded: _rFeed.loaded,
                error: _rFeed.error,
              )
            : null;

    return Scaffold(
      backgroundColor: AppColors.bgBottom,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgTop, AppColors.bgBottom],
            stops: [0, 0.4],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SearchTopBar(title: 'Inbox'),
              // Section tabs (web: Filter Interest / Filter Request / Shortlisted / Contact Numbers View)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: InboxSection.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final s = InboxSection.values[i];
                    return FilterPill(
                      label: s.label,
                      selected: s == _section,
                      onTap: () => _pickSection(s),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _Segmented(
                  labels: _section.views,
                  index: _view,
                  onPick: _pickView,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    _hero(),
                    const SizedBox(height: 14),
                    if (_section == InboxSection.requests) ...[
                      _KindGrid(
                        current: _kind,
                        // The server only counts the selected type.
                        counts: {_kind: _allCount},
                        onPick: _pickKind,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_section == InboxSection.shortlisted && !_received) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${rows.length} ${rows.length == 1 ? 'profile' : 'profiles'}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          _HistoryDropdown(
                            value: _history,
                            onPick: (h) => setState(() => _history = h),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (rows.isEmpty &&
                        page != null &&
                        page.error == null &&
                        (page.loading || !page.loaded))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (rows.isEmpty && page?.error != null) ...[
                      _EmptyBox(page!.error!),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Try again'),
                      ),
                    ] else if (rows.isEmpty)
                      _EmptyBox(_emptyText()),
                    for (final e in rows) ...[
                      _InboxCard(
                        entry: e,
                        activity: _activity(e),
                        onShortlist: () => _toggleShortlist(e.person),
                        middle: _section == InboxSection.contacts && _received
                            ? _PhoneBox(
                                phone: e.phone ?? '',
                                onCall: () {/* TODO: call */},
                                onChat: () {/* TODO: chat */},
                              )
                            : null,
                        actions: _actions(e),
                      ),
                      const SizedBox(height: 14),
                    ],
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

  // ── Hero summary per view ────────────────────────────────────────────────
  Widget _hero() {
    const statuses = [
      InboxStatus.pending,
      InboxStatus.accepted,
      InboxStatus.declined,
    ];
    final counts = [
      ('Pending', _statusCount(InboxStatus.pending)),
      ('Accepted', _statusCount(InboxStatus.accepted)),
      ('Declined', _statusCount(InboxStatus.declined)),
    ];
    final n = _isServer ? _allCount : _source.length;

    switch (_section) {
      case InboxSection.interests:
        return _Hero(
          icon: Icons.favorite_rounded,
          iconName: 'heart',
          title: _received
              ? '$n ${n == 1 ? 'person is' : 'people are'} interested'
              : "You've sent $n ${n == 1 ? 'interest' : 'interests'}",
          subtitle: _received
              ? 'Respond to keep the conversation going'
              : "We'll let you know as soon as they reply",
          counts: counts,
          // Tap a tile to filter by that status; tap it again to show all.
          selected: _status == null ? null : statuses.indexOf(_status!),
          onPick: (i) => _pickStatus(i == null ? null : statuses[i]),
        );
      case InboxSection.requests:
        return _Hero(
          icon: Icons.lock_outline_rounded,
          iconName: 'lock',
          title: _received ? 'Requests for your details' : 'Your requests',
          subtitle: _received
              ? 'You decide who can see your private details'
              : "Ask to see a member's name, photo, number or horoscope",
          counts: counts,
          // Tap a tile to filter by that status; tap it again to show all.
          selected: _status == null ? null : statuses.indexOf(_status!),
          onPick: (i) => _pickStatus(i == null ? null : statuses[i]),
        );
      case InboxSection.shortlisted:
        return _Hero(
          icon: Icons.star_rounded,
          iconName: 'star',
          title: _received
              ? '$n ${n == 1 ? 'person' : 'people'} shortlisted you'
              : "You've shortlisted $n ${n == 1 ? 'profile' : 'profiles'}",
          subtitle: _received
              ? "You're on their favourite list!"
              : 'Your saved favourites, in one place',
        );
      case InboxSection.contacts:
        final used = _data.contactViewsUsed, total = _data.contactViewsTotal;
        return _Hero(
          icon: Icons.call_rounded,
          iconName: 'call',
          title: _received
              ? "Numbers you've viewed"
              : '$n ${n == 1 ? 'member' : 'members'} viewed your number',
          subtitle: _received
              ? "Call or message the families you've connected with"
              : 'They may call you soon. Keep your phone handy!',
          footer: _received && total > 0
              ? _ContactViewsMeter(
                  used: used,
                  total: total,
                  packageName: _data.packageName,
                  onGetMore: () {/* TODO: open subscription */},
                )
              : null,
        );
    }
  }


  String _emptyText() {
    final dir = _received ? 'received' : 'sent';
    switch (_section) {
      case InboxSection.interests:
        return 'No $dir interests here yet.';
      case InboxSection.requests:
        return 'No $dir ${_kind.label} requests.';
      case InboxSection.shortlisted:
        return _received
            ? 'No one has shortlisted you yet.'
            : 'No shortlisted profiles in this period.';
      case InboxSection.contacts:
        return _received
            ? 'You have not viewed any contact numbers yet.'
            : 'No one has viewed your number yet.';
    }
  }

  /// The small coloured line under the profile details.
  (IconData, String, String)? _activity(InboxEntry e) {
    switch (_section) {
      case InboxSection.interests:
        return (
          Icons.favorite_border_rounded,
          'heart',
          _received
              ? 'Sent you interest · ${e.when}'
              : 'You sent interest · ${e.when}'
        );
      case InboxSection.requests:
        final k = e.kind!;
        return (
          k.icon,
          k.label.toLowerCase(),
          _received
              ? 'Asked to see your ${k.noun} · ${e.when}'
              : 'You asked to see their ${k.noun} · ${e.when}'
        );
      case InboxSection.shortlisted:
        return (
          Icons.star_border_rounded,
          'star',
          _received
              ? 'Shortlisted you · ${e.when}'
              : 'You shortlisted · ${e.when}'
        );
      case InboxSection.contacts:
        return (
          Icons.visibility_outlined,
          'eye',
          _received
              ? 'You viewed this number · ${e.when}'
              : 'Viewed your number · ${e.when}'
        );
    }
  }

  // ── Card actions per view ────────────────────────────────────────────────
  Widget? _actions(InboxEntry e) {
    final p = e.person;
    final sentInterest = _interestSentTo.contains(p);
    Widget sendInterestBtn() => sentInterest
        ? _statusPill(
            'Awaiting Response', Icons.schedule_rounded, _Tone.waiting)
        : _primary('Send Interest', Icons.send_rounded,
            () => _sendInterest(p));

    switch (_section) {
      // Interests
      case InboxSection.interests:
        final i = e.api;
        if (i == null) return null;
        if (_feed.isBusy(i)) {
          return _statusPill(
              'Updating…', Icons.hourglass_top_rounded, _Tone.waiting);
        }
        switch (e.status) {
          case InboxStatus.pending:
            if (_received) {
              return i.canRespond
                  ? _pair(
                      _outline('Decline', Icons.close_rounded,
                          () => _declineInterest(i)),
                      _primary('Accept', Icons.check_rounded,
                          () => _acceptInterest(i)),
                    )
                  : _statusPill('Pending', Icons.schedule_rounded, _Tone.waiting);
            }
            // Withdraw lives in Manage Interest only.
            return _statusPill(
                'Awaiting response', Icons.schedule_rounded, _Tone.waiting);
          case InboxStatus.accepted:
            return _pair(
              _statusPill('Accepted', Icons.check_rounded, _Tone.ok),
              _cream('Chat now', Icons.chat_bubble_outline_rounded,
                  () => openChatWith(context, activityPersonOf(i))),
            );
          case InboxStatus.declined:
            return _received && i.canRespond
                ? _statusWithLink(
                    'Declined', 'Accept', () => _acceptInterest(i))
                : _statusPill('Declined', Icons.close_rounded, _Tone.bad);
        }

      // Requests
      case InboxSection.requests:
        final k = e.kind!;
        final r = e.request;
        if (r == null) return null;
        if (_rFeed.isBusy(r)) {
          return _statusPill(
              'Updating…', Icons.hourglass_top_rounded, _Tone.waiting);
        }
        switch (e.status) {
          case InboxStatus.pending:
            if (_received) {
              return r.canRespond
                  ? _pair(
                      _outline('Decline', Icons.close_rounded,
                          () => _declineRequest(r)),
                      _primary('Approve', Icons.check_rounded,
                          () => _approveRequest(r, k)),
                    )
                  : _statusPill(
                      'Pending', Icons.schedule_rounded, _Tone.waiting);
            }
            final waiting = _statusPill(
                'Awaiting response', Icons.schedule_rounded, _Tone.waiting);
            return r.canWithdraw
                ? _pair(
                    waiting,
                    _outline('Withdraw', Icons.undo_rounded,
                        () => _withdrawRequest(r, k)),
                  )
                : waiting;
          case InboxStatus.accepted:
            if (_received) {
              return r.canRespond
                  ? _statusWithLink('${k.label} shared', 'Revoke access',
                      () => _revokeRequest(r, k),
                      tone: _Tone.ok)
                  : _statusPill(
                      '${k.label} shared', Icons.check_rounded, _Tone.ok);
            }
            return _pair(
              _statusPill('Approved', Icons.check_rounded, _Tone.ok),
              _primary('View ${k.noun}', Icons.visibility_outlined,
                  () {/* TODO: open */}),
            );
          case InboxStatus.declined:
            final declined = _received && r.canRespond
                ? _statusWithLink(
                    'Declined', 'Approve', () => _approveRequest(r, k))
                : _statusPill('Declined', Icons.close_rounded, _Tone.bad);
            if (!canDeleteDeclinedRequest(r)) return declined;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                declined,
                const SizedBox(height: 8),
                _outline('Delete', Icons.delete_outline_rounded,
                    () => _deleteDeclinedRequest(r)),
              ],
            );
        }

      // Shortlisted
      case InboxSection.shortlisted:
        return _received
            ? _pair(
                p.shortlisted
                    ? _statusPill('Shortlisted', Icons.favorite_rounded, _Tone.ok)
                    : _outline('Shortlist back', Icons.favorite_border_rounded,
                        () => _toggleShortlist(p)),
                sendInterestBtn(),
              )
            : _pair(
                _outline('Remove', Icons.close_rounded,
                    () => _removeFrom(_data.shortlistedByMe, e,
                        'Removed from your shortlist')),
                sendInterestBtn(),
              );

      // Contacts
      case InboxSection.contacts:
        return _received ? null : sendInterestBtn();
    }
  }

  Widget _pair(Widget a, Widget b) => Row(
        children: [
          Expanded(child: a),
          const SizedBox(width: 8),
          Expanded(child: b),
        ],
      );

  Widget _primary(String label, IconData icon, VoidCallback onTap) =>
      PillButton(
        label: label,
        icon: matchIcon(icon, label.toLowerCase(), size: 17, color: Colors.white),
        foreground: Colors.white,
        gradient: kTealGradient,
        onTap: onTap,
      );

  Widget _outline(String label, IconData icon, VoidCallback onTap) =>
      PillButton(
        label: label,
        icon: matchIcon(icon, label.toLowerCase(),
            size: 17, color: AppColors.navy),
        foreground: AppColors.navy,
        background: Colors.white,
        borderColor: AppColors.fieldBorder,
        onTap: onTap,
      );

  Widget _cream(String label, IconData icon, VoidCallback onTap) => PillButton(
        label: label,
        icon: matchIcon(icon, 'chat', size: 17, color: AppColors.goldDark),
        foreground: AppColors.goldDark,
        gradient:
            const LinearGradient(colors: [AppColors.loginA, AppColors.loginB]),
        borderColor: AppColors.goldBorder,
        onTap: onTap,
      );

  Widget _statusPill(String label, IconData icon, _Tone tone) {
    final (bg, fg) = tone.colors;
    return PillButton(
      label: label,
      icon: matchIcon(icon, 'status', size: 16, color: fg),
      foreground: fg,
      background: bg,
      onTap: null,
    );
  }

  Widget _statusWithLink(String label, String link, VoidCallback onTap,
      {_Tone tone = _Tone.bad}) {
    final (bg, fg) = tone.colors;
    return Row(
      children: [
        Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              matchIcon(
                  tone == _Tone.ok ? Icons.check_rounded : Icons.close_rounded,
                  'status',
                  size: 15,
                  color: fg),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
            ],
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(foregroundColor: AppColors.link),
          child: Text(link,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

enum _Tone {
  ok,
  bad,
  waiting;

  (Color, Color) get colors => switch (this) {
        _Tone.ok => (
            AppColors.verified.withValues(alpha: 0.12),
            AppColors.verified
          ),
        _Tone.bad => (AppColors.coral.withValues(alpha: 0.1), AppColors.coral),
        _Tone.waiting => (AppColors.toggleBg, AppColors.goldDark),
      };
}

// ─────────────────────────────────────────────────────────────────────────────
//  Pieces
// ─────────────────────────────────────────────────────────────────────────────
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.labels,
    required this.index,
    required this.onPick,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.blueTint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: Material(
                  color: i == index ? Colors.white : Colors.transparent,
                  elevation: i == index ? 1 : 0,
                  shadowColor: AppColors.tealDark.withValues(alpha: 0.2),
                  shape: const StadiumBorder(),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onPick(i),
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: Text(
                          labels[i],
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight:
                                i == index ? FontWeight.w700 : FontWeight.w600,
                            color: i == index
                                ? AppColors.navy
                                : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.icon,
    required this.iconName,
    required this.title,
    required this.subtitle,
    this.counts,
    this.footer,
    this.selected,
    this.onPick,
  });

  final IconData icon;
  final String iconName;
  final String title;
  final String subtitle;
  final List<(String, int)>? counts;
  final Widget? footer;

  /// Index of the highlighted count tile (null = none / all).
  final int? selected;

  /// Makes the count tiles tappable: called with the tapped index, or null
  /// when the selected tile is tapped again.
  final ValueChanged<int?>? onPick;

  Widget _countTile(int i) {
    final sel = i == selected;
    final (label, value) = counts![i];
    final fg = sel ? AppColors.navy : Colors.white;
    final tile = Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: sel ? Colors.white : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: sel ? Colors.white : Colors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
              color: sel ? AppColors.navy : Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
    if (onPick == null) return tile;
    return Semantics(
      button: true,
      selected: sel,
      label: '$label requests, $value',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPick!(sel ? null : i),
        child: tile,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealB, AppColors.tealC],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.sparkleGold,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: matchIcon(icon, iconName,
                    size: 22, color: AppColors.goldDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (counts != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < counts!.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(child: _countTile(i)),
                ],
              ],
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: 14),
            footer!,
          ],
        ],
      ),
    );
  }
}

class _ContactViewsMeter extends StatelessWidget {
  const _ContactViewsMeter({
    required this.used,
    required this.total,
    required this.packageName,
    required this.onGetMore,
  });

  final int used;
  final int total;
  final String packageName;
  final VoidCallback onGetMore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Contact views used · $packageName',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '$used of $total',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.marigoldY,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : used / total,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor:
                  const AlwaysStoppedAnimation(AppColors.marigoldO),
            ),
          ),
          TextButton(
            onPressed: onGetMore,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              foregroundColor: AppColors.marigoldY,
            ),
            child: const Text(
              'Get more contact views',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.marigoldY,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KindGrid extends StatelessWidget {
  const _KindGrid({
    required this.current,
    required this.counts,
    required this.onPick,
  });

  final RequestKind current;
  final Map<RequestKind, int> counts;
  final ValueChanged<RequestKind> onPick;

  @override
  Widget build(BuildContext context) {
    Widget tile(RequestKind k) {
      final sel = k == current;
      final fg = sel ? Colors.white : AppColors.navy;
      return Expanded(
        child: Material(
          color: sel ? AppColors.tealMid : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
                color: sel ? AppColors.tealMid : AppColors.fieldBorder),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => onPick(k),
            child: SizedBox(
              height: 46,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  matchIcon(k.icon, k.label.toLowerCase(), size: 17, color: fg),
                  const SizedBox(width: 6),
                  Text(
                    '${k.label} (${counts[k] ?? 0})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final k = RequestKind.values;
    return Column(
      children: [
        Row(children: [tile(k[0]), const SizedBox(width: 8), tile(k[1])]),
        const SizedBox(height: 8),
        Row(children: [tile(k[2]), const SizedBox(width: 8), tile(k[3])]),
      ],
    );
  }
}

class _HistoryDropdown extends StatelessWidget {
  const _HistoryDropdown({required this.value, required this.onPick});

  final HistoryRange value;
  final ValueChanged<HistoryRange> onPick;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<HistoryRange>(
      tooltip: 'Shortlisted history',
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.blueTintBorder),
      ),
      onSelected: onPick,
      itemBuilder: (_) => [
        const PopupMenuItem<HistoryRange>(
          enabled: false,
          height: 32,
          child: Text(
            'SHORTLISTED HISTORY',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
        ),
        for (final h in HistoryRange.values)
          PopupMenuItem<HistoryRange>(
            value: h,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    h.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          h == value ? FontWeight.w700 : FontWeight.w500,
                      color: h == value ? AppColors.tealMid : AppColors.navy,
                    ),
                  ),
                ),
                if (h == value)
                  matchIcon(Icons.check_rounded, 'check',
                      size: 18, color: AppColors.tealMid),
              ],
            ),
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.loginA, AppColors.loginB]),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.goldBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            matchIcon(Icons.history_rounded, 'history',
                size: 17, color: AppColors.goldDark),
            const SizedBox(width: 6),
            Text(
              value.label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.goldDark,
              ),
            ),
            const SizedBox(width: 2),
            matchIcon(Icons.keyboard_arrow_down_rounded, 'arrow_down',
                size: 18, color: AppColors.goldDark),
          ],
        ),
      ),
    );
  }
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({
    required this.entry,
    required this.activity,
    required this.onShortlist,
    this.middle,
    this.actions,
  });

  final InboxEntry entry;
  final (IconData, String, String)? activity;
  final VoidCallback onShortlist;
  final Widget? middle;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final p = entry.person;
    final featured = p.featured;

    final card = Container(
      decoration: profileCardDecoration(featured: featured),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {/* TODO: open profile */},
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SmallPhoto(person: p, onShortlist: onShortlist),
                    const SizedBox(width: 12),
                    Expanded(child: _details(p)),
                  ],
                ),
                if (middle != null) ...[
                  const SizedBox(height: 12),
                  middle!,
                ],
                if (actions != null) ...[
                  const SizedBox(height: 12),
                  actions!,
                ] else if (activity != null && middle != null) ...[
                  const SizedBox(height: 8),
                  _activityLine(muted: true),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    return withFeaturedRibbon(card, featured: featured);
  }

  Widget _details(InboxPerson p) {
    const detail =
        TextStyle(fontSize: 13, height: 1.4, color: AppColors.navy);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (p.verified || p.paid) ...[
          ProfileBadges(verified: p.verified, paid: p.paid, compact: true),
          const SizedBox(height: 6),
        ],
        Row(
          children: [
            Flexible(
              child: Text(
                p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ),
            if (p.nameHidden) ...[
              const SizedBox(width: 4),
              Semantics(
                label: 'Name hidden',
                child: matchIcon(Icons.visibility_off_outlined, 'eye_off',
                    size: 15, color: AppColors.coral),
              ),
            ],
            if (p.online) ...[
              const SizedBox(width: 6),
              const OnlineBadge(),
            ],
          ],
        ),
        const SizedBox(height: 2),
        Text(
          '${p.id} · ${p.lastSeen}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 4),
        Text(p.line1, style: detail),
        Text(p.line2, style: detail),
        Text(p.line3, style: detail),
        // In the contact "By You" view the activity sits under the phone box.
        if (activity != null && middle == null) ...[
          const SizedBox(height: 6),
          _activityLine(),
        ],
      ],
    );
  }

  Widget _activityLine({bool muted = false}) {
    final (icon, name, text) = activity!;
    final color = muted ? AppColors.textMuted : AppColors.brown;
    return Row(
      children: [
        matchIcon(icon, name, size: 14, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: muted ? FontWeight.w500 : FontWeight.w600,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _SmallPhoto extends StatelessWidget {
  const _SmallPhoto({required this.person, required this.onShortlist});

  final InboxPerson person;
  final VoidCallback onShortlist;

  @override
  Widget build(BuildContext context) {
    final p = person;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 96,
        height: 124,
        color: AppColors.blueTint,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (p.photoUrl != null)
              Image.network(p.photoUrl!, fit: BoxFit.cover)
            else
              const CustomPaint(painter: AvatarPainter()),
            Positioned(
              top: 6,
              left: 6,
              child: Semantics(
                button: true,
                label: p.shortlisted ? 'Remove from shortlist' : 'Shortlist',
                child: Material(
                  color: Colors.white.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onShortlist,
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Center(
                        child: matchIcon(
                          p.shortlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          p.shortlisted ? 'heart_filled' : 'heart',
                          size: 16,
                          color:
                              p.shortlisted ? AppColors.coral : AppColors.navy,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (p.online)
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.online,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            if (p.photoRequested)
              Positioned(
                left: 5,
                right: 5,
                bottom: 5,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.navy.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      matchIcon(Icons.camera_alt_outlined, 'camera',
                          size: 11, color: Colors.white),
                      const SizedBox(width: 3),
                      const Expanded(
                        child: Text(
                          'Awaiting Response',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhoneBox extends StatelessWidget {
  const _PhoneBox({
    required this.phone,
    required this.onCall,
    required this.onChat,
  });

  final String phone;
  final VoidCallback onCall;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Row(
        children: [
          matchIcon(Icons.call_outlined, 'call',
              size: 18, color: AppColors.verified),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              phone,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
          CircleIconButton(
            tooltip: 'Call',
            size: 40,
            background: AppColors.tealMid,
            icon: matchIcon(Icons.call_rounded, 'call',
                size: 18, color: Colors.white),
            onTap: onCall,
          ),
          const SizedBox(width: 8),
          CircleIconButton(
            tooltip: 'Message',
            size: 40,
            icon: matchIcon(Icons.chat_bubble_outline_rounded, 'chat',
                size: 18, color: AppColors.goldDark),
            onTap: onChat,
          ),
        ],
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.goldBorder.withValues(alpha: 0.6)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
      ),
    );
  }
}