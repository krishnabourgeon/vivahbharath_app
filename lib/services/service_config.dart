import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:async/async.dart';
import 'package:vivahbharath_app/model/account_delete_model.dart';
import 'package:vivahbharath_app/model/add_trust_badge_model.dart';
import 'package:vivahbharath_app/model/advanced_search_body.dart';
import 'package:vivahbharath_app/model/advanced_serach_model.dart';
import 'package:vivahbharath_app/model/all_matches_model.dart';
import 'package:vivahbharath_app/model/basic_info_model.dart';
import 'package:vivahbharath_app/model/basic_search_body.dart';
import 'package:vivahbharath_app/model/basic_search_model.dart';
import 'package:vivahbharath_app/model/blood_group.dart';
import 'package:vivahbharath_app/model/body_type.dart';
import 'package:vivahbharath_app/model/cast_model.dart';
import 'package:vivahbharath_app/model/change_password_otp_model.dart';
import 'package:vivahbharath_app/model/chat_model.dart';
import 'package:vivahbharath_app/model/choices_model.dart';
import 'package:vivahbharath_app/model/choose_subscription_model.dart';
import 'package:vivahbharath_app/model/current_subscription_model.dart';
import 'package:vivahbharath_app/model/community_location.dart';
import 'package:vivahbharath_app/model/contacts_viewed_by_me_model.dart';
import 'package:vivahbharath_app/model/contacts_viewed_you_model.dart';
import 'package:vivahbharath_app/model/countries_model.dart';
import 'package:vivahbharath_app/model/created_for_model.dart';
import 'package:vivahbharath_app/model/curriencies_model.dart';
import 'package:vivahbharath_app/model/dashboard_model.dart';
import 'package:vivahbharath_app/model/delete_reasons_model.dart';
import 'package:vivahbharath_app/model/delete_trust_badge_model.dart';
import 'package:vivahbharath_app/model/delete_withdraw_model.dart';
import 'package:vivahbharath_app/model/delete_withdraw_request_model.dart';
import 'package:vivahbharath_app/model/deleteforme_request_model.dart';
import 'package:vivahbharath_app/model/diets_model.dart';
import 'package:vivahbharath_app/model/district_model.dart';
import 'package:vivahbharath_app/model/dont_show_matches_model.dart';
import 'package:vivahbharath_app/model/dont_show_model.dart';
import 'package:vivahbharath_app/model/edit_profile_body.dart';
import 'package:vivahbharath_app/model/edit_profile_model.dart';
import 'package:vivahbharath_app/model/education_matches_model.dart';
import 'package:vivahbharath_app/model/education_model.dart';
import 'package:vivahbharath_app/model/email_send_code_model.dart';
import 'package:vivahbharath_app/model/email_verify_code_model.dart';
import 'package:vivahbharath_app/model/error_response_model.dart';
import 'package:vivahbharath_app/model/family_matches_model.dart';
import 'package:vivahbharath_app/model/family_model.dart';
import 'package:vivahbharath_app/model/family_statuses.dart';
import 'package:vivahbharath_app/model/family_type_model.dart';
import 'package:vivahbharath_app/model/family_values_model.dart';
import 'package:vivahbharath_app/model/forgot_currentpassword_sendotp_model.dart';
import 'package:vivahbharath_app/model/forgot_currentpassword_verifyotp_model.dart';
import 'package:vivahbharath_app/model/gender_model.dart';
import 'package:vivahbharath_app/model/get_my_profile_model.dart';
import 'package:vivahbharath_app/model/get_privacy_settings_model.dart';
import 'package:vivahbharath_app/model/get_subscriptionmodel.dart';
import 'package:vivahbharath_app/model/gotar_model.dart';
import 'package:vivahbharath_app/model/hobbies_model.dart';
import 'package:vivahbharath_app/model/hobby_info_model.dart';
import 'package:vivahbharath_app/model/horoscope_model.dart';
import 'package:vivahbharath_app/model/image_types_model.dart';
import 'package:vivahbharath_app/model/inbox_interest_model.dart';
import 'package:vivahbharath_app/model/inbox_request_model.dart';
import 'package:vivahbharath_app/model/income_model.dart';
// import 'package:vivahbharath_app/model/interest_received_all.dart';
// import 'package:vivahbharath_app/model/interest_recevied_model.dart';
//import 'package:vivahbharath_app/model/interest_send_model.dart';
import 'package:vivahbharath_app/model/job_industries_model.dart';
import 'package:vivahbharath_app/model/keyword_search_model.dart';
import 'package:vivahbharath_app/model/marital_statuses_model.dart';
import 'package:vivahbharath_app/model/mother_tongue.dart';
import 'package:vivahbharath_app/model/my_photos_model.dart';
import 'package:vivahbharath_app/model/new_matches_model.dart';
import 'package:vivahbharath_app/model/occupations_model.dart';
import 'package:vivahbharath_app/model/online_matches_model.dart';
import 'package:vivahbharath_app/model/personal_model.dart';
import 'package:vivahbharath_app/model/photos_model.dart';
import 'package:vivahbharath_app/model/privacy_settings_body.dart';
import 'package:vivahbharath_app/model/privacy_settings_model.dart';
import 'package:vivahbharath_app/model/profession_matches_model.dart';
import 'package:vivahbharath_app/model/professional_model.dart';
import 'package:vivahbharath_app/model/profile_id_search_model.dart';
import 'package:vivahbharath_app/model/religion_match_model.dart';
import 'package:vivahbharath_app/model/religions_model.dart';
import 'package:vivahbharath_app/model/request_model.dart';
import 'package:vivahbharath_app/model/residiential_model.dart';
import 'package:vivahbharath_app/model/respond_interest_model.dart';
import 'package:vivahbharath_app/model/respond_request_model.dart';
import 'package:vivahbharath_app/model/save_search_body.dart';
import 'package:vivahbharath_app/model/save_search_model.dart';
import 'package:vivahbharath_app/model/send_interest_model.dart';
import 'package:vivahbharath_app/model/send_request_model.dart';
import 'package:vivahbharath_app/model/shortlist_model.dart';
import 'package:vivahbharath_app/model/shortlisted_by_you_model.dart';
import 'package:vivahbharath_app/model/shortlisted_you_model.dart';
import 'package:vivahbharath_app/model/sign_in_model.dart';
import 'package:vivahbharath_app/model/sign_up_verify_otp_model.dart';
import 'package:vivahbharath_app/model/signin_verify_otp_model.dart';
import 'package:vivahbharath_app/model/signup_model.dart';
import 'package:vivahbharath_app/model/skin_type_model.dart';
import 'package:vivahbharath_app/model/stars_model.dart';
import 'package:vivahbharath_app/model/states_model.dart';
import 'package:vivahbharath_app/model/subcaste_model.dart';
import 'package:vivahbharath_app/model/value_slab_model.dart';
import 'package:vivahbharath_app/model/verification_status_model.dart';
import 'package:vivahbharath_app/model/view_trust_badge_model.dart';
import 'package:vivahbharath_app/model/viewed_by_me_model.dart';
import 'package:vivahbharath_app/model/viewed_me_model.dart';
import 'package:vivahbharath_app/model/withdraw_model.dart';
import 'package:vivahbharath_app/model/withdraw_request_model.dart';
import 'api_message.dart';
import 'app_exceptions.dart';
import 'base_client.dart';
import 'shared_preference_helper.dart';

