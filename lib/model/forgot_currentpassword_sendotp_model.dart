// To parse this JSON data, do
//
//     final forgotCurrentpasswordSendotpModel = forgotCurrentpasswordSendotpModelFromJson(jsonString);

import 'dart:convert';

ForgotCurrentpasswordSendotpModel forgotCurrentpasswordSendotpModelFromJson(String str) => ForgotCurrentpasswordSendotpModel.fromJson(json.decode(str));

String forgotCurrentpasswordSendotpModelToJson(ForgotCurrentpasswordSendotpModel data) => json.encode(data.toJson());

class ForgotCurrentpasswordSendotpModel {
    final bool success;
    final String message;
    final Data? data;

    ForgotCurrentpasswordSendotpModel({
        required this.success,
        required this.message,
        this.data,
    });

    // Tolerant parsing: error replies (e.g. 401/403) may omit these keys.
    factory ForgotCurrentpasswordSendotpModel.fromJson(Map<String, dynamic> json) => ForgotCurrentpasswordSendotpModel(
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
    final String channel;
    final String destination;
    final int expiresIn;

    Data({
        required this.channel,
        required this.destination,
        required this.expiresIn,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        channel: json["channel"]?.toString() ?? '',
        destination: json["destination"]?.toString() ?? '',
        expiresIn: (json["expires_in"] as num?)?.toInt() ?? 0,
    );

    Map<String, dynamic> toJson() => {
        "channel": channel,
        "destination": destination,
        "expires_in": expiresIn,
    };
}
