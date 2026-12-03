// To parse this JSON data, do
//
//     final changePasswordOtpModel = changePasswordOtpModelFromJson(jsonString);

import 'dart:convert';

ChangePasswordOtpModel changePasswordOtpModelFromJson(String str) => ChangePasswordOtpModel.fromJson(json.decode(str));

String changePasswordOtpModelToJson(ChangePasswordOtpModel data) => json.encode(data.toJson());

class ChangePasswordOtpModel {
    final bool success;
    final String message;

    ChangePasswordOtpModel({
        required this.success,
        required this.message,
    });

    // Tolerant parsing: error replies (e.g. 401/403) may omit these keys.
    factory ChangePasswordOtpModel.fromJson(Map<String, dynamic> json) => ChangePasswordOtpModel(
        success: json["success"] == true,
        message: json["message"]?.toString() ?? '',
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
    };
}
