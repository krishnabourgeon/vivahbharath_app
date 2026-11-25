import 'package:flutter/material.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/model/chat_model.dart';
import 'package:vivahbharath_app/model/contacts_viewed_by_me_model.dart';
import 'package:vivahbharath_app/model/contacts_viewed_you_model.dart';
import 'package:vivahbharath_app/model/dashboard_model.dart';
import 'package:vivahbharath_app/model/all_matches_model.dart';
import 'package:vivahbharath_app/model/delete_withdraw_request_model.dart';
import 'package:vivahbharath_app/model/deleteforme_request_model.dart';
import 'package:vivahbharath_app/model/dont_show_matches_model.dart';
import 'package:vivahbharath_app/model/dont_show_model.dart';
import 'package:vivahbharath_app/model/education_matches_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/family_matches_model.dart';
import 'package:vivahbharath_app/model/inbox_interest_model.dart';
import 'package:vivahbharath_app/model/inbox_request_model.dart';
// import 'package:vivahbharath_app/model/interest_received_all.dart';
// import 'package:vivahbharath_app/model/interest_recevied_model.dart';
//import 'package:vivahbharath_app/model/interest_send_model.dart';
import 'package:vivahbharath_app/model/match_profile.dart';
import 'package:vivahbharath_app/model/new_matches_model.dart';
import 'package:vivahbharath_app/model/online_matches_model.dart';
import 'package:vivahbharath_app/model/privacy_settings_body.dart';
import 'package:vivahbharath_app/model/privacy_settings_model.dart';
import 'package:vivahbharath_app/model/profession_matches_model.dart';
import 'package:vivahbharath_app/model/profile_id_search_model.dart';
import 'package:vivahbharath_app/model/religion_match_model.dart';
import 'package:vivahbharath_app/model/request_model.dart';
import 'package:vivahbharath_app/model/respond_interest_model.dart';
import 'package:vivahbharath_app/model/respond_request_model.dart';
import 'package:vivahbharath_app/model/send_interest_model.dart';
import 'package:vivahbharath_app/model/send_request_model.dart';
import 'package:vivahbharath_app/model/shortlist_model.dart';
import 'package:vivahbharath_app/model/shortlisted_by_you_model.dart';
import 'package:vivahbharath_app/model/shortlisted_you_model.dart';
import 'package:vivahbharath_app/model/viewed_by_me_model.dart';
import 'package:vivahbharath_app/model/viewed_me_model.dart';
import 'package:vivahbharath_app/model/withdraw_model.dart';
import 'package:vivahbharath_app/model/withdraw_request_model.dart';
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
  // InterestReceivedAllModel? interestReceivedAllModel;
  // InterestReceivedModel? interestReceivedModel;
  //InterestSentModel? interestSendModel;
  InboxInterestModel? inboxInterestModel;
  RespondInterestModel? respondInterestModel;
  RequestModel? requestModel;
  RespondRequestModel? respondRequestModel;
  WithdrawRequestModel? withdrawRequestModel;
  InboxRequestModel? inboxRequestModel;
  DeleteformeRequestModel? deleteForMeRequestModel;
  DeleteWithdrawRequestModel? deleteWithdrawRequestModel;
  ShortListModel? shortListModel;
  ContactsViewedByMeModel? contactsViewedByMeModel;
  ContactsViewedYouModel? contactsViewedYouModel;
  OnlineMatchesModel? onlineMatchesModel;
  ProfessionMatchesModel? professionMatchesModel;
  EducationMatchesModel? educationMatchesModel;
  FamilyMatchesModel? familyMatchesModel;
  ReligionMatchesModel? religionMatchesModel;
  DontShowMatchesModel? dontshowMatchesModel;
  DontShowModel? dontShowModel;
  SendInterestModel? sendInterestModel;
  WithdrawModel? withdrawModel;
  SendRequestModel? sendRequestModel;
  ProfileIdSearchModel? profileIdSearchModel;
  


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
  /// Returns the new state, or null if the request failed (state reverted).
  Future<bool?> toggleHomeShortlist(MatchProfile p) async {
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
          counts.shortlistedByMe = (counts.shortlistedByMe + (now ? 1 : -1)).clamp(0, 1 << 30);
          notifyListeners();
        }
        return now;
      }
    } catch (e) {
      debugPrint('exception in home shortlist: $e');
    } finally {
      _homeShortlistBusy.remove(p.key);
    }
    _setHomeShortlisted(p, before);
    return null;
  }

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
    yield* d.recommendations.profiles;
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

  Future<void> requestSend(String requesttype,int receiverid) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.requestSend(requesttype, receiverid);
        if (res.isValue) {
          sendRequestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in request send: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }



  Future<void> respondRequest(String requestid, String status) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network) {
      try{
        var res = await serviceConfig.respondRequest(requestid, status);
        if(res.isValue){
          respondRequestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in respond request: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> getRequest(String direction, String status, String type) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network) {
      try{
        var res = await serviceConfig.getRequest(direction, status, type);
        if(res.isValue){
          inboxRequestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in respond request: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }


  Future<void> withdrawRequest(String requestid) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network) {
      try{
        var res = await serviceConfig.withdrawRequest(requestid);
        if(res.isValue){
          withdrawRequestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in withdraw request: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }


  Future<void> deleteForMeRequest(String requestid, int receiverid ,String requestType) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network) {
      try{
        var res = await serviceConfig.deleteForMe(requestid,receiverid,requestType);
        if(res.isValue){
          deleteForMeRequestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in delete for me request: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> deleteWithdrawRequest(String requestid, int receiverid ,String requestType) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network) {
      try{
        var res = await serviceConfig.deleteWithdrawRequest(requestid,receiverid,requestType);
        if(res.isValue){
          deleteWithdrawRequestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in delete withdraw request: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }



  Future<void> contactsViewedByMe() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.contactsViewedByMe();
        if (res.isValue) {
          contactsViewedByMeModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in contacts viewed by me: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }


  Future<void> contactsViewedByYou() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.contactsViewedByYou();
        if (res.isValue) {
          contactsViewedYouModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in contacts viewed by you: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

Future<void> onlineMatches() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.onlineMatches();
        if (res.isValue) {
          onlineMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in online matches: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }


  Future<void> professionMatches() async { 
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (network) {
      try {
        var res = await serviceConfig.professionMatches();
        if (res.isValue) {
          professionMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in profession matches: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
    
  }


  Future<void> educationMatches() async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.educationMatches();
        if (res.isValue) {
          educationMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in education matches: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> familyMatches() async{
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.familyMatches();
        if(res.isValue){
          familyMatchesModel = res.asValue!.value;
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



    Future<void> religionMatches() async{
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.religionMatches();
        if(res.isValue){
          religionMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in religion matches: $e');
        updateLoadState(LoaderState.loaded);
        
      }
    }
  }


  Future<void> dontShowMatches() async{
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.dontshowMatches();
        if(res.isValue){
          dontshowMatchesModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);

          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint("exception in don't show matches: $e");
        updateLoadState(LoaderState.loaded);
        
      }
    }
  }

  Future<void> inboxMatches(String direction, String status) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.inboxInterest(direction, status);
        if(res.isValue){
          inboxInterestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint("exception in inbox interest: $e");
        updateLoadState(LoaderState.loaded);
      }
    }
  }



  Future<void> dontShow(String userid) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.dontShow(userid);
        if(res.isValue){
          dontShowModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in dontshow : $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }


  Future<void> sendInterest(int receiverid) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.sendInterest(receiverid);
        if(res.isValue){
          sendInterestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
           updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in dontshow : $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  Future<void> respondInterest(String status, String userid) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.respondInterest(status, userid);
        if(res.isValue){
          respondInterestModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
           updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in dontshow : $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  } 


    Future<void> withdraw(String withdraw) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(network){
      try{
        var res = await serviceConfig.withdraw(withdraw);
        if(res.isValue){
          withdrawModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
           updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in dontshow : $e');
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



  PrivacySettingsModel? privacySettingsModel;
  String? privacySettingsError;

  /// Saves the member's privacy flags (POST privacy-settings). On success
  /// [privacySettingsModel] holds the server's saved state; on failure
  /// [privacySettingsError] holds a message to show.
  ///
  /// TODO: there is no known endpoint to READ the current settings (GET
  /// privacy-settings returns 405). Add a fetch here once the backend
  /// exposes one; until then the screen seeds from [privacySettingsModel].
  Future<bool> privacySettings(PrivacySettingsBody body) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      privacySettingsError = 'No internet connection';
      updateLoadState(LoaderState.loaded);
      return false;
    }
    try {
      var res = await serviceConfig.privacySettings(body);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is PrivacySettingsModel) {
        privacySettingsModel = result;
        privacySettingsError = null;
      } else if (result is ErrorResponseModel) {
        privacySettingsError = result.errorMessage ?? 'Something went wrong';
      }
      updateLoadState(LoaderState.loaded);
      notifyListeners();
      return res.isValue;
    } catch (e) {
      debugPrint('exception in privacySettings: $e');
      privacySettingsError = 'Something went wrong. Please try again';
      updateLoadState(LoaderState.loaded);
      return false;
    }
  }
}
