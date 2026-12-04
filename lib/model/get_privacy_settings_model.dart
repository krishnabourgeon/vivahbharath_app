// To parse this JSON data, do
//
//     final getPrivacySettingsModel = getPrivacySettingsModelFromJson(jsonString);

import 'dart:convert';

GetPrivacySettingsModel getPrivacySettingsModelFromJson(String str) => GetPrivacySettingsModel.fromJson(json.decode(str));

String getPrivacySettingsModelToJson(GetPrivacySettingsModel data) => json.encode(data.toJson());

class GetPrivacySettingsModel {
    final bool success;
    final String message;
    final Data data;

    GetPrivacySettingsModel({
        required this.success,
        required this.message,
        required this.data,
    });

    factory GetPrivacySettingsModel.fromJson(Map<String, dynamic> json) => GetPrivacySettingsModel(
        success: json["success"],
        message: json["message"],
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data.toJson(),
    };
}

class Data {
    final bool hideName;
    final bool hidePhoto;
    final bool hideHoroscope;
    final bool hideMobile;
    final bool photoAvailable;
    final bool horoscopeAvailable;

    Data({
        required this.hideName,
        required this.hidePhoto,
        required this.hideHoroscope,
        required this.hideMobile,
        required this.photoAvailable,
        required this.horoscopeAvailable,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        hideName: json["hide_name"],
        hidePhoto: json["hide_photo"],
        hideHoroscope: json["hide_horoscope"],
        hideMobile: json["hide_mobile"],
        photoAvailable: json["photo_available"],
        horoscopeAvailable: json["horoscope_available"],
    );

    Map<String, dynamic> toJson() => {
        "hide_name": hideName,
        "hide_photo": hidePhoto,
        "hide_horoscope": hideHoroscope,
        "hide_mobile": hideMobile,
        "photo_available": photoAvailable,
        "horoscope_available": horoscopeAvailable,
    };
}
