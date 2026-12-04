import 'package:flutter/material.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/model/contacts_viewed_by_me_model.dart';
import 'package:vivahbharath_app/model/contacts_viewed_you_model.dart';
import 'package:vivahbharath_app/model/delete_withdraw_request_model.dart';
import 'package:vivahbharath_app/model/deleteforme_request_model.dart';
import 'package:vivahbharath_app/model/dont_show_matches_model.dart';
import 'package:vivahbharath_app/model/dont_show_model.dart';
import 'package:vivahbharath_app/model/education_matches_model.dart';
import 'package:vivahbharath_app/model/family_matches_model.dart';
import 'package:vivahbharath_app/model/get_my_profile_model.dart';
import 'package:vivahbharath_app/model/inbox_interest_model.dart';
import 'package:vivahbharath_app/model/inbox_request_model.dart';
import 'package:vivahbharath_app/model/online_matches_model.dart';
import 'package:vivahbharath_app/model/profession_matches_model.dart';
import 'package:vivahbharath_app/model/religion_match_model.dart';
import 'package:vivahbharath_app/model/request_model.dart';
import 'package:vivahbharath_app/model/respond_interest_model.dart';
import 'package:vivahbharath_app/model/respond_request_model.dart';
import 'package:vivahbharath_app/model/send_interest_model.dart';
import 'package:vivahbharath_app/model/send_request_model.dart';
import 'package:vivahbharath_app/model/withdraw_model.dart';
import 'package:vivahbharath_app/model/withdraw_request_model.dart';
import 'package:vivahbharath_app/services/provider_helper_class.dart';
import 'package:vivahbharath_app/view/custom/gender_avatr.dart';

class InboxProvider extends ProviderHelperClass with ChangeNotifier {
 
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
  InboxInterestModel? inboxInterestModel;
  RespondInterestModel? respondInterestModel;
  RequestModel? requestModel;
  RespondRequestModel? respondRequestModel;
  WithdrawRequestModel? withdrawRequestModel;
  InboxRequestModel? inboxRequestModel;
  DeleteformeRequestModel? deleteForMeRequestModel;
  DeleteWithdrawRequestModel? deleteWithdrawRequestModel;
  GetMyProfileModel? getMyProfileModel;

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


  /// Own flag so the drawer / profile tab don't fight the shared [loaderState].
  bool myProfileLoading = false;
  String? myProfileError;
  Future<void>? _myProfileCall;

  /// Loads `my-profile`. Concurrent callers share one request; pass
  /// [force] = false to skip the call when the profile is already loaded.
  Future<void> getMyProfile({bool force = true}) {
    if (!force && getMyProfileModel != null) return Future.value();
    return _myProfileCall ??= _fetchMyProfile().whenComplete(() => _myProfileCall = null);
  }

  Future<void> _fetchMyProfile() async {
    myProfileLoading = true;
    myProfileError = null;
    notifyListeners();
    try {
      final network = await CommonFunctions.checkInternetConnection();
      if (!network) {
        myProfileError = 'No internet connection';
        return;
      }
      var res = await serviceConfig.getMyProfile();
      if (res.isValue) {
        getMyProfileModel = res.asValue!.value;
        await UserGender.set(getMyProfileModel?.data?.basicDetails?.gender);
      } else {
        myProfileError = 'Could not load your profile';
      }
    } catch (e) {
      debugPrint('exception in get my profile details: $e');
      myProfileError = 'Could not load your profile';
    } finally {
      myProfileLoading = false;
      notifyListeners();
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
 @override
  void updateLoadState(LoaderState state) {
    loaderState = state;
    notifyListeners();
  }
}