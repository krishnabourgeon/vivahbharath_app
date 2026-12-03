// To parse this JSON data, do
//
//     final accountDeleteModel = accountDeleteModelFromJson(jsonString);

import 'dart:convert';

AccountDeleteModel accountDeleteModelFromJson(String str) => AccountDeleteModel.fromJson(json.decode(str));

String accountDeleteModelToJson(AccountDeleteModel data) => json.encode(data.toJson());

class AccountDeleteModel {
    final bool success;
    final String message;

    AccountDeleteModel({
        required this.success,
        required this.message,
    });

    factory AccountDeleteModel.fromJson(Map<String, dynamic> json) => AccountDeleteModel(
        success: json["success"] == true,
        message: json["message"]?.toString() ?? '',
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
    };
}
