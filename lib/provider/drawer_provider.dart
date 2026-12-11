import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/model/add_trust_badge_model.dart';
import 'package:vivahbharath_app/model/current_subscription_model.dart';
import 'package:vivahbharath_app/model/delete_trust_badge_model.dart';
import 'package:vivahbharath_app/model/edit_profile_body.dart';
import 'package:vivahbharath_app/model/edit_profile_model.dart';
import 'package:vivahbharath_app/model/email_send_code_model.dart';
import 'package:vivahbharath_app/model/email_verify_code_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/get_privacy_settings_model.dart';
import 'package:vivahbharath_app/model/my_photos_model.dart';
import 'package:vivahbharath_app/model/privacy_settings_body.dart';
import 'package:vivahbharath_app/model/privacy_settings_model.dart';
import 'package:vivahbharath_app/model/verification_status_model.dart';
import 'package:vivahbharath_app/model/view_trust_badge_model.dart';
import 'package:vivahbharath_app/services/provider_helper_class.dart';

class DrawerProvider extends ProviderHelperClass with ChangeNotifier {
  AddTrustBadgeModel? addTrustBadgeModel;
  String? addTrustBadgeError;
  ViewTrustBadgeModel? viewTrustBadgeModel;
  DeleteTrustBadgeModel? deleteTrustBadgeModel;
  VerificationStatusModel? verificationStatusModel;
  EmailVerfiyCodeModel? emailVerfiyCodeModel;
  EmailSendCodeModel? emailSendCodeModel;
  GetPrivacySettingsModel? getPrivacySettingsModel;
  PrivacySettingsModel? privacySettingsModel;
  EditProfileModel? editProfileModel;
  CurrentSubscriptionModel? currentSubscriptionModel;
  MyPhotosModel? myPhotosModel;
  String? verificationStatusError;
  String? emailSendCodeError;
  String? emailVerifyCodeError;
  String? viewTrustBadgeError;
  String? deleteTrustBadgeError;
  String? getPrivacySettinsError;
  String? privacySettingsError;
  String? editProfileError;
  String? currentSubscriptionError;
  String? myPhotosError;


  Future<bool> addTrustBadge({
    required String badgetype,
    required File document,
  }) async {
    addTrustBadgeError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      addTrustBadgeError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.addTrustBadge(
          badgetype: badgetype, document: document);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is AddTrustBadgeModel) {
        addTrustBadgeModel = result;
      } else if (result is ErrorResponseModel) {
        addTrustBadgeError =
            result.errorMessage ?? 'Something went wrong. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in add trust badge :$e');
      addTrustBadgeError = 'Something went wrong. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }



  Future<bool> viewTrustBadge() async {
    viewTrustBadgeError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      viewTrustBadgeError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.viewTrustBadge();
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is ViewTrustBadgeModel) {
        viewTrustBadgeModel = result;
      } else if (result is ErrorResponseModel) {
        viewTrustBadgeError = result.errorMessage ??
            'Could not load your trust badges. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in view trust badge: $e');
      viewTrustBadgeError =
          'Could not load your trust badges. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }


  Future<bool> deleteTrustBadge(String badgeType) async {
    deleteTrustBadgeError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      deleteTrustBadgeError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.deleteTrustBadge(badgeType);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is DeleteTrustBadgeModel) {
        deleteTrustBadgeModel = result;
      } else if (result is ErrorResponseModel) {
        deleteTrustBadgeError = result.errorMessage ??
            'Could not delete the document. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in delete trust badge: $e');
      deleteTrustBadgeError =
          'Could not delete the document. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }



  Future<bool> verificationStatus() async {
    verificationStatusError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      verificationStatusError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.verificationStatus();
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is VerificationStatusModel) {
        verificationStatusModel = result;
      } else if (result is ErrorResponseModel) {
        verificationStatusError = result.errorMessage ??
            'Could not load your verification status. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in verification status request: $e');
      verificationStatusError =
          'Could not load your verification status. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }


