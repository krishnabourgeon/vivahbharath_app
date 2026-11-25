// To parse this JSON data, do
//
//     final profileIdSearchModel = profileIdSearchModelFromJson(jsonString);
//
// Response of GET `search/profile/{profileId}`. Every field is read
// leniently: the API can send nulls, numbers as strings, or a single
// `profile` object instead of a `profiles` list.

import 'dart:convert';

import 'package:vivahbharath_app/model/match_profile.dart';

ProfileIdSearchModel profileIdSearchModelFromJson(String str) => ProfileIdSearchModel.fromJson(json.decode(str));

String profileIdSearchModelToJson(ProfileIdSearchModel data) => json.encode(data.toJson());

class ProfileIdSearchModel {
    bool success;
    String? message;
    Data data;

    ProfileIdSearchModel({
        required this.success,
        this.message,
        required this.data,
    });

    factory ProfileIdSearchModel.fromJson(Map<String, dynamic> json) => ProfileIdSearchModel(
        success: _bool(json["success"]) ?? true,
        message: _str(json["message"]),
        data: Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        if (message != null) "message": message,
        "data": data.toJson(),
    };

    /// The matches in the shape the search results / matches screens use.
    List<MatchProfile> get matchProfiles =>
        [for (final p in data.profiles) p.toMatchProfile()];
}

class Data {
    List<Profile> profiles;

    Data({
        required this.profiles,
    });

    /// Accepts `{profiles: [...]}`, `{profile: {...}}`, a bare list, or null.
    factory Data.fromJson(dynamic json) {
        dynamic list;
        if (json is List) {
            list = json;
        } else if (json is Map) {
            list = json["profiles"] ?? (json["profile"] is Map ? [json["profile"]] : null);
        }
        return Data(
            profiles: [
                if (list is List)
                    for (final x in list)
                        if (x is Map) Profile.fromJson(Map<String, dynamic>.from(x)),
            ],
        );
    }

    Map<String, dynamic> toJson() => {
        "profiles": List<dynamic>.from(profiles.map((x) => x.toJson())),
    };
}

class Profile {
    int? id;
    String profileId;
    String name;
    bool isNameHidden;
    int? age;
    String height;
    String heightText;
    String profession;
    String education;
    bool verified;
    bool isVerified;
    bool isIdVerified;
    String motherTongue;
    dynamic community;
    String city;
    String location;
    String imageUrl;
    bool isPhotoHidden;
    int photoCount;
    bool isOnline;
    String lastSeen;
    bool isPremium;
    bool isFeatured;
    dynamic interestStatus;
    bool alreadyConnected;
    bool isShortlisted;
    Privacy privacy;
    bool emailVerify;
    bool mobileVerify;
    List<TrustBadge> trustBadges;

    /// The profile JSON exactly as the API sent it.
    Map<String, dynamic> raw;

    Profile({
        required this.id,
        required this.profileId,
        required this.name,
        required this.isNameHidden,
        required this.age,
        required this.height,
        required this.heightText,
        required this.profession,
        required this.education,
        required this.verified,
        required this.isVerified,
        required this.isIdVerified,
        required this.motherTongue,
        required this.community,
        required this.city,
        required this.location,
        required this.imageUrl,
        required this.isPhotoHidden,
        required this.photoCount,
        required this.isOnline,
        required this.lastSeen,
        required this.isPremium,
        required this.isFeatured,
        required this.interestStatus,
        required this.alreadyConnected,
        required this.isShortlisted,
        required this.privacy,
        required this.emailVerify,
        required this.mobileVerify,
        required this.trustBadges,
        this.raw = const {},
    });

    factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: _int(json["id"]),
        profileId: _str(json["profile_id"]) ?? '',
        name: _str(json["name"]) ?? '',
        isNameHidden: _bool(json["is_name_hidden"]) ?? false,
        age: _int(json["age"]),
        height: _str(json["height"]) ?? '',
        heightText: _str(json["height_text"]) ?? '',
        profession: _str(json["profession"]) ?? '',
        education: _str(json["education"]) ?? '',
        verified: _bool(json["verified"]) ?? false,
        isVerified: _bool(json["is_verified"]) ?? false,
        isIdVerified: _bool(json["is_id_verified"]) ?? false,
        motherTongue: _str(json["mother_tongue"]) ?? '',
        community: json["community"],
        city: _str(json["city"]) ?? '',
        location: _str(json["location"]) ?? '',
        imageUrl: _str(json["image_url"]) ?? '',
        isPhotoHidden: _bool(json["is_photo_hidden"]) ?? false,
        photoCount: _int(json["photo_count"]) ?? 0,
        isOnline: _bool(json["is_online"]) ?? false,
        lastSeen: _str(json["last_seen"]) ?? '',
        isPremium: _bool(json["is_premium"]) ?? false,
        isFeatured: _bool(json["is_featured"]) ?? false,
        interestStatus: json["interest_status"],
        alreadyConnected: _bool(json["already_connected"]) ?? false,
        isShortlisted: _bool(json["is_shortlisted"]) ?? false,
        privacy: Privacy.fromJson(json["privacy"]),
        emailVerify: _bool(json["email_verify"]) ?? false,
        mobileVerify: _bool(json["mobile_verify"]) ?? false,
        trustBadges: [
            if (json["trust_badges"] is List)
                for (final x in json["trust_badges"] as List)
                    if (x is Map) TrustBadge.fromJson(Map<String, dynamic>.from(x)),
        ],
        raw: json,
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "profile_id": profileId,
        "name": name,
        "is_name_hidden": isNameHidden,
        "age": age,
        "height": height,
        "height_text": heightText,
        "profession": profession,
        "education": education,
        "verified": verified,
        "is_verified": isVerified,
        "is_id_verified": isIdVerified,
        "mother_tongue": motherTongue,
        "community": community,
        "city": city,
        "location": location,
        "image_url": imageUrl,
        "is_photo_hidden": isPhotoHidden,
        "photo_count": photoCount,
        "is_online": isOnline,
        "last_seen": lastSeen,
        "is_premium": isPremium,
        "is_featured": isFeatured,
        "interest_status": interestStatus,
        "already_connected": alreadyConnected,
        "is_shortlisted": isShortlisted,
        "privacy": privacy.toJson(),
        "email_verify": emailVerify,
        "mobile_verify": mobileVerify,
        "trust_badges": List<dynamic>.from(trustBadges.map((x) => x.toJson())),
    };

    /// This member as a [MatchProfile] card (built from the original JSON so
    /// no field the API sent is lost).
    MatchProfile toMatchProfile() =>
        MatchProfile.fromJson(raw.isNotEmpty ? raw : toJson());
}

class Privacy {
    bool hideName;
    bool hidePhoto;
    bool hideHoroscope;
    bool hideMobile;
    bool canViewName;
    bool canViewPhoto;
    bool canViewHoroscope;
    bool canViewMobile;

    Privacy({
        required this.hideName,
        required this.hidePhoto,
        required this.hideHoroscope,
        required this.hideMobile,
        required this.canViewName,
        required this.canViewPhoto,
        required this.canViewHoroscope,
        required this.canViewMobile,
    });

    factory Privacy.fromJson(dynamic json) {
        final j = json is Map ? json : const {};
        return Privacy(
            hideName: _bool(j["hide_name"]) ?? false,
            hidePhoto: _bool(j["hide_photo"]) ?? false,
            hideHoroscope: _bool(j["hide_horoscope"]) ?? false,
            hideMobile: _bool(j["hide_mobile"]) ?? false,
            canViewName: _bool(j["can_view_name"]) ?? true,
            canViewPhoto: _bool(j["can_view_photo"]) ?? true,
            canViewHoroscope: _bool(j["can_view_horoscope"]) ?? true,
            canViewMobile: _bool(j["can_view_mobile"]) ?? true,
        );
    }

    Map<String, dynamic> toJson() => {
        "hide_name": hideName,
        "hide_photo": hidePhoto,
        "hide_horoscope": hideHoroscope,
        "hide_mobile": hideMobile,
        "can_view_name": canViewName,
        "can_view_photo": canViewPhoto,
        "can_view_horoscope": canViewHoroscope,
        "can_view_mobile": canViewMobile,
    };
}

class TrustBadge {
    String type;
    String name;
    String status;
    bool isVerified;

    TrustBadge({
        required this.type,
        required this.name,
        required this.status,
        required this.isVerified,
    });

    factory TrustBadge.fromJson(Map<String, dynamic> json) => TrustBadge(
        type: _str(json["type"]) ?? '',
        name: _str(json["name"]) ?? '',
        status: _str(json["status"]) ?? '',
        isVerified: _bool(json["is_verified"]) ?? false,
    );

    Map<String, dynamic> toJson() => {
        "type": type,
        "name": name,
        "status": status,
        "is_verified": isVerified,
    };
}

// ── Lenient JSON readers ────────────────────────────────────────────────────
String? _str(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty || s == 'null' ? null : s;
}

int? _int(dynamic v) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('${v ?? ''}'));

bool? _bool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
        final s = v.toLowerCase();
        if (s == 'true' || s == '1' || s == 'yes') return true;
        if (s == 'false' || s == '0' || s == 'no') return false;
    }
    return null;
}
