// To parse this JSON data, do
//
//     final forgotCurrentpasswordVerifyotpModel = forgotCurrentpasswordVerifyotpModelFromJson(jsonString);

import 'dart:convert';

ForgotCurrentpasswordVerifyotpModel forgotCurrentpasswordVerifyotpModelFromJson(String str) => ForgotCurrentpasswordVerifyotpModel.fromJson(json.decode(str));

String forgotCurrentpasswordVerifyotpModelToJson(ForgotCurrentpasswordVerifyotpModel data) => json.encode(data.toJson());

class ForgotCurrentpasswordVerifyotpModel {
    final bool success;
    final String message;
    final Data? data;

    ForgotCurrentpasswordVerifyotpModel({
        required this.success,
        required this.message,
        this.data,
    });

    // Tolerant parsing: error replies (e.g. 401/403) may omit these keys.
    factory ForgotCurrentpasswordVerifyotpModel.fromJson(Map<String, dynamic> json) => ForgotCurrentpasswordVerifyotpModel(
        success: json["success"] == true,
        message: json["message"]?.toString() ?? '',
        data: json["data"] is Map<String, dynamic> ? Data.fromJson(json["data"]) : null,
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    final String otpToken;
    final int expiresIn;

    Data({
        required this.otpToken,
        required this.expiresIn,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        otpToken: json["otp_token"]?.toString() ?? '',
        expiresIn: (json["expires_in"] as num?)?.toInt() ?? 0,
    );

    Map<String, dynamic> toJson() => {
        "otp_token": otpToken,
        "expires_in": expiresIn,
    };
}
