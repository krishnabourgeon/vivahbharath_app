import 'package:flutter/material.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/model/account_delete_model.dart';
import 'package:vivahbharath_app/model/change_password_otp_model.dart';
import 'package:vivahbharath_app/model/delete_reasons_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/forgot_currentpassword_sendotp_model.dart';
import 'package:vivahbharath_app/model/forgot_currentpassword_verifyotp_model.dart';
import 'package:vivahbharath_app/services/provider_helper_class.dart';
import 'package:vivahbharath_app/services/shared_preference_helper.dart';

class ManageAccountProvider extends ProviderHelperClass with ChangeNotifier {

String? forgotCurrentPasswordSendOtpError;
ForgotCurrentpasswordSendotpModel? forgotCurrentPasswordSendOtpModel;
String? forgotCurrentPasswordVerifyOtpError;
ForgotCurrentpasswordVerifyotpModel? forgotCurrentpasswordVerifyotpModel;
String? changePasswordOtpError;
ChangePasswordOtpModel? changePasswordOtpModel;
GetDeleteReasonsModel? getDeleteReasonsModel;
AccountDeleteModel? accountDeleteModel;

    Future<bool> forgotCurrentPasswordSendOtp(String channel) async {
    forgotCurrentPasswordSendOtpError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      forgotCurrentPasswordSendOtpError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.forgotCurrentPasswordSendOtp(channel);
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is ForgotCurrentpasswordSendotpModel) {
        forgotCurrentPasswordSendOtpModel = result;
      } else if (result is ErrorResponseModel) {
        forgotCurrentPasswordSendOtpError = result.errorMessage ??
            'Could not send the forgot current password send otp. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in forgot current password send otp: $e');
      forgotCurrentPasswordSendOtpError =
          'Could not send forgot current password send otp. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }

  Future<bool> forgotcurrentPasswordVerifyOtp(String otp) async {
    forgotCurrentPasswordVerifyOtpError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(!network){
      forgotCurrentPasswordVerifyOtpError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try{
      final res = await serviceConfig.forgotCurrentPasswordverifyOtp(otp);
      final result = res.asValue?.value ?? res.asError?.error;
      if(result is ForgotCurrentpasswordVerifyotpModel){
        forgotCurrentpasswordVerifyotpModel = result;
      } else if (result is ErrorResponseModel){
        forgotCurrentPasswordVerifyOtpError = result.errorMessage ?? 'Could not verify the forgot current password verify otp. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in forgot current password verify otp : $e');
      forgotCurrentPasswordVerifyOtpError = 
          'Could not verify forgot current password verify otp. Please try again ';
      updateLoadState(LoaderState.error);
      return false;
    }
  }


  /// Token returned by verify-otp; used by [changePasswordOtp] in the
  /// forgot-current-password flow.
  String? get otpToken => forgotCurrentpasswordVerifyotpModel?.data?.otpToken;

  /// Clears the forgot-current-password state (on cancel / after success).
  void resetForgotFlow() {
    forgotCurrentPasswordSendOtpModel = null;
    forgotCurrentpasswordVerifyotpModel = null;
    forgotCurrentPasswordSendOtpError = null;
    forgotCurrentPasswordVerifyOtpError = null;
  }

  /// Pass [currentpassword] for a normal change, or [otptoken] after
  /// verifying the forgot-current-password OTP.
  Future<bool> changePasswordOtp({
    String? otptoken,
    required String password,
    required String passwordconfirmation,
    String? currentpassword,
  }) async {
    changePasswordOtpError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if(!network){
      changePasswordOtpError = "No internet connection";
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try{
      final res = await serviceConfig.changePasswordOpt(
        otptoken: otptoken,
        password: password,
        passwordconfirmation: passwordconfirmation,
        currentpassword: currentpassword,
      );
      final result = res.asValue?.value ?? res.asError?.error;
      if(result is ChangePasswordOtpModel){
        changePasswordOtpModel = result;
        if (res.isValue) resetForgotFlow();
      } else if (result is ErrorResponseModel){
        changePasswordOtpError = result.errorMessage ?? 'Could not change the password. Please try again';
      }
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in change password : $e');
      changePasswordOtpError = 
          'Could not change the password. Please try again ';
      updateLoadState(LoaderState.error);
      return false;
    }
  }



  Future<void> getDeleteReasons() async {
    final network = await CommonFunctions.checkInternetConnection();
    if(network) {
      try{
        var res = await serviceConfig.getDeleteReasons();
        if(res.isValue){
          getDeleteReasonsModel = res.asValue!.value;
          updateLoadState(LoaderState.loaded);
          notifyListeners();
        } else {
          updateLoadState(LoaderState.loaded);
        }
      } catch (e) {
        debugPrint('exception in get delete reasons: $e');
        updateLoadState(LoaderState.loaded);
      }
    }
  }

  String? accountDeleteError;

  /// [reason] is a [DeleteReason.key]. Pass [otherreason] when the chosen
  /// reason is "other" ([DeleteReason.isOther]). On success the session is
  /// cleared.
  Future<bool> accountDelete({
    required String password,
    required String reason,
    String? otherreason,
  }) async {
    accountDeleteError = null;
    updateLoadState(LoaderState.loading);
    final network = await CommonFunctions.checkInternetConnection();
    if (!network) {
      accountDeleteError = 'No internet connection';
      updateLoadState(LoaderState.networkErr);
      return false;
    }
    try {
      final res = await serviceConfig.accountDelete(
        password: password,
        reason: reason,
        otherreason: (otherreason?.trim().isNotEmpty ?? false)
            ? otherreason!.trim()
            : null,
      );
      final result = res.asValue?.value ?? res.asError?.error;
      if (result is AccountDeleteModel) {
        accountDeleteModel = result;
      } else if (result is ErrorResponseModel) {
        accountDeleteError = result.errorMessage ??
            'Could not delete the account. Please try again';
      }
      if (res.isValue) await SharedPreferenceHelper.logout();
      updateLoadState(res.isValue ? LoaderState.loaded : LoaderState.error);
      return res.isValue;
    } catch (e) {
      debugPrint('exception in account delete: $e');
      accountDeleteError = 'Could not delete the account. Please try again';
      updateLoadState(LoaderState.error);
      return false;
    }
  }


  @override
  void updateLoadState(LoaderState state) {
    loaderState = state;
    notifyListeners();
  }
}