// To parse this JSON data, do
//
//     final getMyProfileModel = getMyProfileModelFromJson(jsonString);

import 'dart:convert';

GetMyProfileModel getMyProfileModelFromJson(String str) => GetMyProfileModel.fromJson(json.decode(str));

String getMyProfileModelToJson(GetMyProfileModel data) => json.encode(data.toJson());

class GetMyProfileModel {
    final Data? data;

    GetMyProfileModel({
        this.data,
    });

    factory GetMyProfileModel.fromJson(Map<String, dynamic> json) => GetMyProfileModel(
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "data": data?.toJson(),
    };
}

class Data {
    final int? id;
    final String? name;
    final String? email;
    final String? mobileNumber;
    final dynamic mobile2;
    final int? profileCompletion;
    final List<String>? incompleteSections;
    final BasicDetails? basicDetails;
    final FamilyDetails? familyDetails;
    final HoroscopeDetails? horoscopeDetails;
    final ProfessionalDetails? professionalDetails;
    final ReligiousDetails? religiousDetails;
    final LocationDetails? locationDetails;
    final List<Image>? images;
    final ViewStats? viewStats;
    final bool? emailVerify;
    final bool? mobileVerify;
    final List<TrustBadge>? trustBadges;

    Data({
        this.id,
        this.name,
        this.email,
        this.mobileNumber,
        this.mobile2,
        this.profileCompletion,
        this.incompleteSections,
        this.basicDetails,
        this.familyDetails,
        this.horoscopeDetails,
        this.professionalDetails,
        this.religiousDetails,
        this.locationDetails,
        this.images,
        this.viewStats,
        this.emailVerify,
        this.mobileVerify,
        this.trustBadges,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        name: json["name"],
        email: json["email"],
        mobileNumber: json["mobile_number"],
        mobile2: json["mobile_2"],
        profileCompletion: json["profile_completion"],
        incompleteSections: List<String>.from((json["incomplete_sections"] as List? ?? []).map((x) => x)),
        basicDetails: json["basicDetails"] == null ? null : BasicDetails.fromJson(json["basicDetails"]),
        familyDetails: json["familyDetails"] == null ? null : FamilyDetails.fromJson(json["familyDetails"]),
        horoscopeDetails: json["horoscopeDetails"] == null ? null : HoroscopeDetails.fromJson(json["horoscopeDetails"]),
        professionalDetails: json["professionalDetails"] == null ? null : ProfessionalDetails.fromJson(json["professionalDetails"]),
        religiousDetails: json["religiousDetails"] == null ? null : ReligiousDetails.fromJson(json["religiousDetails"]),
        locationDetails: json["locationDetails"] == null ? null : LocationDetails.fromJson(json["locationDetails"]),
        images: List<Image>.from((json["images"] as List? ?? []).map((x) => Image.fromJson(x))),
        viewStats: json["viewStats"] == null ? null : ViewStats.fromJson(json["viewStats"]),
        emailVerify: json["email_verify"],
        mobileVerify: json["mobile_verify"],
        trustBadges: List<TrustBadge>.from((json["trust_badges"] as List? ?? []).map((x) => TrustBadge.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "email": email,
        "mobile_number": mobileNumber,
        "mobile_2": mobile2,
        "profile_completion": profileCompletion,
        "incomplete_sections": incompleteSections ?? [],
        "basicDetails": basicDetails?.toJson(),
        "familyDetails": familyDetails?.toJson(),
        "horoscopeDetails": horoscopeDetails?.toJson(),
        "professionalDetails": professionalDetails?.toJson(),
        "religiousDetails": religiousDetails?.toJson(),
        "locationDetails": locationDetails?.toJson(),
        "images": (images ?? []).map((x) => x.toJson()).toList(),
        "viewStats": viewStats?.toJson(),
        "email_verify": emailVerify,
        "mobile_verify": mobileVerify,
        "trust_badges": (trustBadges ?? []).map((x) => x.toJson()).toList(),
    };
}

class BasicDetails {
    final DateTime? dob;
    final String? about;
    final String? gender;
    final String? languages;
    final String? maritalStatus;
    final int? childCount;
    final bool? disability;
    final bool? majorSurgery;
    final String? height;
    final String? weight;
    final String? skinType;
    final String? bodyType;
    final String? bloodGroup;
    final String? diet;
    final List<String>? hobbies;
    final String? drinking;
    final String? smoking;
    final bool? pet;

    BasicDetails({
        this.dob,
        this.about,
        this.gender,
        this.languages,
        this.maritalStatus,
        this.childCount,
        this.disability,
        this.majorSurgery,
        this.height,
        this.weight,
        this.skinType,
        this.bodyType,
        this.bloodGroup,
        this.diet,
        this.hobbies,
        this.drinking,
        this.smoking,
        this.pet,
    });

    factory BasicDetails.fromJson(Map<String, dynamic> json) => BasicDetails(
        dob: json["dob"] == null ? null : DateTime.tryParse(json["dob"]),
        about: json["about"],
        gender: json["gender"],
        languages: json["languages"],
        maritalStatus: json["marital_status"],
        childCount: json["child_count"],
        disability: json["disability"],
        majorSurgery: json["major_surgery"],
        height: json["height"],
        weight: json["weight"],
        skinType: json["skin_type"],
        bodyType: json["body_type"],
        bloodGroup: json["blood_group"],
        diet: json["diet"],
        hobbies: List<String>.from((json["hobbies"] as List? ?? []).map((x) => x)),
        drinking: json["drinking"],
        smoking: json["smoking"],
        pet: json["pet"],
    );

    Map<String, dynamic> toJson() => {
        "dob": dob == null ? null : "${dob!.year.toString().padLeft(4, '0')}-${dob!.month.toString().padLeft(2, '0')}-${dob!.day.toString().padLeft(2, '0')}",
        "about": about,
        "gender": gender,
        "languages": languages,
        "marital_status": maritalStatus,
        "child_count": childCount,
        "disability": disability,
        "major_surgery": majorSurgery,
        "height": height,
        "weight": weight,
        "skin_type": skinType,
        "body_type": bodyType,
        "blood_group": bloodGroup,
        "diet": diet,
        "hobbies": hobbies ?? [],
        "drinking": drinking,
        "smoking": smoking,
        "pet": pet,
    };
}

class FamilyDetails {
    final String? familyType;
    final String? familyStatus;
    final String? familyValue;
    final int? membersCount;
    final int? brotherCount;
    final int? sisterCount;
    final dynamic brotherMarriedCount;
    final int? sisterMarriedCount;
    final String? fatherJob;
    final String? motherJob;
    final String? familyPropertyValue;

    FamilyDetails({
        this.familyType,
        this.familyStatus,
        this.familyValue,
        this.membersCount,
        this.brotherCount,
        this.sisterCount,
        this.brotherMarriedCount,
        this.sisterMarriedCount,
        this.fatherJob,
        this.motherJob,
        this.familyPropertyValue,
    });

    factory FamilyDetails.fromJson(Map<String, dynamic> json) => FamilyDetails(
        familyType: json["family_type"],
        familyStatus: json["family_status"],
        familyValue: json["family_value"],
        membersCount: json["members_count"],
        brotherCount: json["brother_count"],
        sisterCount: json["sister_count"],
        brotherMarriedCount: json["brother_married_count"],
        sisterMarriedCount: json["sister_married_count"],
        fatherJob: json["father_job"],
        motherJob: json["mother_job"],
        familyPropertyValue: json["family_property_value"],
    );

    Map<String, dynamic> toJson() => {
        "family_type": familyType,
        "family_status": familyStatus,
        "family_value": familyValue,
        "members_count": membersCount,
        "brother_count": brotherCount,
        "sister_count": sisterCount,
        "brother_married_count": brotherMarriedCount,
        "sister_married_count": sisterMarriedCount,
        "father_job": fatherJob,
        "mother_job": motherJob,
        "family_property_value": familyPropertyValue,
    };
}

class HoroscopeDetails {
    final DateTime? dobHoroscope;
    final String? birthTime;
    final String? birthPlace;
    final bool? sudhajathakam;
    final bool? doshajathakam;
    final bool? show;
    final bool? starMatch;

    HoroscopeDetails({
        this.dobHoroscope,
        this.birthTime,
        this.birthPlace,
        this.sudhajathakam,
        this.doshajathakam,
        this.show,
        this.starMatch,
    });

    factory HoroscopeDetails.fromJson(Map<String, dynamic> json) => HoroscopeDetails(
        dobHoroscope: json["dob_horoscope"] == null ? null : DateTime.tryParse(json["dob_horoscope"]),
        birthTime: json["birth_time"],
        birthPlace: json["birth_place"],
        sudhajathakam: json["sudhajathakam"],
        doshajathakam: json["doshajathakam"],
        show: json["show"],
        starMatch: json["star_match"],
    );

    Map<String, dynamic> toJson() => {
        "dob_horoscope": dobHoroscope == null ? null : "${dobHoroscope!.year.toString().padLeft(4, '0')}-${dobHoroscope!.month.toString().padLeft(2, '0')}-${dobHoroscope!.day.toString().padLeft(2, '0')}",
        "birth_time": birthTime,
        "birth_place": birthPlace,
        "sudhajathakam": sudhajathakam,
        "doshajathakam": doshajathakam,
        "show": show,
        "star_match": starMatch,
    };
}

class Image {
    final String? imageUrl;
    final String? type;
    final bool? mainImage;

    Image({
        this.imageUrl,
        this.type,
        this.mainImage,
    });

    factory Image.fromJson(Map<String, dynamic> json) => Image(
        imageUrl: json["image_url"],
        type: json["type"],
        mainImage: json["main_image"],
    );

    Map<String, dynamic> toJson() => {
        "image_url": imageUrl,
        "type": type,
        "main_image": mainImage,
    };
}

class LocationDetails {
    final String? nativeCountry;
    final String? nativeState;
    final String? nativeDistrict;
    final dynamic nativeDescription;
    final String? permanentCountry;
    final String? permanentState;
    final String? permanentDistrict;
    final String? permanentAddress;
    final String? permanentPincode;
    final String? currentCountry;
    final String? currentState;
    final String? currentDistrict;
    final String? currentAddress;
    final String? currentPincode;

    LocationDetails({
        this.nativeCountry,
        this.nativeState,
        this.nativeDistrict,
        this.nativeDescription,
        this.permanentCountry,
        this.permanentState,
        this.permanentDistrict,
        this.permanentAddress,
        this.permanentPincode,
        this.currentCountry,
        this.currentState,
        this.currentDistrict,
        this.currentAddress,
        this.currentPincode,
    });

    factory LocationDetails.fromJson(Map<String, dynamic> json) => LocationDetails(
        nativeCountry: json["native_country"],
        nativeState: json["native_state"],
        nativeDistrict: json["native_district"],
        nativeDescription: json["native_description"],
        permanentCountry: json["permanent_country"],
        permanentState: json["permanent_state"],
        permanentDistrict: json["permanent_district"],
        permanentAddress: json["permanent_address"],
        permanentPincode: json["permanent_pincode"],
        currentCountry: json["current_country"],
        currentState: json["current_state"],
        currentDistrict: json["current_district"],
        currentAddress: json["current_address"],
        currentPincode: json["current_pincode"],
    );

    Map<String, dynamic> toJson() => {
        "native_country": nativeCountry,
        "native_state": nativeState,
        "native_district": nativeDistrict,
        "native_description": nativeDescription,
        "permanent_country": permanentCountry,
        "permanent_state": permanentState,
        "permanent_district": permanentDistrict,
        "permanent_address": permanentAddress,
        "permanent_pincode": permanentPincode,
        "current_country": currentCountry,
        "current_state": currentState,
        "current_district": currentDistrict,
        "current_address": currentAddress,
        "current_pincode": currentPincode,
    };
}

class ProfessionalDetails {
    final String? education;
    final String? educationDesc;
    final String? occupation;
    final String? country;
    final String? state;
    final String? district;
    final String? residentialStatus;
    final String? currency;
    final String? incomeSlab;

    ProfessionalDetails({
        this.education,
        this.educationDesc,
        this.occupation,
        this.country,
        this.state,
        this.district,
        this.residentialStatus,
        this.currency,
        this.incomeSlab,
    });

    factory ProfessionalDetails.fromJson(Map<String, dynamic> json) => ProfessionalDetails(
        education: json["education"],
        educationDesc: json["education_desc"],
        occupation: json["occupation"],
        country: json["country"],
        state: json["state"],
        district: json["district"],
        residentialStatus: json["residential_status"],
        currency: json["currency"],
        incomeSlab: json["income_slab"],
    );

    Map<String, dynamic> toJson() => {
        "education": education,
        "education_desc": educationDesc,
        "occupation": occupation,
        "country": country,
        "state": state,
        "district": district,
        "residential_status": residentialStatus,
        "currency": currency,
        "income_slab": incomeSlab,
    };
}

class ReligiousDetails {
    final String? motherTongue;
    final String? religion;
    final bool? casteMatch;
    final String? caste;
    final String? subCaste;
    final String? gotra;

    ReligiousDetails({
        this.motherTongue,
        this.religion,
        this.casteMatch,
        this.caste,
        this.subCaste,
        this.gotra,
    });

    factory ReligiousDetails.fromJson(Map<String, dynamic> json) => ReligiousDetails(
        motherTongue: json["mother_tongue"],
        religion: json["religion"],
        casteMatch: json["caste_match"],
        caste: json["caste"],
        subCaste: json["sub_caste"],
        gotra: json["gotra"],
    );

    Map<String, dynamic> toJson() => {
        "mother_tongue": motherTongue,
        "religion": religion,
        "caste_match": casteMatch,
        "caste": caste,
        "sub_caste": subCaste,
        "gotra": gotra,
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

class ViewStats {
    final dynamic totalViews;
    final String? lastViewed;

    ViewStats({
        this.totalViews,
        this.lastViewed,
    });

    factory ViewStats.fromJson(Map<String, dynamic> json) => ViewStats(
        totalViews: json["total_views"],
        lastViewed: json["last_viewed"],
    );

    Map<String, dynamic> toJson() => {
        "total_views": totalViews,
        "last_viewed": lastViewed,
    };
}
