import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/model/add_trust_badge_model.dart'
    show AddTrustBadgeModel, Document;
import 'package:vivahbharath_app/model/view_trust_badge_model.dart' as vtb;
import 'package:vivahbharath_app/provider/drawer_provider.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';
import 'package:vivahbharath_app/view/dashboard/matche_screen.dart';
import 'package:vivahbharath_app/view/dashboard/search_screen.dart';
import 'package:vivahbharath_app/view/drawer/manage_photo_screen.dart';

enum BadgeStatus {
  notVerified('Not verified'),
  pending('Under review'),
  verified('Verified'),
  rejected('Not approved');

  const BadgeStatus(this.label);
  final String label;

  /// Maps the API's `status` string to a [BadgeStatus].
  static BadgeStatus fromApi(
    String? status, {
    BadgeStatus orElse = notVerified,
  }) {
    switch (status?.trim().toLowerCase().replaceAll(' ', '_')) {
      case 'verified':
      case 'approved':
        return verified;
      case 'pending':
      case 'under_review':
      case 'in_review':
      case 'submitted':
        return pending;
      case 'rejected':
      case 'declined':
      case 'not_approved':
        return rejected;
      case 'not_verified':
      case 'not_submitted':
        return notVerified;
      default:
        return orElse;
    }
  }
}

/// A file the user picked.
class PickedDoc {
  const PickedDoc(this.name, this.sizeBytes, {this.path});
  final String name;
  final int sizeBytes;
  final String? path;

  String get sizeLabel => sizeBytes >= 1024 * 1024
      ? '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
      : '${(sizeBytes / 1024).ceil()} KB';
}

/// Returns the picked file, or null if cancelled. The screen uses
/// file_picker by default; pass one to override it (e.g. in tests).
typedef DocPicker = Future<PickedDoc?> Function();

class TrustBadgeDef {
  const TrustBadgeDef({
    required this.apiType,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconName,
    required this.accent,
    required this.tint,
    required this.docs,
  });

  /// `badge_type` sent to `POST trust-badges`.
  final String apiType;
  final String title;
  final String subtitle;
  final IconData icon;
  final String iconName;
  final Color accent;
  final Color tint;
  final List<String> docs;
}

const kTrustBadges = [
  TrustBadgeDef(
    apiType: 'identity',
    title: 'Identity Badge',
    subtitle: 'Lets members trust your age, name and date of birth.',
    icon: Icons.badge_outlined,
    iconName: 'id',
    accent: AppColors.link,
    tint: AppColors.blueTint,
    docs: [
      'Driving License',
      'PAN Card',
      'Passport',
      'Voter ID',
      'Aadhaar Card',
    ],
  ),
  TrustBadgeDef(
    apiType: 'qualification',
    title: 'Qualification Badge',
    subtitle: 'Lets members trust your education details.',
    icon: Icons.school_outlined,
    iconName: 'education',
    accent: AppColors.brown,
    tint: AppColors.cream,
    docs: ['Education Certificate'],
  ),
  TrustBadgeDef(
    apiType: 'professional',
    title: 'Professional Badge',
    subtitle: 'Lets members trust your profession.',
    icon: Icons.work_outline_rounded,
    iconName: 'work',
    accent: AppColors.purple,
    tint: Color(0xFFF1EEF9),
    docs: ['Salary Slip'],
  ),
];

const _maxBytes = 2 * 1024 * 1024;
const _allowedExt = ['jpg', 'jpeg', 'png', 'pdf'];

class TrustBadgeScreen extends StatefulWidget {
  const TrustBadgeScreen({
    super.key,
    this.statuses = const [
      BadgeStatus.notVerified,
      BadgeStatus.notVerified,
      BadgeStatus.notVerified,
    ],
    this.onPickFile,
    this.onSubmit,
    this.onDeleteDocument,
    this.showBottomNav = true,
  });

  /// One status per badge in [kTrustBadges].
  final List<BadgeStatus> statuses;

  /// Overrides the default file_picker dialog (e.g. for tests).
  final DocPicker? onPickFile;

  /// Overrides the default upload (`POST trust-badges` via [DrawerProvider]).
  /// Throw to signal failure.
  final Future<void> Function(int badge, PickedDoc file)?
  onSubmit;

