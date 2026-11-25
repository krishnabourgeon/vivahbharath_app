// Response of `GET inbox/requests?direction=&status=&type=`.
//
//     final inboxRequestModel = inboxRequestModelFromJson(jsonString);
//
// Parsing is null-tolerant (hidden profiles may send null name/photo fields,
// pending requests have no `responded_at`, booleans may arrive as 0/1).
// `Privacy`, `TrustBadge` and `StatusCounts` are shared with the interests
// model so both can be imported together.

import 'dart:convert';

import 'package:vivahbharath_app/model/inbox_interest_model.dart'
    show Privacy, TrustBadge, StatusCounts;

InboxRequestModel inboxRequestModelFromJson(String str) =>
    InboxRequestModel.fromJson(json.decode(str));

String _s(dynamic v) => v == null ? '' : v.toString();
bool _b(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';
int _i(dynamic v) => v is int ? v : int.tryParse(_s(v)) ?? 0;
DateTime? _d(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());
List<Map<String, dynamic>> _maps(dynamic v) => v is List
    ? [for (final x in v) if (x is Map) Map<String, dynamic>.from(x)]
    : const [];
Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : const {};

/// Request status, as the app uses it.
enum RequestState { pending, accepted, declined, withdrawn }

/// Values sent as the `direction` query param.
enum RequestDirection { received, sent }

class InboxRequestModel {
  InboxRequestModel({
    required this.success,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.data,
    required this.statusCounts,
    this.nextPageUrl,
  });

  final bool success;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final String? nextPageUrl;
  final List<InboxRequest> data;
  final StatusCounts statusCounts;

  factory InboxRequestModel.fromJson(Map<String, dynamic> json) =>
      InboxRequestModel(
        success: json['success'] == null ? true : _b(json['success']),
        currentPage: _i(json['current_page'] ?? 1),
        lastPage: _i(json['last_page'] ?? 1),
        perPage: _i(json['per_page']),
        total: _i(json['total']),
        nextPageUrl: json['next_page_url']?.toString(),
        data: [for (final m in _maps(json['data'])) InboxRequest.fromJson(m)],
        statusCounts: StatusCounts.fromJson(_map(json['status_counts'])),
      );
}

class InboxRequest {
  InboxRequest({
    required this.id,
    required this.profileId,
    required this.name,
    required this.isNameHidden,
    required this.age,
    required this.height,
    required this.religion,
    required this.caste,
    required this.community,
    required this.motherTongue,
    required this.education,
    required this.occupation,
    required this.city,
    required this.state,
    required this.country,
    required this.location,
    required this.imageUrl,
    required this.isPhotoHidden,
    required this.verified,
    required this.isOnline,
    required this.lastSeen,
    required this.isShortlisted,
    required this.profileAvailable,
    required this.unavailableMessage,
    required this.privacy,
    required this.emailVerify,
    required this.mobileVerify,
    required this.trustBadges,
    required this.requestId,
    required this.requestType,
    required this.typeLabel,
    required this.requestStatus,
    required this.statusLabel,
    required this.direction,
    required this.date,
    required this.timeAgo,
    required this.respondedAt,
    required this.logId,
    required this.isRemoved,
    required this.canRespond,
    required this.canWithdraw,
    required this.canDelete,
  });

  /// The other member's user id.
  final int id;
  final String profileId;
  final String name;
  final bool isNameHidden;
  final int age;
  final String height;
  final String religion;
  final String caste;
  final String community;
  final String motherTongue;
  final String education;
  final String occupation;
  final String city;
  final String state;
  final String country;
  final String location;
  final String imageUrl;
  final bool isPhotoHidden;
  final bool verified;
  final bool isOnline;
  final String lastSeen;
  bool isShortlisted;
  final bool profileAvailable;
  final String? unavailableMessage;
  final Privacy privacy;
  final bool emailVerify;
  final bool mobileVerify;
  final List<TrustBadge> trustBadges;

  /// The request's own id (used for respond / withdraw / delete).
  final int requestId;

  /// `name`, `photo`, `number` (or `mobile`) or `horoscope`.
  final String requestType;
  final String typeLabel;
  final int requestStatus;
  final String statusLabel;
  final String direction;
  final DateTime? date;
  final String timeAgo;
  final DateTime? respondedAt;
  final dynamic logId;
  final bool isRemoved;
  final bool canRespond;
  final bool canWithdraw;
  final bool canDelete;

  bool get isSent => direction.toLowerCase() == 'sent';

  /// [requestType] normalised to `name` / `photo` / `number` / `horoscope`.
  String get typeKey {
    final t = requestType.toLowerCase();
    if (t.contains('photo')) return 'photo';
    if (t.contains('horo')) return 'horoscope';
    if (t.contains('num') || t.contains('mobile') || t.contains('phone')) {
      return 'number';
    }
    if (t.contains('name')) return 'name';
    return t;
  }

  /// Status from `status_label`, falling back to the numeric
  /// `request_status` (0 pending, 1 accepted, 2 declined, 3 withdrawn).
  RequestState get status {
    final l = statusLabel.toLowerCase();
    if (l.contains('withdraw')) return RequestState.withdrawn;
    if (l.contains('accept') || l.contains('approv')) {
      return RequestState.accepted;
    }
    if (l.contains('declin') || l.contains('reject')) {
      return RequestState.declined;
    }
    if (l.contains('pend')) return RequestState.pending;
    return switch (requestStatus) {
      1 => RequestState.accepted,
      2 => RequestState.declined,
      3 => RequestState.withdrawn,
      _ => RequestState.pending,
    };
  }

  /// "28 Yrs · 5'4" · Hindu · Nair"
  String get line1 => [
        if (age > 0) '$age Yrs',
        height,
        religion,
        caste.isNotEmpty ? caste : community,
      ].where((e) => e.trim().isNotEmpty).join(' · ');

  /// "Bachelors Degree · Software Engineer"
  String get line2 =>
      [education, occupation].where((e) => e.trim().isNotEmpty).join(' · ');

  /// "Kozhikode · Kerala · India"
  String get line3 {
    final parts =
        [city, state, country].where((e) => e.trim().isNotEmpty).toList();
    return parts.isNotEmpty ? parts.join(' · ') : location;
  }

  String? get photo => isPhotoHidden || imageUrl.isEmpty ? null : imageUrl;

  factory InboxRequest.fromJson(Map<String, dynamic> json) => InboxRequest(
        id: _i(json['id']),
        profileId: _s(json['profile_id']),
        name: _s(json['name']),
        isNameHidden: _b(json['is_name_hidden']),
        age: _i(json['age']),
        height: _s(json['height']),
        religion: _s(json['religion']),
        caste: _s(json['caste']),
        community: _s(json['community']),
        motherTongue: _s(json['mother_tongue']),
        education: _s(json['education']),
        occupation: _s(json['occupation']),
        city: _s(json['city']),
        state: _s(json['state']),
        country: _s(json['country']),
        location: _s(json['location']),
        imageUrl: _s(json['image_url']),
        isPhotoHidden: _b(json['is_photo_hidden']),
        verified: _b(json['verified']),
        isOnline: _b(json['is_online']),
        lastSeen: _s(json['last_seen']),
        isShortlisted: _b(json['is_shortlisted']),
        profileAvailable: json['profile_available'] == null
            ? true
            : _b(json['profile_available']),
        unavailableMessage: json['unavailable_message']?.toString(),
        privacy: Privacy.fromJson(_map(json['privacy'])),
        emailVerify: _b(json['email_verify']),
        mobileVerify: _b(json['mobile_verify']),
        trustBadges: [
          for (final m in _maps(json['trust_badges'])) TrustBadge.fromJson(m)
        ],
        requestId: _i(json['request_id']),
        requestType: _s(json['request_type']),
        typeLabel: _s(json['type_label']),
        requestStatus: _i(json['request_status']),
        statusLabel: _s(json['status_label']),
        direction: _s(json['direction']),
        date: _d(json['date']),
        timeAgo: _s(json['time_ago']),
        respondedAt: _d(json['responded_at']),
        logId: json['log_id'],
        isRemoved: _b(json['is_removed']),
        canRespond: _b(json['can_respond']),
        canWithdraw: _b(json['can_withdraw']),
        canDelete: _b(json['can_delete']),
      );
}
