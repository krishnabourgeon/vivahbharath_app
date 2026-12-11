import 'package:flutter/material.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/model/chat_model.dart';
import 'package:vivahbharath_app/model/dashboard_model.dart';
import 'package:vivahbharath_app/model/all_matches_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/keyword_search_model.dart';
import 'package:vivahbharath_app/model/match_profile.dart';
import 'package:vivahbharath_app/model/new_matches_model.dart';
import 'package:vivahbharath_app/model/profile_id_search_model.dart';
import 'package:vivahbharath_app/model/save_search_body.dart';
import 'package:vivahbharath_app/model/save_search_model.dart';
import 'package:vivahbharath_app/model/shortlist_model.dart';
import 'package:vivahbharath_app/model/shortlisted_by_you_model.dart';
import 'package:vivahbharath_app/model/viewed_by_me_model.dart';
import 'package:vivahbharath_app/model/viewed_me_model.dart';
import 'package:vivahbharath_app/services/api_message.dart';
import 'package:vivahbharath_app/services/provider_helper_class.dart';

class HomeProvider extends ProviderHelperClass with ChangeNotifier {
  DashboardModel? dashboardModel;
  AllMatchesModel? allMatchesModel;
  NewMatchesModel? newMatchesModel;
  ViewedByMeModel? viewedByMeModel;
  ViewedMeMatchesModel? viewedMeModel;
  ShortlistedByYouMatchesModel? shortlistedByYouModel;
  ShortlistedByYouMatchesModel? shortlistedYouMatchesModel;
  ChatModel? chatModel;
  ShortListModel? shortListModel;
  ProfileIdSearchModel? profileIdSearchModel;
  KeywordSearchModel? keywordSearchModel;
  SaveSearchModel? saveSearchModel;
  


  @override
  void updateLoadState(LoaderState state) {
    loaderState = state;
    notifyListeners();
  }

  // ── Home dashboard (GET home) ─────────────────────────────────────────────
  // The home screen uses its own flags instead of [loaderState], which every
  // other call in this provider also flips.

  bool dashboardLoading = false;

  /// Message to show when the last dashboard fetch failed (null = no error).
  String? dashboardError;

  Future<void>? _dashboardInFlight;

  /// Loads the home dashboard. Concurrent calls share one request; the
  /// previous data stays on screen while a refresh is running.
  Future<void> getDashboard() => _dashboardInFlight ??= _fetchDashboard().whenComplete(() => _dashboardInFlight = null);

  Future<void> _fetchDashboard() async {
    dashboardLoading = true;
    dashboardError = null;
    notifyListeners();
    try {
      final network = await CommonFunctions.checkInternetConnection();
      if (!network) {
        dashboardError = 'No internet connection';
        return;
      }
      final res = await serviceConfig.getDashboard();
      final value = res.asValue?.value;
      if (value is DashboardModel) {
        dashboardModel = value;
      } else {
        final err = res.asError?.error;
        dashboardError = err is ErrorResponseModel ? (err.errorMessage ?? 'Something went wrong') : 'Something went wrong';
      }
    } catch (e) {
      debugPrint('exception in dashboard: $e');
      dashboardError = 'Something went wrong. Please try again';
    } finally {
      dashboardLoading = false;
      notifyListeners();
    }
  }

  final Set<String> _homeShortlistBusy = {};

  /// Toggles shortlist for a member card on the home screen.
  /// Returns the new state, or null if the request failed (state reverted),
  /// with the backend's reason in [homeShortlistError].
  Future<bool?> toggleHomeShortlist(MatchProfile p) async {
    homeShortlistError = null;
    final id = p.apiId;
    if (id == null) return null;
    if (!_homeShortlistBusy.add(p.key)) return p.shortlisted;
    final before = p.shortlisted;
    _setHomeShortlisted(p, !before);
    try {
      final res = await serviceConfig.shorlist(id);
      final value = res.asValue?.value;
      if (value is ShortListModel) {
        final now = value.shortlisted ?? !before;
        _setHomeShortlisted(p, now);
        final counts = dashboardModel?.activityCounts;
        if (counts != null && now != before) {
          counts.shortlistedByMe = ((counts.shortlistedByMe ?? 0) + (now ? 1 : -1)).clamp(0, 1 << 30);
          notifyListeners();
        }
        return now;
      }
      if (res.isError) homeShortlistError = apiMessageOf(res.asError!.error);
    } catch (e) {
      debugPrint('exception in home shortlist: $e');
      homeShortlistError = apiMessageOf(e);
    } finally {
      _homeShortlistBusy.remove(p.key);
    }
    _setHomeShortlisted(p, before);
    return null;
  }