  /// Overrides the default delete (`DELETE trust-badges/{badge_type}` via
  /// [DrawerProvider]). Throw to signal failure.
  final DocDeleter? onDeleteDocument;
  final bool showBottomNav;

  @override
  State<TrustBadgeScreen> createState() => _TrustBadgeScreenState();
}

/// A document already sent for a badge.
class UploadedDoc {
  UploadedDoc({
    this.id,
    required this.name,
    required this.docType,
    this.url,
    this.localPath,
    this.sizeBytes,
    this.status = BadgeStatus.pending,
    this.submittedAt,
  });

  /// From an item of the upload response's `documents` list.
  factory UploadedDoc.fromApi(
    Document d, {
    String? localPath,
    int? sizeBytes,
  }) => UploadedDoc(
    id: d.id == 0 ? null : d.id,
    name: d.fileName.isNotEmpty ? d.fileName : d.documentType,
    docType: d.documentType,
    url: d.documentUrl.isNotEmpty ? d.documentUrl : null,
    localPath: localPath,
    sizeBytes: sizeBytes,
    status: BadgeStatus.fromApi(d.status, orElse: BadgeStatus.pending),
    submittedAt: d.submittedAt,
  );

  /// From an item of `GET trust-badges` → `data[].documents`.
  factory UploadedDoc.fromView(vtb.Document d) {
    final type = d.documentType ?? '';
    final file = d.fileName ?? '';
    final url = d.documentUrl ?? '';
    return UploadedDoc(
      id: d.id,
      name: file.isNotEmpty ? file : (type.isNotEmpty ? type : 'Document'),
      docType: type,
      url: url.isNotEmpty ? url : null,
      status: BadgeStatus.fromApi(d.status, orElse: BadgeStatus.pending),
      submittedAt: d.submittedAt,
    );
  }

  /// The badge's documents from `GET trust-badges`. Falls back to the
  /// badge-level `document_url` when the `documents` list is empty.
  static List<UploadedDoc> listFromView(vtb.TrustBadge b) {
    final docs =
        [
          for (final d in b.documents ?? const <vtb.Document>[])
            UploadedDoc.fromView(d),
        ]..sort(
          (a, c) => (c.submittedAt ?? DateTime(0)).compareTo(
            a.submittedAt ?? DateTime(0),
          ),
        );
    if (docs.isNotEmpty) return docs;
    final url = b.documentUrl ?? '';
    if (b.hasDocument != true && url.isEmpty) return [];
    final type = b.documentType ?? '';
    return [
      UploadedDoc(
        name: url.isNotEmpty
            ? Uri.tryParse(url)?.pathSegments.lastOrNull ??
                  (type.isNotEmpty ? type : 'Document')
            : (type.isNotEmpty ? type : 'Document'),
        docType: type,
        url: url.isNotEmpty ? url : null,
        status: BadgeStatus.fromApi(b.status, orElse: BadgeStatus.pending),
        submittedAt: b.submittedAt,
      ),
    ];
  }

  /// Copy with a local file path, so a just-uploaded file previews offline.
  UploadedDoc withLocal(String? path, int? size) => UploadedDoc(
    id: id,
    name: name,
    docType: docType,
    url: url,
    localPath: path ?? localPath,
    sizeBytes: size ?? sizeBytes,
    status: status,
    submittedAt: submittedAt,
  );

  /// Server id of this document.
  final int? id;
  final String name;
  final String docType;
  final String? url;

  /// Set when the file was picked on this device in this visit.
  final String? localPath;
  final int? sizeBytes;
  final BadgeStatus status;
  final DateTime? submittedAt;

  bool get isPdf {
    final src = (localPath ?? url ?? name).toLowerCase().split('?').first;
    return src.endsWith('.pdf') || name.toLowerCase().endsWith('.pdf');
  }
}

/// Deletes an uploaded document. Throw to signal failure.
typedef DocDeleter = Future<void> Function(int badge, UploadedDoc doc);

class _BadgeState {
  _BadgeState(this.status);
  BadgeStatus status;
  PickedDoc? file;
  bool busy = false;
  final List<UploadedDoc> uploaded = [];

  /// Docs being deleted right now (by identity).
  final Set<UploadedDoc> deleting = {};