  Future<bool> emailSendCode(String email) async {
    emailSendCodeError = null;
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      emailSendCodeError = 'No internet connection';
      notifyListeners();
      return false;
    }
    try {
      final res = await serviceConfig.emailSendCode(email);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is EmailSendCodeModel) {
        emailSendCodeModel = result;
      } else if (result is ErrorResponseModel) {
        emailSendCodeError =
            result.errorMessage ?? "Couldn't send the code. Please try again";
      }
      notifyListeners();
      return res.isValue;
    } catch (e) {
      debugPrint('exception in email send code : $e');
      emailSendCodeError = "Couldn't send the code. Please try again";
      notifyListeners();
      return false;
    }
  }


  Future<bool> emailVerifyCode(String email, String code) async {
    emailVerifyCodeError = null;
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      emailVerifyCodeError = 'No internet connection';
      notifyListeners();
      return false;
    }
    try {
      final res = await serviceConfig.emailVerifyCode(email, code);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is EmailVerfiyCodeModel) {
        emailVerfiyCodeModel = result;
      } else if (result is ErrorResponseModel) {
        emailVerifyCodeError = result.errorMessage ??
            "That code isn't right. Check and try again.";
      }
      notifyListeners();
      return res.isValue;
    } catch (e) {
      debugPrint('exception in email verify code : $e');
      emailVerifyCodeError = "That code isn't right. Check and try again.";
      notifyListeners();
      return false;
    }
  }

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

  
  Future<bool> getPrivacySettings() async {
    getPrivacySettinsError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(!network){
      getPrivacySettinsError = 'No internet connection';
      updateLoadState(LoaderState.loaded);
      return false;
    }
    try{
      var res = await serviceConfig.getPrivacySettings();
      final result = res.asValue?.value ?? res.asError?.error;
      if(result is GetPrivacySettingsModel) {
        getPrivacySettingsModel = result;
        getPrivacySettinsError = null;
      } else if(result is ErrorResponseModel){
        getPrivacySettinsError = result.errorMessage ?? 'Something went wrong';
      }
      updateLoadState(LoaderState.loaded);
      notifyListeners();
      return res.isValue;
    } catch (e) {
      debugPrint('exception in getPrivacySettings: $e');
      getPrivacySettinsError = 'Something went wrong. Please try again';
      updateLoadState(LoaderState.loaded);
      return false;
    }
  } 


  Future<bool> myPhotos() async {
    myPhotosError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(!network){
      myPhotosError = 'No internet connection';
      updateLoadState(LoaderState.loaded);
      return false;
    }
    try{
      var res = await serviceConfig.myPhotos();
      final result = res.asValue?.value ?? res.asError?.error;
      if(result is MyPhotosModel) {
        myPhotosModel = result;
        myPhotosError = null;
      } else if(result is ErrorResponseModel){
        myPhotosError = result.errorMessage ?? 'Something went wrong';
      }
      updateLoadState(LoaderState.loaded);
      notifyListeners();
      return res.isValue;
    } catch (e) {
      debugPrint('exception in myPhotos: $e');
      myPhotosError = 'Something went wrong. Please try again';
      updateLoadState(LoaderState.loaded);
      return false;
    }
  } 


    Future<bool> editProfile(EditProfileBody body) async {
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      editProfileError = 'No internet connection';
      updateLoadState(LoaderState.loaded);
      return false;
    }
    try {
      var res = await serviceConfig.editProfile(body);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is EditProfileModel) {
        editProfileModel = result;
        editProfileError = null;
      } else if (result is ErrorResponseModel) {
        editProfileError = result.errorMessage ?? 'Something went wrong';
      }
      updateLoadState(LoaderState.loaded);
      notifyListeners();
      return res.isValue;
    } catch (e) {
      debugPrint('exception in edit profile: $e');
      editProfileError = 'Something went wrong. Please try again';
      updateLoadState(LoaderState.loaded);
      return false;
    }
  }



  /// True while `subscription/current` is in flight. Kept separate from the
  /// shared [loaderState] so other drawer calls don't affect the membership UI.
  bool currentSubscriptionLoading = false;

  Future<bool> currentSubscription() async {
    if (currentSubscriptionLoading) return false;
    currentSubscriptionLoading = true;
    currentSubscriptionError = null;
    updateLoadState(LoaderState.loading);
    try {
      final network = await CommonFunctions.checkInternetConnection();
      if (!network) {
        currentSubscriptionError = 'No internet connection';
        updateLoadState(LoaderState.networkErr);
        return false;
      }
      final res = await serviceConfig.currentSubscription();
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is CurrentSubscriptionModel) {
        currentSubscriptionModel = result;
      } else if (result is ErrorResponseModel) {
        currentSubscriptionError = result.errorMessage ??
            'Could not load subscription details. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in subscription details: $e');
      currentSubscriptionError =
          'Could not load your subscription details. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    } finally {
      currentSubscriptionLoading = false;
      notifyListeners();
    }
  }


  @override
  void updateLoadState(LoaderState state) {
    loaderState = state;
    notifyListeners();
  }
}