  /// Why the last [toggleHomeShortlist] failed, as sent by the backend
  /// (null when it succeeded or the backend gave no message).
  String? homeShortlistError;

  /// The same member can appear in several home sections; keep them in sync.
  void _setHomeShortlisted(MatchProfile p, bool value) {
    for (final q in _allHomeProfiles()) {
      if (q.key == p.key) q.shortlisted = value;
    }
    p.shortlisted = value;
    notifyListeners();
  }

  /// Marks an interest as sent on every home card for this member.
  // TODO: call the send-interest endpoint once it exists in ServiceConfig
  // (the Matches tab only updates local state today as well).
  void markHomeInterestSent(MatchProfile p) {
    for (final q in _allHomeProfiles()) {
      if (q.key == p.key) q.status = InterestStatus.awaiting;
    }
    p.status = InterestStatus.awaiting;
    notifyListeners();
  }

  Iterable<MatchProfile> _allHomeProfiles() sync* {
    final d = dashboardModel;
    if (d == null) return;
    yield* d.recommendations?.profiles ?? const <MatchProfile>[];
    yield* d.premiumMatches;
    yield* d.fromYourSearch;
    yield* d.dailyMatches;
    yield* d.newMatches;
    yield* d.recentVisited;
  }

  Future<void> getAllMatches() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getAllMatches();
        if (res.isValue) {
          allMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in all matches: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getNewMatches() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getNewMatches();
        if (res.isValue) {
          newMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in new matches: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getViewedMeMatches() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getViewedMeMatches();
        if (res.isValue) {
          viewedMeModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in viewed me: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getViewedByMe() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getViewedByMe();
        if (res.isValue) {
          viewedByMeModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in viewed by me: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getShortlistedByYou() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getShortlistedByYouMatches();
        if (res.isValue) {
          shortlistedByYouModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in shortlisted by you: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getShortlistedYou() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getShortlistedYouMatches();
        if (res.isValue) {
          shortlistedYouMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in shortlisted: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getChat() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.getChat();
        if (res.isValue) {
          chatModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in chat: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> shortlist(int id) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.shorlist(id);
        if (res.isValue) {
          shortListModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
          await getShortlistedByYou();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in shortlist: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }


  // ── Profile ID search (GET search/profile/{id}) ───────────────────────────
  // Own flags instead of [loaderState], which every other call also flips.

  bool profileIdSearchLoading = false;

  /// Message to show when the last profile ID search failed (null = no error).
  String? profileIdSearchError;

  int _profileIdRequest = 0;

  /// Searches members by profile ID (e.g. VBM26532747M).
  ///
  /// Returns the matches as [MatchProfile]s (empty = no member with that ID),
  /// or null on failure with the reason in [profileIdSearchError]. The raw
  /// response is kept in [profileIdSearchModel].
  Future<List<MatchProfile>?> profileidSearch(String profileId) async {
    final id = profileId.trim().toUpperCase();
    final req = ++_profileIdRequest;
    profileIdSearchModel = null;
    profileIdSearchError = null;
    if (id.isEmpty) {
      profileIdSearchError = 'Enter a profile ID';
      notifyListeners();
      return null;
    }
    profileIdSearchLoading = true;
    notifyListeners();

    List<MatchProfile>? result;
    String? error;
    ProfileIdSearchModel? model;
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      error = 'No internet connection. Please check your network and try again';
    } else {
      try {
        var res = await serviceConfig.profileidSearch(id);
        if (res.isValue) {
          model = res.asValue!.value as ProfileIdSearchModel;
          result = model.matchProfiles;
        } else {
          final e = res.asError?.error;
          error = e is ErrorResponseModel && e.errorMessage != null
              ? e.errorMessage
              : 'No profile found with ID $id';
        }
      } catch (e) {
        debugPrint("exception in profile id search : $e");
        error = 'Could not search for $id. Please try again';
      }
    }

    // A newer search started meanwhile: let it own the shared state.
    if (req == _profileIdRequest) {
      profileIdSearchModel = model;
      profileIdSearchError = error;
      profileIdSearchLoading = false;
      notifyListeners();
    }
    return result;
  }

  Future<void> keywordSearch(String keyword) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.keywordSearch(keyword);
        if(res.isValue){
          keywordSearchModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in family matches: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }



  Future<void> saveSearch(SaveSearchBody body) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.saveSearch(body);
        if(res.isValue){
          saveSearchModel = res.asValue!.value;
          
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in save search: $e');
        updateLoadState(LoaderState.loaded);

      }
    }      
  }
}
  
