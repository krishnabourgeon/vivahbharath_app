// To parse this JSON data, do
//
//     final keywordSearchModel = keywordSearchModelFromJson(jsonString);

import 'dart:convert';

KeywordSearchModel keywordSearchModelFromJson(String str) => KeywordSearchModel.fromJson(json.decode(str));

String keywordSearchModelToJson(KeywordSearchModel data) => json.encode(data.toJson());

class KeywordSearchModel {
    final bool? success;
    final Data? data;

    KeywordSearchModel({
        this.success,
        this.data,
    });

    factory KeywordSearchModel.fromJson(Map<String, dynamic> json) => KeywordSearchModel(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    final int? total;
    final List<Profile>? profiles;
    final Pagination? pagination;

    Data({
        this.total,
        this.profiles,
        this.pagination,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        total: json["total"],
        profiles: json["profiles"] == null ? [] : List<Profile>.from(json["profiles"]!.map((x) => Profile.fromJson(x))),
        pagination: json["pagination"] == null ? null : Pagination.fromJson(json["pagination"]),
    );

    Map<String, dynamic> toJson() => {
        "total": total,
        "profiles": profiles == null ? [] : List<dynamic>.from(profiles!.map((x) => x.toJson())),
        "pagination": pagination?.toJson(),
    };
}

class Pagination {
    final int? page;
    final int? perPage;
    final int? total;
    final int? lastPage;

    Pagination({
        this.page,
        this.perPage,
        this.total,
        this.lastPage,
    });

    factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json["page"],
        perPage: json["per_page"],
        total: json["total"],
        lastPage: json["last_page"],
    );

    Map<String, dynamic> toJson() => {
        "page": page,
        "per_page": perPage,
        "total": total,
        "last_page": lastPage,
    };
}

class Profile {
    final int? id;
    final String? profileId;
    final String? name;
    final bool? isNameHidden;
    final int? age;
    final dynamic height;
    final dynamic heightText;
    final String? profession;
    final String? education;
    final bool? verified;
    final bool? isVerified;
    final bool? isIdVerified;
    final String? motherTongue;
    final dynamic community;
    final String? city;
    final String? location;
    final String? imageUrl;
    final bool? isPhotoHidden;
    final int? photoCount;
    final bool? isOnline;
    final String? lastSeen;
    final bool? isPremium;
    final bool? isFeatured;
    final dynamic interestStatus;
    final bool? alreadyConnected;
    final bool? isShortlisted;
    final Privacy? privacy;
    final bool? emailVerify;
    final bool? mobileVerify;
    final List<TrustBadge>? trustBadges;

    Profile({
        this.id,
        this.profileId,
        this.name,
        this.isNameHidden,
        this.age,
        this.height,
        this.heightText,
        this.profession,
        this.education,
        this.verified,
        this.isVerified,
        this.isIdVerified,
        this.motherTongue,
        this.community,
        this.city,
        this.location,
        this.imageUrl,
        this.isPhotoHidden,
        this.photoCount,
        this.isOnline,
        this.lastSeen,
        this.isPremium,
        this.isFeatured,
        this.interestStatus,
        this.alreadyConnected,
        this.isShortlisted,
        this.privacy,
        this.emailVerify,
        this.mobileVerify,
        this.trustBadges,
    });

    factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json["id"],
        profileId: json["profile_id"],
        name: json["name"],
        isNameHidden: json["is_name_hidden"],
        age: json["age"],
        height: json["height"],
        heightText: json["height_text"],
        profession: json["profession"],
        education: json["education"],
        verified: json["verified"],
        isVerified: json["is_verified"],
        isIdVerified: json["is_id_verified"],
        motherTongue: json["mother_tongue"],
        community: json["community"],
        city: json["city"],
        location: json["location"],
        imageUrl: json["image_url"],
        isPhotoHidden: json["is_photo_hidden"],
        photoCount: json["photo_count"],
        isOnline: json["is_online"],
        lastSeen: json["last_seen"],
        isPremium: json["is_premium"],
        isFeatured: json["is_featured"],
        interestStatus: json["interest_status"],
        alreadyConnected: json["already_connected"],
        isShortlisted: json["is_shortlisted"],
        privacy: json["privacy"] == null ? null : Privacy.fromJson(json["privacy"]),
        emailVerify: json["email_verify"],
        mobileVerify: json["mobile_verify"],
        trustBadges: json["trust_badges"] == null ? [] : List<TrustBadge>.from(json["trust_badges"]!.map((x) => TrustBadge.fromJson(x))),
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
        "privacy": privacy?.toJson(),
        "email_verify": emailVerify,
        "mobile_verify": mobileVerify,
        "trust_badges": trustBadges == null ? [] : List<dynamic>.from(trustBadges!.map((x) => x.toJson())),
    };
}

class Privacy {
    final bool? hideName;
    final bool? hidePhoto;
    final bool? hideHoroscope;
    final bool? hideMobile;
    final bool? canViewName;
    final bool? canViewPhoto;
    final bool? canViewHoroscope;
    final bool? canViewMobile;

    Privacy({
        this.hideName,
        this.hidePhoto,
        this.hideHoroscope,
        this.hideMobile,
        this.canViewName,
        this.canViewPhoto,
        this.canViewHoroscope,
        this.canViewMobile,
    });

    factory Privacy.fromJson(Map<String, dynamic> json) => Privacy(
        hideName: json["hide_name"],
        hidePhoto: json["hide_photo"],
        hideHoroscope: json["hide_horoscope"],
        hideMobile: json["hide_mobile"],
        canViewName: json["can_view_name"],
        canViewPhoto: json["can_view_photo"],
        canViewHoroscope: json["can_view_horoscope"],
        canViewMobile: json["can_view_mobile"],
    );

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
    final String? type;
    final String? name;
    final String? status;
    final bool? isVerified;

    TrustBadge({
        this.type,
        this.name,
        this.status,
        this.isVerified,
    });

    factory TrustBadge.fromJson(Map<String, dynamic> json) => TrustBadge(
        type: json["type"],
        name: json["name"],
        status: json["status"],
        isVerified: json["is_verified"],
    );

    Map<String, dynamic> toJson() => {
        "type": type,
        "name": name,
        "status": status,
        "is_verified": isVerified,
    };
}