class ServiceConfig {
  static String _extractErrorMessage(
    String? rawBody, {
    String fallback = 'Something went wrong',
  }) {
    if (rawBody != null && rawBody.trimLeft().startsWith('<')) {
      return 'Your session has expired. Please verify your mobile number again.';
    }
    try {
      final decoded = jsonDecode(rawBody ?? '{}');
      if (decoded is Map) {
        // Backend sends field errors as "error" or "errors", e.g.
        // {"error":{"mobile_number":["The mobile number has already been taken."]}}
        // and sometimes a plain string: {"error":"Invalid OTP"}.
        for (final key in const ['errors', 'error']) {
          final messages = _collectMessages(decoded[key]);
          if (messages.isNotEmpty) return messages.join('\n');
        }
        final message = decoded['message'];
        if (message is String && message.trim().isNotEmpty) return message;
      }
    } catch (_) {
      // Not JSON: show plain-text bodies as-is (short ones only).
      final text = rawBody?.trim() ?? '';
      if (text.isNotEmpty && text.length <= 200) return text;
    }
    return fallback;
  }

  // Flattens a Laravel-style error value (Map of field -> [messages], List or
  // String) into a list of messages.
  static List<String> _collectMessages(dynamic value) {
    if (value == null) return [];
    if (value is String) return value.trim().isEmpty ? [] : [value.trim()];
    if (value is List) return value.expand(_collectMessages).toList();
    if (value is Map) return value.values.expand(_collectMessages).toList();
    return [value.toString()];
  }