  /// The badge's `data.message` from the API, e.g. "Upload a document to get
  /// this badge" or "Congrats. You have acquired this badge".
  String? message;

  /// The badge's `accepted_documents` from the API (example chips).
  List<String> accepted = const [];

  /// Stores the API's per-badge message and accepted documents.
  void setServerInfo(String? msg, List<String>? docs) {
    final m = msg?.trim() ?? '';
    message = m.isEmpty ? null : m;
    final d = [
      for (final x in docs ?? const <String>[])
        if (x.trim().isNotEmpty) x.trim(),
    ];
    if (d.isNotEmpty) accepted = d;
  }
}

class _TrustBadgeScreenState extends State<TrustBadgeScreen> {
  late final List<_BadgeState> _s = [
    for (var i = 0; i < kTrustBadges.length; i++)
      _BadgeState(
        i < widget.statuses.length
            ? widget.statuses[i]
            : BadgeStatus.notVerified,
      ),
  ];

  /// True while the badges are first loaded from `GET trust-badges`.
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  /// Loads each badge's status and documents from the API.
  Future<void> _load() async {
    final provider = context.read<DrawerProvider>();
    setState(() {
      _loadError = null;
      if (provider.viewTrustBadgeModel == null) _loading = true;
    });
    final ok = await provider.viewTrustBadge();
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (!ok) {
        _loadError =
            provider.viewTrustBadgeError ??
            'Could not load your trust badges. Please try again';
        return;
      }
      for (final b
          in provider.viewTrustBadgeModel?.data ?? const <vtb.TrustBadge>[]) {
        final i = kTrustBadges.indexWhere(
          (d) => d.apiType == b.badgeType?.trim().toLowerCase(),
        );
        if (i < 0) continue;
        _applyBadge(i, b);
      }
    });
  }

  /// The upload form shows only for [BadgeStatus.notVerified] and
  /// [BadgeStatus.rejected]. When the API says the form should show, or the
  /// badge has no document left, make sure the status is one of those.
  BadgeStatus _uploadable(
    BadgeStatus status, {
    bool? showUploadForm,
    required bool hasDocument,
  }) {
    final hidesForm =
        status == BadgeStatus.pending || status == BadgeStatus.verified;
    if (hidesForm && (showUploadForm == true || !hasDocument)) {
      return BadgeStatus.notVerified;
    }
    return status;
  }

  void _applyBadge(int i, vtb.TrustBadge b) {
    final s = _s[i];
    s.setServerInfo(b.message, b.acceptedDocuments);
    final docs = UploadedDoc.listFromView(b);
    // Keep the local copy of a file uploaded in this visit for previewing.
    final local = {
      for (final d in s.uploaded)
        if (d.id != null && d.localPath != null) d.id: d,
    };
    s.uploaded
      ..clear()
      ..addAll([
        for (final d in docs)
          local[d.id] == null
              ? d
              : d.withLocal(local[d.id]!.localPath, local[d.id]!.sizeBytes),
      ]);
    s.status = _uploadable(
      BadgeStatus.fromApi(
        b.status,
        orElse: docs.isEmpty ? BadgeStatus.notVerified : BadgeStatus.pending,
      ),
      showUploadForm: b.showUploadForm,
      hasDocument: docs.isNotEmpty,
    );
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.navy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(msg, style: const TextStyle(fontSize: 13)),
        ),
      );
  }

  Future<PickedDoc?> _pickWithFilePicker() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: _allowedExt,
    );
    if (files.isEmpty) return null; // cancelled
    final f = files.first;
    final size = f.lengthSync() ?? await f.length() ?? 0;
    return PickedDoc(f.name, size, path: f.path);
  }

  Future<void> _pick(int i) async {
    PickedDoc? f;
    try {
      f = await (widget.onPickFile ?? _pickWithFilePicker)();
    } catch (e) {
      debugPrint('trust badge file pick failed: $e');
      if (mounted) _snack("Couldn't open the file picker");
      return;
    }
    if (f == null || !mounted) return;
    final ext = f.name.contains('.')
        ? f.name.split('.').last.toLowerCase()
        : '';
    if (!_allowedExt.contains(ext)) {
      _snack('Use a JPG, JPEG, PNG or PDF file');
      return;
    }
    if (f.sizeBytes > _maxBytes) {
      _snack('File is larger than 2 MB');
      return;
    }
    setState(() => _s[i].file = f);
  }

  Future<void> _send(int i) async {
    final s = _s[i];
    final file = s.file;
    if (file == null || s.busy) return;
    setState(() => s.busy = true);
    try {
      if (widget.onSubmit != null) {
        try {
          await widget.onSubmit!(i, file);
        } catch (e) {
          debugPrint('trust badge submit failed: $e');
          if (mounted) {
            _snack('Could not upload the document. Please try again');
          }
          return;
        }
        if (!mounted) return;
        setState(() {
          s.status = BadgeStatus.pending;
          s.uploaded.insert(
            0,
            UploadedDoc(
              name: file.name,
              docType: '',
              localPath: file.path,
              sizeBytes: file.sizeBytes,
              submittedAt: DateTime.now(),
            ),
          );
          s.file = null;
        });
        _snack('Sent for verification');
        return;
      }

      if (file.path == null) {
        _snack("Couldn't read this file. Please choose it again");
        return;
      }
      final provider = context.read<DrawerProvider>();
      final ok = await provider.addTrustBadge(
        badgetype: kTrustBadges[i].apiType,
        document: File(file.path!),
      );
      if (!mounted) return;
      if (!ok) {
        _snack(
          provider.addTrustBadgeError ??
              'Could not upload the document. Please try again',
        );
        return;
      }
      final model = provider.addTrustBadgeModel;
      setState(() {
        s.status = BadgeStatus.fromApi(
          model?.data.status,
          orElse: BadgeStatus.pending,
        );
        s.uploaded
          ..clear()
          ..addAll(_docsFromResponse(model, file));
        s.file = null;
        s.setServerInfo(model?.data.message, model?.data.acceptedDocuments);
      });
      final msg = model?.message ?? '';
      _snack(msg.isNotEmpty ? msg : 'Sent for verification');
    } finally {
      if (mounted) setState(() => s.busy = false);
    }
  }

  /// The badge's documents from the upload response. The newest one is the
  /// file just sent, so it keeps the local path for an offline preview.
  List<UploadedDoc> _docsFromResponse(
    AddTrustBadgeModel? model,
    PickedDoc file,
  ) {
    final data = model?.data;
    final apiDocs = [...?data?.documents]
      ..sort(
        (a, b) => (b.submittedAt ?? DateTime(0)).compareTo(
          a.submittedAt ?? DateTime(0),
        ),
      );
    if (apiDocs.isEmpty) {
      return [
        UploadedDoc(
          name: file.name,
          docType: data?.documentType ?? '',
          url: data?.documentUrl.isNotEmpty == true ? data!.documentUrl : null,
          localPath: file.path,
          sizeBytes: file.sizeBytes,
          status: BadgeStatus.fromApi(
            data?.status,
            orElse: BadgeStatus.pending,
          ),
          submittedAt: data?.submittedAt ?? DateTime.now(),
        ),
      ];
    }
    return [
      for (var k = 0; k < apiDocs.length; k++)
        UploadedDoc.fromApi(
          apiDocs[k],
          localPath: k == 0 ? file.path : null,
          sizeBytes: k == 0 ? file.sizeBytes : null,
        ),
    ];
  }

  void _view(UploadedDoc doc) {
    if (doc.localPath == null && doc.url == null) {
      _snack("This document can't be opened");
      return;
    }
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => DocumentViewerScreen(doc: doc)));
  }

  Future<void> _delete(int i, UploadedDoc doc) async {
    final s = _s[i];
    if (s.deleting.contains(doc)) return;
    final verified = s.status == BadgeStatus.verified;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete document?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        // The API deletes per badge, so every document of the badge goes.
        content: Text(
          [
            s.uploaded.length > 1
                ? 'All ${s.uploaded.length} documents sent for your ${kTrustBadges[i].title} will be deleted.'
                : '"${doc.name}" will be deleted.',
            verified
                ? 'The badge will be removed from your profile.'
                : 'You can upload a new one any time.',
          ].join(' '),
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppColors.coral,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final all = [...s.uploaded];
    setState(() => s.deleting.addAll(all));

    if (widget.onDeleteDocument != null) {
      try {
        await widget.onDeleteDocument!(i, doc);
      } catch (e) {
        debugPrint('trust badge delete failed: $e');
        if (mounted) {
          setState(() => s.deleting.removeAll(all));
          _snack('Could not delete the document. Please try again');
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        s.deleting.removeAll(all);
        s.uploaded.clear();
        s.status = BadgeStatus.notVerified;
        s.message = null;
      });
      _snack('Document deleted');
      return;
    }

    final provider = context.read<DrawerProvider>();
    final ok = await provider.deleteTrustBadge(kTrustBadges[i].apiType);
    if (!mounted) return;
    if (!ok) {
      setState(() => s.deleting.removeAll(all));
      _snack(
        provider.deleteTrustBadgeError ??
            'Could not delete the document. Please try again',
      );
      return;
    }
    final res = provider.deleteTrustBadgeModel;
    final data = res?.data;
    setState(() {
      s.deleting.removeAll(all);
      s.uploaded.clear();
      s.file = null;
      s.setServerInfo(data?.message, data?.acceptedDocuments);
      // After a delete the upload form must show again, so a deleted badge
      // can't stay "verified" or "under review".
      s.status = _uploadable(
        BadgeStatus.fromApi(data?.status, orElse: BadgeStatus.notVerified),
        showUploadForm: data?.showUploadForm,
        hasDocument: data?.hasDocument == true,
      );
    });
    final msg = res?.message ?? '';
    _snack(msg.isNotEmpty ? msg : 'Document deleted');
    // The server still reports documents: reload to show what's left.
    if (data?.hasDocument == true || (data?.documents?.isNotEmpty ?? false)) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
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
              const SearchTopBar(title: 'Trust Badge'),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.tealMid,
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      const InfoHero(
                        title: 'Trust Badge',
                        body:
                            'Your safety is our priority. To ensure a secure and positive experience, please follow these guidelines.',
                        icon: Icons.verified_user_rounded,
                        iconName: 'shield',
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.blueTintBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            matchIcon(
                              Icons.lock_outline_rounded,
                              'lock',
                              size: 18,
                              color: AppColors.tealMid,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text:
                                      'Documents are highly secure and stored for a maximum of six months. Supported formats: ',
                                  children: [
                                    TextSpan(
                                      text: 'JPG, JPEG, PNG, PDF',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: ' · Max '),
                                    TextSpan(
                                      text: '2 MB',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.4,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (_loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.tealMid,
                            ),
                          ),
                        )
                      else ...[
                        if (_loadError != null) ...[
                          _LoadError(message: _loadError!, onRetry: _load),
                          const SizedBox(height: 14),
                        ],
                        for (var i = 0; i < kTrustBadges.length; i++) ...[
                          _BadgeCard(
                            def: kTrustBadges[i],
                            state: _s[i],
                            onChooseFile: () => _pick(i),
                            onClearFile: () =>
                                setState(() => _s[i].file = null),
                            onSend: () => _send(i),
                            onViewDoc: _view,
                            onDeleteDoc: (d) => _delete(i, d),
                            onResubmit: () => setState(
                              () => _s[i].status = BadgeStatus.notVerified,
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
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
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({
    required this.def,
    required this.state,
    required this.onChooseFile,
    required this.onClearFile,
    required this.onSend,
    required this.onResubmit,
    required this.onViewDoc,
    required this.onDeleteDoc,
  });

  final TrustBadgeDef def;
  final _BadgeState state;
  final VoidCallback onChooseFile;
  final VoidCallback onClearFile;
  final VoidCallback onSend;
  final VoidCallback onResubmit;
  final ValueChanged<UploadedDoc> onViewDoc;
  final ValueChanged<UploadedDoc> onDeleteDoc;

  @override
  Widget build(BuildContext context) {
    final canUpload =
        state.status == BadgeStatus.notVerified ||
        state.status == BadgeStatus.rejected;
    final ready = state.file != null && !state.busy;
    // Example documents: the API's list when it sends one.
    final docs = state.accepted.isNotEmpty ? state.accepted : def.docs;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, def.tint],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.blueTintBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: def.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: matchIcon(
                  def.icon,
                  def.iconName,
                  size: 21,
                  color: def.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      def.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      def.subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(state.status),
            ],
          ),
          const SizedBox(height: 14),

          if (state.uploaded.isNotEmpty) ...[
            Text(
              state.uploaded.length > 1
                  ? 'Uploaded documents'
                  : 'Uploaded document',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            for (final d in state.uploaded) ...[
              _UploadedDocTile(
                doc: d,
                deleting: state.deleting.contains(d),
                onView: () => onViewDoc(d),
                onDelete: () => onDeleteDoc(d),
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
          ],

          // Each note shows the API's message for the badge, falling back to
          // a default when the API sends none.
          if (state.status == BadgeStatus.verified)
            _Note(
              icon: Icons.check_circle_rounded,
              color: AppColors.verified,
              text: state.message ??
                  'Verified. Members now see this badge on your profile.',
            )
          else if (state.status == BadgeStatus.pending)
            _Note(
              icon: Icons.schedule_rounded,
              color: AppColors.goldDark,
              text: state.message ??
                  "We're checking your document. We'll let you know once it's reviewed.",
            )
          else ...[
            if (state.status == BadgeStatus.rejected) ...[
              _Note(
                icon: Icons.error_outline_rounded,
                color: AppColors.coral,
                text: state.message ??
                    "We couldn't verify the last document. Please send a clear copy.",
              ),
              const SizedBox(height: 12),
            ] else if (state.message != null) ...[
              _Note(
                icon: Icons.info_outline_rounded,
                color: AppColors.tealMid,
                text: state.message!,
              ),
              const SizedBox(height: 12),
            ],
            Text(
              docs.length > 1
                  ? 'Send any one of these documents'
                  : 'Send your',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in docs) _DocChip(label: d),
              ],
            ),
            const SizedBox(height: 12),
            _FileBox(
              file: state.file,
              onChoose: onChooseFile,
              onClear: onClearFile,
            ),
            const SizedBox(height: 12),
            Opacity(
              opacity: ready ? 1 : 0.55,
              child: PillButton(
                label: state.busy ? 'Sending…' : 'Send for verification',
                icon: matchIcon(
                  Icons.send_rounded,
                  'send',
                  size: 16,
                  color: ready ? Colors.white : AppColors.textMuted,
                ),
                foreground: ready ? Colors.white : AppColors.textMuted,
                gradient: ready ? kTealGradient : null,
                background: ready ? null : AppColors.bgTop,
                onTap: ready && canUpload ? onSend : null,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shown when `GET trust-badges` fails; the cards below still work.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: AppColors.coral.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          matchIcon(
            Icons.error_outline_rounded,
            'error',
            size: 18,
            color: AppColors.coral,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.coral,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            child: const Text(
              'Retry',
              style: TextStyle(
                color: AppColors.coral,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime d) {
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final l = d.toLocal();
  return '${l.day} ${m[l.month - 1]} ${l.year}';
}

/// One uploaded document with View and Delete actions.
class _UploadedDocTile extends StatelessWidget {
  const _UploadedDocTile({
    required this.doc,
    required this.deleting,
    required this.onView,
    required this.onDelete,
  });

  final UploadedDoc doc;
  final bool deleting;
  final VoidCallback onView;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (doc.docType.isNotEmpty && doc.docType != doc.name) doc.docType,
      if (doc.sizeBytes != null) PickedDoc('', doc.sizeBytes!).sizeLabel,
      if (doc.submittedAt != null) _formatDate(doc.submittedAt!),
    ].join(' · ');

    return Opacity(
      opacity: deleting ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.blueTintBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.tealMid.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: matchIcon(
                doc.isPdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.image_outlined,
                'file',
                size: 20,
                color: AppColors.tealMid,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  if (meta.isNotEmpty)
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'View document',
              onPressed: deleting ? null : onView,
              icon: matchIcon(
                Icons.visibility_outlined,
                'view',
                size: 20,
                color: AppColors.tealMid,
              ),
            ),
            deleting
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.coral,
                      ),
                    ),
                  )
                : IconButton(
                    tooltip: 'Delete document',
                    onPressed: onDelete,
                    icon: matchIcon(
                      Icons.delete_outline_rounded,
                      'delete',
                      size: 20,
                      color: AppColors.coral,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

/// Full-screen preview of an uploaded document. Images are zoomable;
/// PDFs show a placeholder until a PDF viewer is added.
class DocumentViewerScreen extends StatelessWidget {
  const DocumentViewerScreen({super.key, required this.doc});
  final UploadedDoc doc;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          doc.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16),
        ),
      ),
      body: SafeArea(child: Center(child: _body())),
    );
  }

  Widget _body() {
    if (doc.isPdf) return _pdfPlaceholder();

    final local = doc.localPath;
    final Widget image;
    if (local != null && File(local).existsSync()) {
      image = Image.file(File(local), errorBuilder: (_, _, _) => _error());
    } else if (doc.url != null) {
      image = Image.network(
        doc.url!,
        loadingBuilder: (_, child, progress) => progress == null
            ? child
            : const CircularProgressIndicator(color: Colors.white),
        errorBuilder: (_, _, _) => _error(),
      );
    } else {
      return _error();
    }
    return InteractiveViewer(minScale: 1, maxScale: 5, child: image);
  }

  Widget _pdfPlaceholder() => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.picture_as_pdf_outlined,
          size: 72,
          color: Colors.white70,
        ),
        const SizedBox(height: 12),
        Text(
          doc.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          "PDF preview isn't available yet.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60, fontSize: 13),
        ),
      ],
    ),
  );

  Widget _error() => const Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.broken_image_outlined, size: 56, color: Colors.white54),
      SizedBox(height: 8),
      Text(
        "Couldn't load this document",
        style: TextStyle(color: Colors.white70, fontSize: 13),
      ),
    ],
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill(this.status);
  final BadgeStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      BadgeStatus.verified => (
        AppColors.verified.withValues(alpha: 0.12),
        AppColors.verified,
      ),
      BadgeStatus.pending => (AppColors.toggleBg, AppColors.goldDark),
      BadgeStatus.rejected => (
        AppColors.coral.withValues(alpha: 0.1),
        AppColors.coral,
      ),
      BadgeStatus.notVerified => (AppColors.bgTop, AppColors.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

/// A non-interactive label showing an example of an accepted document.
class _DocChip extends StatelessWidget {
  const _DocChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: ShapeDecoration(
        color: AppColors.loginA,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.goldBorder),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          matchIcon(
            Icons.description_outlined,
            'doc',
            size: 15,
            color: AppColors.goldDark,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.goldDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _FileBox extends StatelessWidget {
  const _FileBox({
    required this.file,
    required this.onChoose,
    required this.onClear,
  });
  final PickedDoc? file;
  final VoidCallback onChoose;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (file != null) {
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.tealMid),
        ),
        child: Row(
          children: [
            matchIcon(
              file!.name.toLowerCase().endsWith('.pdf')
                  ? Icons.picture_as_pdf_outlined
                  : Icons.image_outlined,
              'file',
              size: 22,
              color: AppColors.tealMid,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    file!.sizeLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Remove file',
              onPressed: onClear,
              icon: matchIcon(
                Icons.close_rounded,
                'close',
                size: 20,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    return Semantics(
      button: true,
      label: 'Choose file',
      child: CustomPaint(
        foregroundPainter: const DashedRRectPainter(
          color: AppColors.fieldBorder,
          radius: 16,
        ),
        child: Material(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onChoose,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  matchIcon(
                    Icons.upload_rounded,
                    'upload',
                    size: 24,
                    color: AppColors.tealMid,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose file',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.tealMid,
                    ),
                  ),
                  const Text(
                    'No file chosen',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          matchIcon(icon, 'status', size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, height: 1.4, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Teal intro card with a large icon (used by Trust Badge and Safe Matrimony).
class InfoHero extends StatelessWidget {
  const InfoHero({
    super.key,
    required this.title,
    required this.body,
    required this.icon,
    required this.iconName,
  });

  final String title;
  final String body;
  final IconData icon;
  final String iconName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealB, AppColors.tealC],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.sparkleGold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: matchIcon(
              icon,
              iconName,
              size: 44,
              color: AppColors.sparkleGold,
            ),
          ),
        ],
      ),
    );
  }
}
