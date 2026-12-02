import 'dart:convert';

EmailVerfiyCodeModel emailVerfiyCodeModelFromJson(String str) =>
    EmailVerfiyCodeModel.fromJson(json.decode(str));

String emailVerfiyCodeModelToJson(EmailVerfiyCodeModel data) =>
    json.encode(data.toJson());

class EmailVerfiyCodeModel {
  final bool? success;
  final String? message;
  final Data? data;

  EmailVerfiyCodeModel({
    this.success,
    this.message,
    this.data,
  });

  factory EmailVerfiyCodeModel.fromJson(Map<String, dynamic> json) =>
      EmailVerfiyCodeModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  final String? email;
  final bool? isVerified;

  Data({
    this.email,
    this.isVerified,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        email: json["email"],
        isVerified: json["is_verified"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "is_verified": isVerified,
      };
}