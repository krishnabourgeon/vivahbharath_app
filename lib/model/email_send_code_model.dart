import 'dart:convert';

EmailSendCodeModel emailSendCodeModelFromJson(String str) =>
    EmailSendCodeModel.fromJson(json.decode(str));

String emailSendCodeModelToJson(EmailSendCodeModel data) =>
    json.encode(data.toJson());

class EmailSendCodeModel {
  final bool? success;
  final String? message;
  final Data? data;

  EmailSendCodeModel({
    this.success,
    this.message,
    this.data,
  });

  factory EmailSendCodeModel.fromJson(Map<String, dynamic> json) =>
      EmailSendCodeModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  final String? email;
  final int? expiresInSeconds;
  final int? resendAfterSeconds;

  Data({
    this.email,
    this.expiresInSeconds,
    this.resendAfterSeconds,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        email: json["email"],
        expiresInSeconds: json["expires_in_seconds"],
        resendAfterSeconds: json["resend_after_seconds"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "expires_in_seconds": expiresInSeconds,
        "resend_after_seconds": resendAfterSeconds,
      };
}