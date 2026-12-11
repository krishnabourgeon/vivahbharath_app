import 'package:async/async.dart';
import 'package:flutter/foundation.dart';
import 'package:vivahbharath_app/model/delete_withdraw_request_model.dart';
import 'package:vivahbharath_app/model/deleteforme_request_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/inbox_interest_model.dart'
    show StatusCounts;
import 'package:vivahbharath_app/model/inbox_request_model.dart';
import 'package:vivahbharath_app/model/respond_request_model.dart';
import 'package:vivahbharath_app/model/send_request_model.dart';
import 'package:vivahbharath_app/model/view_request.dart';
import 'package:vivahbharath_app/model/withdraw_request_model.dart';
import 'package:vivahbharath_app/provider/home_provider.dart';
import 'package:vivahbharath_app/provider/inbox_provider.dart';
import 'package:vivahbharath_app/services/api_message.dart';
import 'package:vivahbharath_app/services/service_config.dart';
import 'package:vivahbharath_app/view/drawer/common_activity.dart'
    show ActivityPerson;

// Privacy request actions (name / photo / number / horoscope), called straight
// on the existing [ServiceConfig] methods — same approach as
// `interest_actions.dart`. Every action returns null on success, or a message
// to show the member.

final ServiceConfig _service = ServiceConfig();

/// API value for a request type, used as `request_type` when sending and as
/// `type` when listing. The API groups requests as name / photo / number /
/// horoscope, so the mobile number request goes as `number`.
String requestTypeApi(ViewRequestType t) => switch (t) {
      ViewRequestType.name => 'name',
      ViewRequestType.photo => 'photo',
      ViewRequestType.mobile => 'number',
      ViewRequestType.horoscope => 'horoscope',
    };

/// Card person built from an API request.
ActivityPerson requestPersonOf(InboxRequest r) => ActivityPerson(
      id: r.profileId.isEmpty ? 'VB[ID]' : r.profileId,
      name: r.name,
      nameHidden: r.isNameHidden,
      lastSeen: r.isOnline ? 'Online now' : r.lastSeen,
      line1: r.line1,
      line2: r.line2,
      line3: r.line3,
      online: r.isOnline,
      verified: r.verified,
      photoUrl: r.photo,
    );

/// `receiverId:type` pairs with a send in flight (stops double taps).
final Set<String> _sending = {};

/// `POST requests/send` — asks member [receiverId] to reveal [type].
Future<String?> sendRequestApi(int? receiverId, ViewRequestType type) async {
  if (receiverId == null) return 'This profile cannot be requested right now';
  final key = '$receiverId:${type.name}';
  if (!_sending.add(key)) return 'Sending your request…';
  try {
    return await _call(
      () => _service.requestSend(requestTypeApi(type), receiverId),
      'Could not send your ${type.label.toLowerCase()} request. Please try again',
    );
  } finally {
    _sending.remove(key);
  }
}

/// `POST inbox/requests/{id}/respond` — approves or declines a received request.
Future<String?> respondRequestApi(InboxRequest r, {required bool accept}) =>
    _call(
      () => _service.respondRequest(
          '${r.requestId}', accept ? 'accepted' : 'declined'),
      accept
          ? 'Could not approve this request. Please try again'
          : 'Could not decline this request. Please try again',
    );

/// `POST inbox/requests/{id}/withdraw` — withdraws a sent, pending request.
Future<String?> withdrawRequestApi(InboxRequest r) => _call(
      () => _service.withdrawRequest('${r.requestId}'),
      'Could not withdraw this request. Please try again',
    );

/// Withdrawn requests deleted in this session (by request id), so their
/// Delete button stays hidden even if a reload still lists them.
final Set<int> _deleted = {};

/// `DELETE inbox/requests/withdrawn/{id}` — removes a withdrawn request.
/// Withdrawn entries are named by their log id when the list sends one.
Future<String?> deleteWithdrawnRequestApi(InboxRequest r) async {
  final error = await _call(
    () => _service.deleteWithdrawRequest(
        '${r.logId ?? r.requestId}', r.id, r.requestType),
    'Could not delete this request. Please try again',
  );
  if (error == null) _deleted.add(r.requestId);
  return error;
}

