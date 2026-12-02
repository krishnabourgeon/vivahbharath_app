// To parse this JSON data, do
//
//     final verificationStatusModel = verificationStatusModelFromJson(jsonString);

import 'dart:convert';

VerificationStatusModel verificationStatusModelFromJson(String str) => VerificationStatusModel.fromJson(json.decode(str));

String verificationStatusModelToJson(VerificationStatusModel data) => json.encode(data.toJson());

class VerificationStatusModel {
    final bool success;
    final Data data;

    VerificationStatusModel({
        required this.success,
        required this.data,
    });

    factory VerificationStatusModel.fromJson(Map<String, dynamic> json) => VerificationStatusModel(
        success: json["success"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data.toJson(),
    };
}

class Data {
    final Phone phone;
    final Email email;

    Data({
        required this.phone,
        required this.email,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        phone: Phone.fromJson(json["phone"]),
        email: Email.fromJson(json["email"]),
    );

    Map<String, dynamic> toJson() => {
        "phone": phone.toJson(),
        "email": email.toJson(),
    };
}

class Email {
    final String email;
    final bool isVerified;
    final String message;

    Email({
        required this.email,
        required this.isVerified,
        required this.message,
    });

    factory Email.fromJson(Map<String, dynamic> json) => Email(
        email: json["email"],
        isVerified: json["is_verified"],
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "email": email,
        "is_verified": isVerified,
        "message": message,
    };
}

class Phone {
    final String number;
    final bool isVerified;
    final String message;

    Phone({
        required this.number,
        required this.isVerified,
        required this.message,
    });

    factory Phone.fromJson(Map<String, dynamic> json) => Phone(
        number: json["number"],
        isVerified: json["is_verified"],
        message: json["message"],
    );

    Map<String, dynamic> toJson() => {
        "number": number,
        "is_verified": isVerified,
        "message": message,
    };
}