  Future<Result> getCreatedFor() async {
    Result res = await BaseClient.get('created-fors');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      CreatedForModel createdForModel = CreatedForModel.fromJson(response);
      return (createdForModel.createdFors != null &&
              createdForModel.createdFors.isNotEmpty)
          ? Result.value(createdForModel)
          : Result.error(createdForModel);
    }
  }

  Future<Result> getMotherTongue() async {
    Result res = await BaseClient.get('languages');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      MotherTongueModel motherTongueModel = MotherTongueModel.fromJson(
        response,
      );
      return (motherTongueModel.languages != null &&
              motherTongueModel.languages.isNotEmpty)
          ? Result.value(motherTongueModel)
          : Result.error(motherTongueModel);
    }
  }

  Future<Result> signUp(
    int createdforid,
    String name,
    int mothertongueid,
    String mobilenumber,
  ) async {
    try {
      Result res = await BaseClient.post(
        'signup',
        body: {
          'created_for_id': createdforid,
          'name': name,
          'mother_tongue_id': mothertongueid,
          'mobile_number': mobilenumber,
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );

        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('signup response $response');
        SignupModel signUpResponseModel = SignupModel.fromJson(response);
        return signUpResponseModel.error == null
            ? Result.value(signUpResponseModel)
            : Result.error(signUpResponseModel);
      }
    } on AppException catch (e) {
      debugPrint('signup validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(errorMessage: _extractErrorMessage(e.message)),
      );
    }
  }

  /// Returns an error Result carrying the API message when a verify-OTP
  /// response is a failure (e.g. `{status: false, message: Invalid OTP, data: null}`),
  /// so it is not parsed into a model that requires `data`.
  Result? _otpFailure(dynamic response) {
    if (response is Map &&
        (response['status'] == false || response['data'] is! Map)) {
      final msg = response['message']?.toString().trim();
      return Result.error(
        ErrorResponseModel(
          errorMessage: (msg == null || msg.isEmpty)
              ? 'Invalid OTP. Please try again'
              : msg,
        ),
      );
    }
    return null;
  }

  Future<Result> signupverifyOtp(String mobilenumber, int otp) async {
    try {
      Result res = await BaseClient.post(
        'signup/verify-otp',
        // API expects the number under "mobile" (422 "The mobile field is required" otherwise)
        body: {'mobile': mobilenumber, 'otp': otp},
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );

        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('verify otp response $response');
        final otpFailure = _otpFailure(response);
        if (otpFailure != null) return otpFailure;
        SignUpVerifyOtpModel signupverifyOtpModel = SignUpVerifyOtpModel.fromJson(response);
        if (signupverifyOtpModel.data.token.isNotEmpty) {
          await SharedPreferenceHelper.saveToken(signupverifyOtpModel.data.token);
        }
        return signupverifyOtpModel.data.token.isNotEmpty
            ? Result.value(signupverifyOtpModel)
            : Result.error(
                ErrorResponseModel(
                  errorMessage: 'Invalid OTP. Please try again',
                ),
              );
      }
    } on AppException catch (e) {
      debugPrint('verify otp validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Invalid OTP. Please try again',
          ),
        ),
      );
    }
  }



    Future<Result> signinverifyOtp(String mobilenumber, int otp) async {
    try {
      Result res = await BaseClient.post(
        'verify-otp',
        // API expects the number under "mobile" (422 "The mobile field is required" otherwise)
        body: {'mobile': mobilenumber, 'otp': otp},
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );

        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('Sign in verify otp response $response');
        final otpFailure = _otpFailure(response);
        if (otpFailure != null) return otpFailure;
        SignInVerifyOtpModel signinverifyOtpModel = SignInVerifyOtpModel.fromJson(response);
        if (signinverifyOtpModel.data.token.isNotEmpty) {
          await SharedPreferenceHelper.saveToken(signinverifyOtpModel.data.token);
        }
        return signinverifyOtpModel.data.token.isNotEmpty
            ? Result.value(signinverifyOtpModel)
            : Result.error(
                ErrorResponseModel(
                  errorMessage: 'Invalid OTP. Please try again',
                ),
              );
      }
    } on AppException catch (e) {
      debugPrint('verify otp validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Invalid OTP. Please try again',
          ),
        ),
      );
    }
  }




  Future<Result> getGenders() async {
    Result res = await BaseClient.get('genders');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      GenderModel genderModel = GenderModel.fromJson(response);
      return (genderModel.genders != null && genderModel.genders.isNotEmpty)
          ? Result.value(genderModel)
          : Result.error(genderModel);
    }
  }

  Future<Result> basicInfo(
    String email,
    String password,
    String passwordconfirmation,
    String dob,
    int genderid,
  ) async {
    try {
      Result res = await BaseClient.post(
        'basic-info',
        body: {
          'email': email,
          'password': password,
          'password_confirmation': passwordconfirmation,
          'dob': dob,
          'gender_id': genderid,
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('basic info response $response');
        BasicInfoModel basicInfoModel = BasicInfoModel.fromJson(response);
        return Result.value(basicInfoModel);
      }
    } on AppException catch (e) {
      debugPrint('basic info validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> getReligion() async {
    Result res = await BaseClient.get('religions');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ReligionsModel religionModel = ReligionsModel.fromJson(response);
      return (religionModel.religions != null &&
              religionModel.religions.isNotEmpty)
          ? Result.value(religionModel)
          : Result.error(religionModel);
    }
  }

  Future<Result> getCast(int religionid) async {
    Result res = await BaseClient.get('castes/$religionid');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      CastModel castesModel = CastModel.fromJson(response);
      return (castesModel.castes != null && castesModel.castes.isNotEmpty)
          ? Result.value(castesModel)
          : Result.error(castesModel);
    }
  }

  Future<Result> getSubCast(int castid) async {
    Result res = await BaseClient.get('sub-castes/$castid');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      SubcastesModel subCastModel = SubcastesModel.fromJson(response);
      return (subCastModel.subCastes != null &&
              subCastModel.subCastes.isNotEmpty)
          ? Result.value(subCastModel)
          : Result.error(subCastModel);
    }
  }

  Future<Result> getGotra() async {
    Result res = await BaseClient.get('gotras');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      GotrasModel gotraModel = GotrasModel.fromJson(response);
      debugPrint("gotra model : $response");
      return (gotraModel.gotras != null && gotraModel.gotras.isNotEmpty)
          ? Result.value(gotraModel)
          : Result.error(gotraModel);
    }
  }

  Future<Result> getCountries() async {
    Result res = await BaseClient.get('countries');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      CountriesModel countriesModel = CountriesModel.fromJson(response);
      return (countriesModel.countries != null &&
              countriesModel.countries.isNotEmpty)
          ? Result.value(countriesModel)
          : Result.error(countriesModel);
    }
  }

  Future<Result> getStates(int countryid) async {
    Result res = await BaseClient.get('states/$countryid');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      StatesModel statesModel = StatesModel.fromJson(response);
      return (statesModel.states != null && statesModel.states.isNotEmpty)
          ? Result.value(statesModel)
          : Result.error(statesModel);
    }
  }

  Future<Result> getDistricts(int stateid) async {
    Result res = await BaseClient.get('districts/$stateid');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      DistrictModel districtsModel = DistrictModel.fromJson(response);
      return (districtsModel.districts != null &&
              districtsModel.districts.isNotEmpty)
          ? Result.value(districtsModel)
          : Result.error(districtsModel);
    }
  }

  Future<Result> communityandLocation(
    int nativecountryid,
    int nativestateid,
    int nativedistrictid,
    String nativedescription,
    int permanentcountryid,
    int permanentstateid,
    int permanentdistrictid,
    String permanentaddress,
    String permanentpincode,
    int currentcountryid,
    int currentstateid,
    int currentdistrictid,
    String currentaddress,
    String currentpincode,
    int religionid,
    int casteid,
    int subcasteid,
    int gotraid,
    String castematch,
  ) async {
    try {
      Result res = await BaseClient.post(
        'community-location',
        body: {
          'native_country_id': nativecountryid,
          'native_state_id': nativestateid,
          "native_district_id": nativedistrictid,
          "native_description": nativedescription,
          "permanent_country_id": permanentcountryid,
          "permanent_state_id": permanentstateid,
          "permanent_district_id": permanentdistrictid,
          "permanent_address": permanentaddress,
          "permanent_pincode": permanentpincode,
          "current_country_id": currentcountryid,
          "current_state_id": currentstateid,
          "current_district_id": currentdistrictid,
          "current_address": currentaddress,
          "current_pincode": currentpincode,
          "religion_id": religionid,
          "caste_id": casteid,
          "sub_caste_id": subcasteid,
          "gotra_id": gotraid,
          "caste_match": castematch,
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('community and location response $response');
        CommunityLocationModel communityAndLocationModel =
            CommunityLocationModel.fromJson(response);
        return Result.value(communityAndLocationModel);
      }
    } on AppException catch (e) {
      debugPrint('community and location validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> getEducation() async {
    Result res = await BaseClient.get('educations');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      EducationModel educationModel = EducationModel.fromJson(response);
      return (educationModel.educations != null &&
              educationModel.educations.isNotEmpty)
          ? Result.value(educationModel)
          : Result.error(educationModel);
    }
  }

  Future<Result> getEmployementType() async {
    Result res = await BaseClient.get('job-industries');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      JobIndustriesModel jobIndustriesModel = JobIndustriesModel.fromJson(
        response,
      );
      return (jobIndustriesModel.jobIndustries != null &&
              jobIndustriesModel.jobIndustries.isNotEmpty)
          ? Result.value(jobIndustriesModel)
          : Result.error(jobIndustriesModel);
    }
  }

  Future<Result> getOccupation() async {
    Result res = await BaseClient.get('occupations');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      OccupationsModel occupationsModel = OccupationsModel.fromJson(response);
      return (occupationsModel.occupations != null &&
              occupationsModel.occupations.isNotEmpty)
          ? Result.value(occupationsModel)
          : Result.error(occupationsModel);
    }
  }

  Future<Result> getResidentialStatus() async {
    Result res = await BaseClient.get('residential-statuses');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ResidentialModel residentialModel = ResidentialModel.fromJson(response);
      return (residentialModel.residentialStatuses != null &&
              residentialModel.residentialStatuses.isNotEmpty)
          ? Result.value(residentialModel)
          : Result.error(residentialModel);
    }
  }

  Future<Result> getCurrencies() async {
    Result res = await BaseClient.get('currencies');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      CurrenciesModel currenciesModel = CurrenciesModel.fromJson(response);
      return (currenciesModel.currencies != null &&
              currenciesModel.currencies.isNotEmpty)
          ? Result.value(currenciesModel)
          : Result.error(currenciesModel);
    }
  }

  Future<Result> getIncome(int currencyid) async {
    Result res = await BaseClient.get('incomes/$currencyid');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      IncomeModel incomeModel = IncomeModel.fromJson(response);
      return (incomeModel.incomes != null)
          ? Result.value(incomeModel)
          : Result.error(incomeModel);
    }
  }

  Future<Result> professionalDetails(
    int highesteducationid,
    String educationdesc,
    int jobindustryid,
    int occupationid,
    int workingcountryid,
    int workingstateid,
    int workingdistrictid,
    int residentialstatusid,
    int currencyid,
    int incomeslabid,
    List<int> languages,
  ) async {
    try {
      Result res = await BaseClient.post(
        'professional-info',
        body: {
          "highest_education_id": highesteducationid,
          "education_desc": educationdesc,
          "job_industry_id": jobindustryid,
          "occupation_id": occupationid,
          "working_country_id": workingcountryid,
          "working_state_id": workingstateid,
          "working_district_id": workingdistrictid,
          "residential_status_id": residentialstatusid,
          "currency_id": currencyid,
          "income_slab_id": incomeslabid,
          "languages": languages,
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('Professional info response $response');
        ProfessionalModel professionalModel = ProfessionalModel.fromJson(
          response,
        );
        return Result.value(professionalModel);
      }
    } on AppException catch (e) {
      debugPrint('Professional info validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> getMatrialStatues() async {
    Result res = await BaseClient.get('marital-statuses');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      MaritalStatusesModel maritalStatusesModel = MaritalStatusesModel.fromJson(
        response,
      );
      return (maritalStatusesModel.maritalStatuses != null &&
              maritalStatusesModel.maritalStatuses.isNotEmpty)
          ? Result.value(maritalStatusesModel)
          : Result.error(maritalStatusesModel);
    }
  }

  Future<Result> getSkinColor() async {
    Result res = await BaseClient.get('skin-types');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      SkinTypeModel skinTypeModel = SkinTypeModel.fromJson(response);
      return (skinTypeModel.skinTypes != null &&
              skinTypeModel.skinTypes.isNotEmpty)
          ? Result.value(skinTypeModel)
          : Result.error(skinTypeModel);
    }
  }

  Future<Result> getBodyType() async {
    Result res = await BaseClient.get('body-types');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      BodyTypesModel bodyTypeModel = BodyTypesModel.fromJson(response);
      return (bodyTypeModel.bodyTypes != null &&
              bodyTypeModel.bodyTypes.isNotEmpty)
          ? Result.value(bodyTypeModel)
          : Result.error(bodyTypeModel);
    }
  }

  Future<Result> getBloodGroup() async {
    Result res = await BaseClient.get('blood-groups');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      BloodGroupModel bloodGroupModel = BloodGroupModel.fromJson(response);
      return (bloodGroupModel.bloodGroups != null &&
              bloodGroupModel.bloodGroups.isNotEmpty)
          ? Result.value(bloodGroupModel)
          : Result.error(bloodGroupModel);
    }
  }

  Future<Result> getDiets() async {
    Result res = await BaseClient.get('diets');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      DietsModel dietsModel = DietsModel.fromJson(response);
      return (dietsModel.diets != null && dietsModel.diets.isNotEmpty)
          ? Result.value(dietsModel)
          : Result.error(dietsModel);
    }
  }

  Future<Result> getChoices() async {
    Result res = await BaseClient.get('choices');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ChoicesModel choicesModel = ChoicesModel.fromJson(response);
      return (choicesModel.choices != null && choicesModel.choices.isNotEmpty)
          ? Result.value(choicesModel)
          : Result.error(choicesModel);
    }
  }

  Future<Result> getValueslabs() async {
    Result res = await BaseClient.get('value-slabs');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ValueSlabModel valueSlabsModel = ValueSlabModel.fromJson(response);
      return (valueSlabsModel.valueSlabs != null &&
              valueSlabsModel.valueSlabs.isNotEmpty)
          ? Result.value(valueSlabsModel)
          : Result.error(valueSlabsModel);
    }
  }

  Future<Result> personalDetails(
    int maritalstatusid,
    int childcount,
    int height,
    int weight,
    int skintypeid,
    int bodytypeid,
    int bloodgroupid,
    int disabilitystatus,
    String disabilitydesc,
    int majorsurgery,
    int dietid,
    int drinkinghabitid,
    int smokinghabitid,
    int havepet,
  ) async {
    try {
      Result res = await BaseClient.post(
        'personal-info',
        body: {
          "marital_status_id": maritalstatusid,
          "child_count": childcount,
          "height": height,
          "weight": weight,
          "skin_type_id": skintypeid,
          "body_type_id": bodytypeid,
          "blood_group_id": bloodgroupid,
          "disability_status": disabilitystatus,
          "disability_desc": disabilitydesc,
          "major_surgery": majorsurgery,
          "diet_id": dietid,
          "drinking_habit_id": drinkinghabitid,
          "smoking_habit_id": smokinghabitid,
          "have_pet": havepet,
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('Personal info response $response');
        PersonalModel personalModel = PersonalModel.fromJson(response);
        return Result.value(personalModel);
      }
    } on AppException catch (e) {
      debugPrint('Personal info validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> getFamilyStatus() async {
    Result res = await BaseClient.get('family-statuses');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      FamilyStatusesModel familyStatusesModel = FamilyStatusesModel.fromJson(
        response,
      );
      return (familyStatusesModel.familyStatuses != null &&
              familyStatusesModel.familyStatuses.isNotEmpty)
          ? Result.value(familyStatusesModel)
          : Result.error(familyStatusesModel);
    }
  }

  Future<Result> getFamilyType() async {
    Result res = await BaseClient.get('family-types');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      FamilyTypeModel familyTypesModel = FamilyTypeModel.fromJson(response);
      return (familyTypesModel.familyTypes != null &&
              familyTypesModel.familyTypes.isNotEmpty)
          ? Result.value(familyTypesModel)
          : Result.error(familyTypesModel);
    }
  }

  Future<Result> getFamilyValue() async {
    Result res = await BaseClient.get('family-values');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      FamilyValuesModel familyValuesModel = FamilyValuesModel.fromJson(
        response,
      );
      return (familyValuesModel.familyValues != null &&
              familyValuesModel.familyValues.isNotEmpty)
          ? Result.value(familyValuesModel)
          : Result.error(familyValuesModel);
    }
  }

  Future<Result> familyInfo(
    int familytypeid,
    int familystatusid,
    int familyvalueid,
    int memberscount,
    int brothercount,
    int sistercount,
    int brothermarriedcount,
    int sistermarriedcount,
    int fatherjobid,
    int motherjobid,
    int familypropertyvalueid,
    String mobile2,
    int mobile2whatsapp, // 1 = WhatsApp enabled, 0 = not
  ) async {
    try {
      Result res = await BaseClient.post(
        'family-info',
        body: {
          "family_type_id": familytypeid,
          "family_status_id": familystatusid,
          "family_value_id": familyvalueid,
          "members_count": memberscount,
          "brother_count": brothercount,
          "sister_count": sistercount,
          "brother_married_count": brothermarriedcount,
          "sister_married_count": sistermarriedcount,
          "father_job_id": fatherjobid,
          "mother_job_id": motherjobid,
          "family_property_value_id": familypropertyvalueid,
          "mobile_2": mobile2,
          "mobile_2_whatsapp": mobile2whatsapp
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('family info response $response');
        FamilyModel familyModel = FamilyModel.fromJson(response);
        return Result.value(familyModel);
      }
    } on AppException catch (e) {
      debugPrint('family info validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> gethobbies() async {
    Result res = await BaseClient.get('hobbies');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      HobbiesModel hobbiesModel = HobbiesModel.fromJson(response);
      return (hobbiesModel.hobbies != null && hobbiesModel.hobbies.isNotEmpty)
          ? Result.value(hobbiesModel)
          : Result.error(hobbiesModel);
    }
  }

  Future<Result> hobbyInfo(List<int> hobbies, String otherHobbies) async {
    try {
      Result res = await BaseClient.post(
        'hobby-info',
        body: {"hobbies": hobbies, "other_hobbies": otherHobbies},
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('hobby info response $response');
        HobbyInfoModel hobbyInfoModel = HobbyInfoModel.fromJson(response);
        return Result.value(hobbyInfoModel);
      }
    } on AppException catch (e) {
      debugPrint('hobby info validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> getStars() async {
    Result res = await BaseClient.get('stars');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      StarsModel starsModel = StarsModel.fromJson(response);
      return (starsModel.stars != null && starsModel.stars.isNotEmpty)
          ? Result.value(starsModel)
          : Result.error(starsModel);
    }
  }

  Future<Result> horoscopeInfo(
    String dobhoroscope,
    String birthtime,
    String birthtimeperiod,
    String birthplace,
    int? starid,
    int issudhajathakam,
    int isdoshajathakam,
    int show,
    int matchtypeid,
    int starmatch,
    String doshatype,
  ) async {
    try {
      Result res = await BaseClient.post(
        'horoscope-info',
        body: {
          "dob_horoscope": dobhoroscope,
          "birth_time": birthtime,
          "birth_time_period": birthtimeperiod,
          "birth_place": birthplace,
          // Only send star_id when a star is chosen; 0 fails "exists" validation.
          if (starid != null) "star_id": starid,
          "is_sudha_jathakam": issudhajathakam,
          "is_dosha_jathakam": isdoshajathakam,
          "show": show,
          "star_match": starmatch,
          "match_type_id": matchtypeid,
          "dosha_type": doshatype,
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('horoscope info response $response');
        HoroscopeModel horoscopeModel = HoroscopeModel.fromJson(response);
        return Result.value(horoscopeModel);
      }
    } on AppException catch (e) {
      debugPrint('horoscope info validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  /// login_type 1 = OTP (server sends an OTP, verify via `verify-otp`),
  /// login_type 2 = password (server returns the token directly).
  Future<Result> signIn(String mobile, int loginType, {String? password}) async {
    try {
      Result res = await BaseClient.post(
        'signin',
        body: {
          // API expects "mobile" (422 "The mobile field is required" otherwise)
          "mobile": mobile,
          "login_type": loginType,
          if (loginType == LoginType.password) "password": password ?? '',
        },
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('SingIn response $response');
        SignInModel signInModel = SignInModel.fromJson(response);
        if (signInModel.status == false) {
          return Result.error(
            ErrorResponseModel(
              errorMessage:
                  signInModel.message ?? 'Login failed. Please try again',
            ),
          );
        }
        // password login returns the token straight away
        final token = signInModel.data?.token;
        if (token != null && token.isNotEmpty) {
          await SharedPreferenceHelper.saveToken(token);
        }
        return Result.value(signInModel);
      }
    } on AppException catch (e) {
      debugPrint('SingIn validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }




  // Endpoint name is a guess (no catalog endpoint was ever wired to the
  // pre-existing but unused ImageTypesModel) — confirm against the real API
  // if this 404s, and swap the string below.
  Future<Result> getImageTypes() async {
    Result res = await BaseClient.get('image-types');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      debugPrint('photos type response $response');
      ImageTypesModel imageTypesModel = ImageTypesModel.fromJson(response);
      return (imageTypesModel.imageTypes.isNotEmpty)
          ? Result.value(imageTypesModel)
          : Result.error(imageTypesModel);
    }
  }

  Future<Result> uploadPhotos(
    Map<String, String> fields,
    Map<String, File> files,
  ) async {
    try {
      Result res = await BaseClient.postMultipart(
        'photos',
        fields: fields,
        files: files,
      );
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('photos upload response $response');
        PhotosModel photosModel = PhotosModel.fromJson(response);
        return Result.value(photosModel);
      }
    } on AppException catch (e) {
      debugPrint('photos upload validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> getSubscription() async {
    Result res = await BaseClient.get('subscriptions');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      SubscriptionModel getSubscription = SubscriptionModel.fromJson(
        response,
      );
      debugPrint('Subscription response $response');
      return Result.value(getSubscription);
    }
  }

  Future<Result> chooseSubscription(int subscriptionId, String promocode) async {
    try {
      Result res = await BaseClient.post('subscription/choose', body: {
        'subscription_id': subscriptionId,
        'promocode': promocode,
      });
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        debugPrint('chooseSubscription response $response');
        ChooseSubscriptionModel chooseSubscriptionModel = ChooseSubscriptionModel.fromJson(response);
        return Result.value(chooseSubscriptionModel);
      }
    } on AppException catch (e) {
      debugPrint('chooseSubscription validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

  Future<Result> basicsearch(BasicSearchBody body) async {
    try {
      Result res = await BaseClient.post('search/basic', body: body.toJson());
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        BasicSearchModel basicsearchModel = BasicSearchModel.fromJson(response);
        debugPrint("basic search $response");
        return Result.value(basicsearchModel);
      }
    } on AppException catch (e) {
      debugPrint('search validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }


  Future<Result> advancedSearch(AdvancedSearchBody body) async {
    try{
      Result res = await BaseClient.post('search/advanced',body: body.toJson());
      if(res.isError){
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      }else{
        var response = res.asValue!.value;
        AdvancedSearchModel advancedSearchModel = AdvancedSearchModel.fromJson(response);
        return Result.value(advancedSearchModel);
      }
    }on AppException catch(e){
      debugPrint('advancedSearch validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }

 
  /// GET `search/profile/{profileId}`: members whose profile ID matches.
  Future<Result> profileidSearch(String profileId) async {
    final id = profileId.trim().toUpperCase();
    final notFound = 'No profile found with ID $id';
    try{
      Result res = await BaseClient.get('search/profile/${Uri.encodeComponent(id)}');
      if(res.isError){
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      }else{
        var response = res.asValue!.value;
        if (response is! Map) {
          return Result.error(ErrorResponseModel(errorMessage: notFound));
        }
        final body = Map<String, dynamic>.from(response);
        // 401 / 403 come back as values with `success: false`.
        if (body['success'] == false) {
          final msg = body['message'];
          return Result.error(ErrorResponseModel(
            errorMessage: msg is String && msg.trim().isNotEmpty ? msg : notFound,
          ));
        }
        ProfileIdSearchModel profileIdSearchModel = ProfileIdSearchModel.fromJson(body);
        return Result.value(profileIdSearchModel);
      }
    }on AppException catch(e){
      debugPrint('profileidSearch validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(e.message, fallback: notFound),
        ),
      );
    }
  }



  Future<Result> keywordSearch(String keyword) async {
    Result res = await BaseClient.post('search-keyword',body: {
      "keyword" : keyword
    });
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: "OOps...!, Something went wrong"
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      KeywordSearchModel keywordSearchModel = KeywordSearchModel.fromJson(response);
      debugPrint("Keyword search : $response");
      return Result.value(keywordSearchModel);
    }
  }
  
 
  Future<Result> getDashboard() async {
    Result res = await BaseClient.get('home');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      DashboardModel dashboardModel = DashboardModel.fromJson(response);
      debugPrint("DashBoard model : $response");
      return Result.value(dashboardModel);
    }
  }

  Future<Result> getChat() async {
    Result res = await BaseClient.get('chats');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ChatModel chatModel = ChatModel.fromJson(response);
      return Result.value(chatModel);
    }
  }

  Future<Result> getAllMatches() async {
    Result res = await BaseClient.get('matches');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      AllMatchesModel allMatchesModel = AllMatchesModel.fromJson(response);
      return Result.value(allMatchesModel);
    }
  }

  Future<Result> getNewMatches() async {
    Result res = await BaseClient.get('matches/new');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      NewMatchesModel newMatchesModel = NewMatchesModel.fromJson(response);
      return Result.value(newMatchesModel);
    }
  }

  Future<Result> getViewedMeMatches() async {
    Result res = await BaseClient.get('matches/viewed-me');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ViewedMeMatchesModel viewedMeModel = ViewedMeMatchesModel.fromJson(response);
      return Result.value(viewedMeModel);
    }
  }

  Future<Result> getViewedByMe() async {
    Result res = await BaseClient.get('matches/viewed-by-me');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ViewedByMeModel viewedByMeModel = ViewedByMeModel.fromJson(response);
      return Result.value(viewedByMeModel);
    }
  }


  Future<Result> getShortlistedByYouMatches() async {
    Result res = await BaseClient.get('matches/shortlisted-by-you');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ShortlistedByYouMatchesModel shortlistedByYouModel = ShortlistedByYouMatchesModel.fromJson(response);
      return Result.value(shortlistedByYouModel);
    }
  }

  Future<Result> getShortlistedYouMatches() async {
    Result res = await BaseClient.get('matches/shortlisted-you');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ShortlistedYouMatchesModel shortlistedYouModel = ShortlistedYouMatchesModel.fromJson(response);
      return Result.value(shortlistedYouModel);
    }
  }

  Future<Result> requestSend(String requesttype,int receiverid) async{
    const fallback = 'OOps...!, Something went wrong';
    final dynamic res;
    try {
      res = await BaseClient.post('requests/send',body: {
        "receiver_id" : receiverid,
        "request_type": requesttype
      });
    } on AppException catch (e) {
      // 4xx / 5xx: show the backend's message (e.g. a plan limit).
      return Result.error(
          ErrorResponseModel(errorMessage: apiMessageOf(e) ?? fallback));
    }
    if (res is! Result || res.isError) {
      return Result.error(ErrorResponseModel(errorMessage: fallback));
    }
    var response = res.asValue!.value;
    final failed = failedResult(response, fallback);
    if (failed != null) return failed;
    SendRequestModel sendrequestModel = SendRequestModel.fromJson(response);
    return Result.value(sendrequestModel);
  }



  Future<Result> respondRequest(String requestid, String status) async {
    Result res = await BaseClient.post('inbox/requests/$requestid/respond',body: {
      "status" : status
    });
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      RespondRequestModel respondRequestModel = RespondRequestModel.fromJson(response);
      return Result.value(respondRequestModel);
    }
  }



  Future<Result> withdrawRequest(String requestid) async {
    Result res = await BaseClient.post('inbox/requests/$requestid/withdraw',);
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      WithdrawRequestModel withdrawRequestModel = WithdrawRequestModel.fromJson(response);
      return Result.value(withdrawRequestModel);
    }
  } 



  Future<Result> getRequest(String direction, String status, String type) async {
    Result res = await BaseClient.get('inbox/requests?direction=$direction&status=$status&type=$type');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(errorMessage:'OOps...!, Something went wrong');
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      InboxRequestModel getRequestModel = InboxRequestModel.fromJson(response);
      return Result.value(getRequestModel);
    }
  }

  
  Future<Result> deleteForMe(String requestid, int receiverid, String requestType ) async {
    Result res = await BaseClient.delete('inbox/requests/$requestid',body: {
      "receiver_id" : receiverid,
      "request_type" : requestType
    });
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: "OOps...!, Something went wrong"
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      DeleteformeRequestModel deleteformeRequestModel = DeleteformeRequestModel.fromJson(response);
      return Result.value(deleteformeRequestModel);
    }
  }


  Future<Result> deleteWithdrawRequest(String withdrawid, int receiverid, String requestType ) async {
    Result res = await BaseClient.delete('inbox/requests/withdrawn/$withdrawid',body: {
      "receiver_id" : receiverid,
      "request_type" : requestType
    });
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: "OOps...!, Something went wrong"
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      DeleteWithdrawRequestModel deleteWithdrawRequestModel = DeleteWithdrawRequestModel.fromJson(response);
      return Result.value(deleteWithdrawRequestModel);
    }
  }



    Future<Result> currentSubscription() async {
      Result res = await BaseClient.get("subscription/current");
      if(res.isError){
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: "OOps...!, Something went wrong"
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        CurrentSubscriptionModel currentSubscriptionModel =
            CurrentSubscriptionModel.fromJson(response);
        return Result.value(currentSubscriptionModel);
      }
    }



  



  /// Toggles the shortlist for member [id]: shortlists them if they aren't,
  /// removes them if they are. Returns a [ShortListModel] with the new state.
  Future<Result> shorlist(int id) async {
    const fallback = 'OOps...!, Something went wrong';
    final dynamic res;
    try {
      res = await BaseClient.post('matches/$id/shortlist');
    } on AppException catch (e) {
      // 4xx / 5xx: show the backend's message (e.g. a plan limit).
      return Result.error(
          ErrorResponseModel(errorMessage: apiMessageOf(e) ?? fallback));
    }
    // BaseClient returns null when there's no internet connection.
    if (res is! Result || res.isError) {
      return Result.error(ErrorResponseModel(errorMessage: fallback));
    }
    var response = res.asValue!.value;
    final failed = failedResult(response, fallback);
    if (failed != null) return failed;
    ShortListModel shortListModel = ShortListModel.fromJson(response);
    return Result.value(shortListModel);
  }


  Future<Result> contactsViewedByMe() async {
    Result res = await BaseClient.get('inbox/contacts');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ContactsViewedByMeModel contactsViewedByMeModel = ContactsViewedByMeModel.fromJson(response);
      return Result.value(contactsViewedByMeModel);
    }
  }


  Future<Result> contactsViewedByYou() async {
    Result res = await BaseClient.get('inbox/contacts/viewed-you');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ContactsViewedYouModel contactsViewedYouModel = ContactsViewedYouModel.fromJson(response);
      return Result.value(contactsViewedYouModel);
    }
  }


    Future<Result> privacySettings(PrivacySettingsBody body) async {
    try {
      Result res = await BaseClient.post('privacy-settings', body: body.toJson());
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        PrivacySettingsModel privacySettingsModel = PrivacySettingsModel.fromJson(response);
        debugPrint('privacy settings response $response');
        return Result.value(privacySettingsModel);
      }
    } on AppException catch (e) {
      debugPrint('privacy settings error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }


  Future<Result> getPrivacySettings() async {
    try {
      Result res = await BaseClient.get('privacy-settings');
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        GetPrivacySettingsModel getPrivacySettingsModel =
            GetPrivacySettingsModel.fromJson(response);
        return Result.value(getPrivacySettingsModel);
      }
    } on AppException catch (e) {
      debugPrint('get privacy settings error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }


  Future<Result> getMyProfile() async {
    Result res = await BaseClient.get('my-profile');
    if(res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      GetMyProfileModel getMyProfileModel = GetMyProfileModel.fromJson(response);
      return Result.value(getMyProfileModel);
    }
  }

    Future<Result> onlineMatches() async {
    Result res = await BaseClient.get('matches/online');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      OnlineMatchesModel onlineMatchesModel = OnlineMatchesModel.fromJson(response);
      return Result.value(onlineMatchesModel);
    }
  }



  Future<Result> editProfile(EditProfileBody body) async {
    try {
      Result res = await BaseClient.post('edit-profile', body: body.toJson());
      if (res.isError) {
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      } else {
        var response = res.asValue!.value;
        EditProfileModel editProfileModel = EditProfileModel.fromJson(response);
        debugPrint('edit profile response $response');
        return Result.value(editProfileModel);
      }
    } on AppException catch (e) {
      debugPrint('edit profile error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }
  }


  Future<Result> professionMatches() async {
    Result res = await BaseClient.get('matches/profession');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      ProfessionMatchesModel professionMatchesModel = ProfessionMatchesModel.fromJson(response);
      return Result.value(professionMatchesModel);
    }
  }


  Future<Result> educationMatches() async {
    Result res = await BaseClient.get('matches/education');
    if (res.isError) {
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      EducationMatchesModel educationMatchesModel = EducationMatchesModel.fromJson(response);
      return Result.value(educationMatchesModel);
    }
  }  

  Future<Result> familyMatches() async{
    Result res = await BaseClient.get('matches/family');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      FamilyMatchesModel familyMatchesModel = FamilyMatchesModel.fromJson(response);
      return Result.value(familyMatchesModel);
    }
  }

  Future<Result> religionMatches() async{
    Result res = await BaseClient.get('matches/religion');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      ReligionMatchesModel religionMatchesModel = ReligionMatchesModel.fromJson(response);
      return Result.value(religionMatchesModel);
    }
  }


  Future<Result> dontshowMatches() async {
    Result res = await BaseClient.get('matches/hidden');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      DontShowMatchesModel dontshowMatchesModel = DontShowMatchesModel.fromJson(response);
      return Result.value(dontshowMatchesModel);
    }
  }


  /// `GET inbox/interests?direction=received|sent&status=all|pending|accepted|declined|withdrawn&page=N`
  Future<Result> inboxInterest(String direction, String status,
      {int page = 1}) async {
    final res = await BaseClient.get('inbox/interests', map: {
      'direction': direction,
      'status': status,
      'page': '$page',
    });
    if (res is! Result || res.isError || res.asValue!.value is! Map) {
      return Result.error(ErrorResponseModel(
        errorMessage: 'Could not load interests. Please try again',
      ));
    }
    final json = Map<String, dynamic>.from(res.asValue!.value as Map);
    if (json['success'] == false) {
      return Result.error(ErrorResponseModel(
        errorMessage: json['message']?.toString() ?? 'Could not load interests',
      ));
    }
    return Result.value(InboxInterestModel.fromJson(json));
  }


  Future<Result> _interestAction(String path, {Map<String, dynamic>? body}) async {
    final res = await BaseClient.post(path, body: body);
    if (res is! Result || res.isError) {
      return Result.error(ErrorResponseModel(
        errorMessage: 'Something went wrong. Please try again',
      ));
    }
    final value = res.asValue!.value;
    final json = value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
    final model = RespondInterestModel.fromJson(json);
    if (json['success'] == false) {
      return Result.error(ErrorResponseModel(
        errorMessage: model.message ?? 'Something went wrong. Please try again',
      ));
    }
    return Result.value(model);
  }


  Future<Result> sendInterest(int receiverid) async {
    const fallback = 'OOps...!, Something went wrong';
    final dynamic res;
    try {
      res = await BaseClient.post('interests',body: {
        'receiver_id' : receiverid
      });
    } on AppException catch (e) {
      // 4xx / 5xx: show the backend's message (e.g. interest limit reached).
      return Result.error(
          ErrorResponseModel(errorMessage: apiMessageOf(e) ?? fallback));
    }
    if (res is! Result || res.isError) {
      return Result.error(ErrorResponseModel(errorMessage: fallback));
    }
    var response = res.asValue!.value;
    final failed = failedResult(response, fallback);
    if (failed != null) return failed;
    SendInterestModel sendInterestModel = SendInterestModel.fromJson(response);
    return Result.value(sendInterestModel);
  }

  Future<Result> respondInterest(String status, String userid) async {
    Result res = await BaseClient.post('inbox/interests/$userid/respond',body: {
      'status' : status
    });
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      SendInterestModel sendInterestModel = SendInterestModel.fromJson(response);
      return Result.value(sendInterestModel);
    }
  }

  Future<Result> withdraw(String withdraw) async {
    Result res = await BaseClient.post('inbox/interests/$withdraw/withdraw');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      WithdrawModel withdrawModel = WithdrawModel.fromJson(response);
      return Result.value(withdrawModel);
    }
  }


  Future<Result> deleteWithdraw(String withdrawid) async {
    Result res = await BaseClient.delete('inbox/interests/withdrawn/$withdrawid');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: "OOps...!, Something went wrong"
      );
      return Result.error(errorResponseModel);
    } else {
      var response = res.asValue!.value;
      DeleteWithdrawModel deleteWithdrawModel = DeleteWithdrawModel.fromJson(response);
      return Result.value(deleteWithdrawModel);
    }
  }


  Future<Result> forgotCurrentPasswordSendOtp(String channel) async {
    try {
      final res = await BaseClient.post('account/password/send-otp', body: {
        "channel": channel,
      });
      if (res is! Result) return _noInternet();
      if (res.isError) {
        return Result.error(ErrorResponseModel(
            errorMessage: 'OOps...!, Something went wrong'));
      }
      var response = res.asValue!.value;
      debugPrint('forgot current password send otp response: $response');
      final model = ForgotCurrentpasswordSendotpModel.fromJson(response);
      // 401/403 replies arrive as values; treat success:false as an error.
      if (!model.success) {
        return _failure(model.message, "Couldn't send the code. Please try again");
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('forgot current password send otp error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message,
            fallback: "Couldn't send the code. Please try again"),
      ));
    }
  }

  Future<Result> forgotCurrentPasswordverifyOtp(String otp) async {
    try {
      final res = await BaseClient.post('account/password/verify-otp', body: {
        "otp": otp,
      });
      if (res is! Result) return _noInternet();
      if (res.isError) {
        return Result.error(ErrorResponseModel(
            errorMessage: "OOps...!, Something went wrong"));
      }
      var response = res.asValue!.value;
      debugPrint('forgot current password verify otp response: $response');
      final model = ForgotCurrentpasswordVerifyotpModel.fromJson(response);
      if (!model.success || (model.data?.otpToken.isEmpty ?? true)) {
        return _failure(
            model.message, 'That code is incorrect. Please try again.');
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('forgot current password verify otp error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message,
            fallback: 'That code is incorrect. Please try again.'),
      ));
    }
  }

  /// Send either [currentpassword] (normal change) or [otptoken] (forgot
  /// current password flow, from `account/password/verify-otp`).
  Future<Result> changePasswordOpt({
    String? otptoken,
    required String password,
    required String passwordconfirmation,
    String? currentpassword,
  }) async {
    try {
      final res = await BaseClient.post('account/password', body: {
        "otp_token": ?otptoken,
        "password": password,
        "password_confirmation": passwordconfirmation,
        "current_password": ?currentpassword,
      });
      if (res is! Result) return _noInternet();
      if (res.isError) {
        return Result.error(ErrorResponseModel(
            errorMessage: "OOps...!, Something went wrong"));
      }
      var response = res.asValue!.value;
      debugPrint('change password response: $response');
      final model = ChangePasswordOtpModel.fromJson(response);
      if (!model.success) {
        return _failure(
            model.message, 'Could not change the password. Please try again');
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('change password error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message,
            fallback: 'Could not change the password. Please try again'),
      ));
    }
  }

  // BaseClient.post returns null (after a toast) when there is no internet.
  static Result _noInternet() =>
      Result.error(ErrorResponseModel(errorMessage: 'No internet connection'));

  static Result _failure(String message, String fallback) => Result.error(
      ErrorResponseModel(errorMessage: message.isNotEmpty ? message : fallback));


  Future<Result> getDeleteReasons() async {
    Result res = await BaseClient.get('account/delete-reasons');
    if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      GetDeleteReasonsModel deleteReasonsModel = GetDeleteReasonsModel.fromJson(response);
      debugPrint('Get Delete Response : $response');
      return Result.value(deleteReasonsModel);
    }
  }


  /// `POST account/delete`. [otherreason] is sent only when the user picked
  /// the "other" reason.
  Future<Result> accountDelete({
    required String password,
    required String reason,
    String? otherreason,
  }) async {
    const fallback = 'Could not delete the account. Please try again';
    try {
      final res = await BaseClient.post('account/delete', body: {
        "password": password,
        "reason": reason,
        "other_reason": ?otherreason,
        "confirm": 1,
      });
      if (res is! Result) return _noInternet();
      if (res.isError) {
        return Result.error(
            ErrorResponseModel(errorMessage: 'OOps...!, Something went wrong'));
      }
      var response = res.asValue!.value;
      debugPrint('Account delete Response : $response');
      final model = AccountDeleteModel.fromJson(response);
      // 401/422 replies may arrive as values; treat success:false as an error.
      if (!model.success) return _failure(model.message, fallback);
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('account delete error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }

  Future<Result> myPhotos() async {try{
      Result res = await BaseClient.get('my-photos');
      if(res.isError){
        ErrorResponseModel errorResponseModel = ErrorResponseModel(
          errorMessage: 'OOps...!, Something went wrong',
        );
        return Result.error(errorResponseModel);
      }else{
        var response = res.asValue!.value;
        debugPrint('myPhotos response $response');
        MyPhotosModel myPhotosModel = MyPhotosModel.fromJson(response);
        return Result.value(myPhotosModel);
      }
    }on AppException catch(e){
      debugPrint('myPhotos validation error: ${e.message}');
      return Result.error(
        ErrorResponseModel(
          errorMessage: _extractErrorMessage(
            e.message,
            fallback: 'Something went wrong. Please try again',
          ),
        ),
      );
    }    
  }


  Future<Result> saveSearch(SaveSearchBody body) async {
    Result res = await BaseClient.post('search/save', body: body);if(res.isError){
      ErrorResponseModel errorResponseModel = ErrorResponseModel(
        errorMessage: 'OOps...!, Something went wrong',
      );
      return Result.error(errorResponseModel);
    }else{
      var response = res.asValue!.value;
      debugPrint('Save Search response $response');
      SaveSearchModel saveSearchModel = SaveSearchModel.fromJson(response);     
      return Result.value(saveSearchModel);
    }  
  }


  Future<Result> addTrustBadge({
    required String badgetype,
    required File document,
  }) async {
    const fallback = 'Could not upload the document. Please try again';
    try {
      final res = await BaseClient.postMultipart(
        'trust-badges',
        fields: {'badge_type': badgetype},
        files: {'document': document},
      );
      if (res is! Result || res.isError) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final response = res.asValue!.value;
      debugPrint('trust badge upload response $response');
      if (response is! Map) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final model =
          AddTrustBadgeModel.fromJson(Map<String, dynamic>.from(response));
      // 401/403 come back as values: treat `success: false` as an error.
      if (!model.success) {
        return Result.error(ErrorResponseModel(
          errorMessage: model.message.isNotEmpty ? model.message : fallback,
        ));
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('trust badge upload error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }

  /// All of the member's trust badges with their documents
  /// (`GET trust-badges`).
  Future<Result> viewTrustBadge() async {
    const fallback = 'Could not load your trust badges. Please try again';
    try {
      final res = await BaseClient.get('trust-badges');
      if (res is! Result || res.isError) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final response = res.asValue!.value;
      debugPrint('trust badges response $response');
      if (response is! Map) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final model =
          ViewTrustBadgeModel.fromJson(Map<String, dynamic>.from(response));
      if (model.success == false) {
        return Result.error(ErrorResponseModel(
          errorMessage: (model.message ?? '').isNotEmpty
              ? model.message
              : fallback,
        ));
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('trust badges load error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }

  /// Deletes the uploaded document of a trust badge
  /// (`DELETE trust-badges/{badge_type}`).
  Future<Result> deleteTrustBadge(String badgeType) async {
    const fallback = 'Could not delete the document. Please try again';
    try {
      final res = await BaseClient.delete('trust-badges/$badgeType');
      if (res is! Result || res.isError) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final response = res.asValue!.value;
      debugPrint('trust badge delete response $response');
      if (response is! Map) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final model =
          DeleteTrustBadgeModel.fromJson(Map<String, dynamic>.from(response));
      if (model.success == false) {
        return Result.error(ErrorResponseModel(
          errorMessage: (model.message ?? '').isNotEmpty
              ? model.message
              : fallback,
        ));
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('trust badge delete error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }
  

  /// Phone / email verification state (`GET verification-status`).
  Future<Result> verificationStatus() async {
    const fallback = 'Could not load your verification status. Please try again';
    try {
      final res = await BaseClient.get('verification-status');
      if (res is! Result || res.isError) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final response = res.asValue!.value;
      debugPrint('verification status response $response');
      if (response is! Map || response['success'] == false) {
        final message = response is Map ? response['message'] : null;
        return Result.error(ErrorResponseModel(
          errorMessage:
              message is String && message.isNotEmpty ? message : fallback,
        ));
      }
      return Result.value(VerificationStatusModel.fromJson(
          Map<String, dynamic>.from(response)));
    } on AppException catch (e) {
      debugPrint('verification status error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }

  /// Sends a 6-digit code to [email] (`POST email/send-code`).
  Future<Result> emailSendCode(String email) async {
    const fallback = "Couldn't send the code. Please try again";
    try {
      final res = await BaseClient.post('email/send-code', body: {
        'email': email,
      });
      if (res is! Result || res.isError) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final response = res.asValue!.value;
      debugPrint('email send code response $response');
      if (response is! Map) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final model =
          EmailSendCodeModel.fromJson(Map<String, dynamic>.from(response));
      if (model.success != true) {
        return Result.error(ErrorResponseModel(
          errorMessage:
              (model.message ?? '').isNotEmpty ? model.message : fallback,
        ));
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('email send code error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }


  /// Checks the 6-digit [code] sent to [email] (`POST email/verify`).
  Future<Result> emailVerifyCode(String email, String code) async {
    const fallback = "That code isn't right. Check and try again.";
    try {
      final res = await BaseClient.post('email/verify', body: {
        'email': email,
        'code': code,
      });
      if (res is! Result || res.isError) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final response = res.asValue!.value;
      debugPrint('email verify code response $response');
      if (response is! Map) {
        return Result.error(ErrorResponseModel(errorMessage: fallback));
      }
      final model =
          EmailVerfiyCodeModel.fromJson(Map<String, dynamic>.from(response));
      if (model.success != true || model.data?.isVerified == false) {
        return Result.error(ErrorResponseModel(
          errorMessage:
              (model.message ?? '').isNotEmpty ? model.message : fallback,
        ));
      }
      return Result.value(model);
    } on AppException catch (e) {
      debugPrint('email verify code error: ${e.message}');
      return Result.error(ErrorResponseModel(
        errorMessage: _extractErrorMessage(e.message, fallback: fallback),
      ));
    }
  }

  /// Toggles "Don't show" for member [userid] (`POST profiles/{id}/dont-show`).
  /// The response's `data.is_hidden` is the member's state after the call.
  Future<Result> dontShow(String userid) async {
    final res = await BaseClient.post('profiles/$userid/dont-show');
    if (res is! Result || res.isError) {
      return Result.error(ErrorResponseModel(
        errorMessage: 'Could not update this profile. Please try again',
      ));
    }
    final response = res.asValue!.value;
    if (response is! Map) {
      return Result.error(ErrorResponseModel(
        errorMessage: 'Could not update this profile. Please try again',
      ));
    }
    final model = DontShowModel.fromJson(Map<String, dynamic>.from(response));
    if (model.success == false) {
      return Result.error(ErrorResponseModel(
        errorMessage: model.message ?? 'Could not update this profile',
      ));
    }
    return Result.value(model);
  }


  Future<Result> getMatchList(String path,
      {int offset = 0, int limit = 20}) async {
    final res = await BaseClient.get(path, map: {
      'offset': '$offset',
      'limit': '$limit',
    });
    if (res is! Result || res.isError) {
      return Result.error(ErrorResponseModel(
        errorMessage: 'Could not load matches. Please try again',
      ));
    }
    return Result.value(res.asValue!.value);
  }


  
}






/// Values for the `login_type` field of the `signin` API.
class LoginType {
  LoginType._();
  static const int otp = 1;
  static const int password = 2;
}