/// `DELETE inbox/requests/{id}` — removes a declined request from this
/// member's list only ("delete for me").
Future<String?> deleteDeclinedRequestApi(InboxRequest r) async {
  final error = await _call(
    () => _service.deleteForMe('${r.requestId}', r.id, r.requestType),
    'Could not delete this request. Please try again',
  );
  if (error == null) _deleted.add(r.requestId);
  return error;
}

/// Whether declined request [r] can still be deleted for this member.
bool canDeleteDeclinedRequest(InboxRequest r) =>
    !r.isRemoved && !_deleted.contains(r.requestId);

/// Whether withdrawn request [r] can still be deleted.
bool canDeleteWithdrawnRequest(InboxRequest r) =>
    !r.isRemoved &&
    !_deleted.contains(r.requestId) &&
    (r.canDelete || r.isSent);

Future<String?> _call(Future<Result> Function() request, String fallback) async {
  try {
    final res = await request();
    if (res.isError) {
      final e = res.asError!.error;
      return e is ErrorResponseModel ? (e.errorMessage ?? fallback) : fallback;
    }
    final (ok, message) = switch (res.asValue!.value) {
      SendRequestModel m => (m.success, m.message),
      RespondRequestModel m => (m.success, m.message),
      WithdrawRequestModel m => (m.success, m.message),
      DeleteWithdrawRequestModel m => (m.success, m.message),
      DeleteformeRequestModel m => (m.success, m.message),
      _ => (true, ''),
    };
    if (ok) return null;
    return message.isEmpty ? fallback : message;
  } catch (e) {
    // The response models are strict, so an error body without `data`
    // throws while parsing; show the fallback message then.
    debugPrint('request action failed: $e');
    // A 4xx / 5xx body carries the backend's reason.
    return apiMessageOf(e) ?? fallback;
  }
}

/// One screen's view of `GET inbox/requests`, loaded through
/// [HomeProvider.getRequest]. Used by Inbox and Manage Request.
///
/// HomeProvider keeps a single [HomeProvider.inboxRequestModel], so each load
/// snapshots it here and ignores the result of a superseded load.
class RequestFeed {
  List<InboxRequest> items = const [];
  StatusCounts counts = StatusCounts();
  bool loading = false;
  bool loaded = false;
  String? error;

  /// Request ids with an approve / decline / withdraw / delete in flight.
  final Set<int> busy = {};

  int _token = 0;

  bool isBusy(InboxRequest r) => busy.contains(r.requestId);

  int count(RequestState s) => switch (s) {
        RequestState.pending => counts.pending,
        RequestState.accepted => counts.accepted,
        RequestState.declined => counts.declined,
        RequestState.withdrawn => counts.withdrawn,
      };


  Future<void> load(
    InboxProvider home,
    RequestDirection dir,
    RequestState? status,
    ViewRequestType type, {
    required VoidCallback onChange,
    bool resetCounts = false,
  }) async {
    final token = ++_token;
    items = const [];
    loading = true;
    loaded = false;
    error = null;
    if (resetCounts) counts = StatusCounts();
    onChange();

    home.inboxRequestModel = null;
    await home.getRequest(dir.name, status?.name ?? 'all', requestTypeApi(type));
    if (token != _token) return;

    final m = home.inboxRequestModel;
    loading = false;
    loaded = true;
    if (m == null) {
      error = 'Could not load requests. Check your connection and try again.';
    } else {
      items = m.data;
      counts = m.statusCounts;
    }
    onChange();
  }

  Future<String?> _run(InboxRequest r, Future<String?> Function() call,
      VoidCallback onChange) async {
    if (!busy.add(r.requestId)) return null;
    onChange();
    try {
      return await call();
    } finally {
      busy.remove(r.requestId);
      onChange();
    }
  }

  Future<String?> accept(InboxRequest r, VoidCallback onChange) =>
      _run(r, () => respondRequestApi(r, accept: true), onChange);

  Future<String?> decline(InboxRequest r, VoidCallback onChange) =>
      _run(r, () => respondRequestApi(r, accept: false), onChange);

  Future<String?> withdraw(InboxRequest r, VoidCallback onChange) =>
      _run(r, () => withdrawRequestApi(r), onChange);

  Future<String?> delete(InboxRequest r, VoidCallback onChange) =>
      _run(r, () => deleteWithdrawnRequestApi(r), onChange);

  Future<String?> deleteDeclined(InboxRequest r, VoidCallback onChange) =>
      _run(r, () => deleteDeclinedRequestApi(r), onChange);
}
