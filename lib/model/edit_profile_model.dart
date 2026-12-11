// To parse this JSON data, do
//
//     final editProfileModel = editProfileModelFromJson(jsonString);

import 'dart:convert';

EditProfileModel editProfileModelFromJson(String str) => EditProfileModel.fromJson(json.decode(str));

String editProfileModelToJson(EditProfileModel data) => json.encode(data.toJson());

class EditProfileModel {
    final bool? success;
    final Data? data;

    EditProfileModel({
        this.success,
        this.data,
    });

    factory EditProfileModel.fromJson(Map<String, dynamic> json) => EditProfileModel(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    final Header? header;
    final About? about;
    final Basic? basic;
    final Physical? physical;
    final Religion? religion;
    final Location? location;
    final EducationCareer? educationCareer;
    final Family? family;
    final Horoscope? horoscope;

    Data({
        this.header,
        this.about,
        this.basic,
        this.physical,
        this.religion,
        this.location,
        this.educationCareer,
        this.family,
        this.horoscope,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        header: json["header"] == null ? null : Header.fromJson(json["header"]),
        about: json["about"] == null ? null : About.fromJson(json["about"]),
        basic: json["basic"] == null ? null : Basic.fromJson(json["basic"]),
        physical: json["physical"] == null ? null : Physical.fromJson(json["physical"]),
        religion: json["religion"] == null ? null : Religion.fromJson(json["religion"]),
        location: json["location"] == null ? null : Location.fromJson(json["location"]),
        educationCareer: json["education_career"] == null ? null : EducationCareer.fromJson(json["education_career"]),
        family: json["family"] == null ? null : Family.fromJson(json["family"]),
        horoscope: json["horoscope"] == null ? null : Horoscope.fromJson(json["horoscope"]),
    );

    Map<String, dynamic> toJson() => {
        "header": header?.toJson(),
        "about": about?.toJson(),
        "basic": basic?.toJson(),
        "physical": physical?.toJson(),
        "religion": religion?.toJson(),
        "location": location?.toJson(),
        "education_career": educationCareer?.toJson(),
        "family": family?.toJson(),
        "horoscope": horoscope?.toJson(),
    };
}

class About {
    final String? about;

    About({
        this.about,
    });

    factory About.fromJson(Map<String, dynamic> json) => About(
        about: json["about"],
    );

    Map<String, dynamic> toJson() => {
        "about": about,
    };
}

class Basic {
    final String? name;
    final DateTime? dob;
    final int? height;
    final int? weight;
    final int? maritalStatusId;
    final int? childCount;
    final int? dietId;
    final int? smokingHabitId;
    final int? drinkingHabitId;
    final int? havePet;
    final List<int>? hobbies;
    final String? otherHobbies;

    Basic({
        this.name,
        this.dob,
        this.height,
        this.weight,
        this.maritalStatusId,
        this.childCount,
        this.dietId,
        this.smokingHabitId,
        this.drinkingHabitId,
        this.havePet,
        this.hobbies,
        this.otherHobbies,
    });

    factory Basic.fromJson(Map<String, dynamic> json) => Basic(
        name: json["name"],
        dob: json["dob"] == null ? null : DateTime.parse(json["dob"]),
        height: json["height"],
        weight: json["weight"],
        maritalStatusId: json["marital_status_id"],
        childCount: json["child_count"],
        dietId: json["diet_id"],
        smokingHabitId: json["smoking_habit_id"],
        drinkingHabitId: json["drinking_habit_id"],
        havePet: json["have_pet"],
        hobbies: json["hobbies"] == null ? [] : List<int>.from(json["hobbies"]!.map((x) => x)),
        otherHobbies: json["other_hobbies"],
    );

    Map<String, dynamic> toJson() => {
        "name": name,
        "dob": dob == null ? null : "${dob!.year.toString().padLeft(4, '0')}-${dob!.month.toString().padLeft(2, '0')}-${dob!.day.toString().padLeft(2, '0')}",
        "height": height,
        "weight": weight,
        "marital_status_id": maritalStatusId,
        "child_count": childCount,
        "diet_id": dietId,
        "smoking_habit_id": smokingHabitId,
        "drinking_habit_id": drinkingHabitId,
        "have_pet": havePet,
        "hobbies": hobbies == null ? [] : List<dynamic>.from(hobbies!.map((x) => x)),
        "other_hobbies": otherHobbies,
    };
}

class EducationCareer {
    final int? highestEducationId;
    final String? educationDesc;
    final int? jobIndustryId;
    final int? occupationId;
    final int? workingCountryId;
    final int? workingStateId;
    final int? workingDistrictId;
    final int? residentialStatusId;
    final int? incomeId;
    final List<int>? languages;

    EducationCareer({
        this.highestEducationId,
        this.educationDesc,
        this.jobIndustryId,
        this.occupationId,
        this.workingCountryId,
        this.workingStateId,
        this.workingDistrictId,
        this.residentialStatusId,
        this.incomeId,
        this.languages,
    });

    factory EducationCareer.fromJson(Map<String, dynamic> json) => EducationCareer(
        highestEducationId: json["highest_education_id"],
        educationDesc: json["education_desc"],
        jobIndustryId: json["job_industry_id"],
        occupationId: json["occupation_id"],
        workingCountryId: json["working_country_id"],
        workingStateId: json["working_state_id"],
        workingDistrictId: json["working_district_id"],
        residentialStatusId: json["residential_status_id"],
        incomeId: json["income_id"],
        languages: json["languages"] == null ? [] : List<int>.from(json["languages"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "highest_education_id": highestEducationId,
        "education_desc": educationDesc,
        "job_industry_id": jobIndustryId,
        "occupation_id": occupationId,
        "working_country_id": workingCountryId,
        "working_state_id": workingStateId,
        "working_district_id": workingDistrictId,
        "residential_status_id": residentialStatusId,
        "income_id": incomeId,
        "languages": languages == null ? [] : List<dynamic>.from(languages!.map((x) => x)),
    };
}

class Family {
    final int? familyStatusId;
    final int? familyTypeId;
    final int? familyValueId;
    final dynamic familyPropertyValueId;
    final int? membersCount;
    final int? fatherJobId;
    final int? motherJobId;
    final int? brotherCount;
    final dynamic brotherMarriedCount;
    final int? sisterCount;
    final int? sisterMarriedCount;

    Family({
        this.familyStatusId,
        this.familyTypeId,
        this.familyValueId,
        this.familyPropertyValueId,
        this.membersCount,
        this.fatherJobId,
        this.motherJobId,
        this.brotherCount,
        this.brotherMarriedCount,
        this.sisterCount,
        this.sisterMarriedCount,
    });

    factory Family.fromJson(Map<String, dynamic> json) => Family(
        familyStatusId: json["family_status_id"],
        familyTypeId: json["family_type_id"],
        familyValueId: json["family_value_id"],
        familyPropertyValueId: json["family_property_value_id"],
        membersCount: json["members_count"],
        fatherJobId: json["father_job_id"],
        motherJobId: json["mother_job_id"],
        brotherCount: json["brother_count"],
        brotherMarriedCount: json["brother_married_count"],
        sisterCount: json["sister_count"],
        sisterMarriedCount: json["sister_married_count"],
    );

    Map<String, dynamic> toJson() => {
        "family_status_id": familyStatusId,
        "family_type_id": familyTypeId,
        "family_value_id": familyValueId,
        "family_property_value_id": familyPropertyValueId,
        "members_count": membersCount,
        "father_job_id": fatherJobId,
        "mother_job_id": motherJobId,
        "brother_count": brotherCount,
        "brother_married_count": brotherMarriedCount,
        "sister_count": sisterCount,
        "sister_married_count": sisterMarriedCount,
    };
}

class Header {
    final String? uniqueCode;
    final String? name;
    final String? createdFor;
    final int? age;
    final dynamic religion;
    final String? highestEducation;
    final String? permanentDistrict;
    final String? permanentState;
    final String? mobileNumber;
    final String? profileImage;
    final int? profileCompletion;
    final bool? emailVerify;
    final bool? mobileVerify;
    final List<TrustBadge>? trustBadges;

    Header({
        this.uniqueCode,
        this.name,
        this.createdFor,
        this.age,
        this.religion,
        this.highestEducation,
        this.permanentDistrict,
        this.permanentState,
        this.mobileNumber,
        this.profileImage,
        this.profileCompletion,
        this.emailVerify,
        this.mobileVerify,
        this.trustBadges,
    });

    factory Header.fromJson(Map<String, dynamic> json) => Header(
        uniqueCode: json["unique_code"],
        name: json["name"],
        createdFor: json["created_for"],
        age: json["age"],
        religion: json["religion"],
        highestEducation: json["highest_education"],
        permanentDistrict: json["permanent_district"],
        permanentState: json["permanent_state"],
        mobileNumber: json["mobile_number"],
        profileImage: json["profile_image"],
        profileCompletion: json["profile_completion"],
        emailVerify: json["email_verify"],
        mobileVerify: json["mobile_verify"],
        trustBadges: json["trust_badges"] == null ? [] : List<TrustBadge>.from(json["trust_badges"]!.map((x) => TrustBadge.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "unique_code": uniqueCode,
        "name": name,
        "created_for": createdFor,
        "age": age,
        "religion": religion,
        "highest_education": highestEducation,
        "permanent_district": permanentDistrict,
        "permanent_state": permanentState,
        "mobile_number": mobileNumber,
        "profile_image": profileImage,
        "profile_completion": profileCompletion,
        "email_verify": emailVerify,
        "mobile_verify": mobileVerify,
        "trust_badges": trustBadges == null ? [] : List<dynamic>.from(trustBadges!.map((x) => x.toJson())),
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

class Horoscope {
    final DateTime? dobHoroscope;
    final String? birthTime;
    final String? birthPlace;
    final int? starId;
    final int? isSudhaJathakam;
    final int? isDoshaJathakam;
    final int? starMatch;
    final int? matchTypeId;

    Horoscope({
        this.dobHoroscope,
        this.birthTime,
        this.birthPlace,
        this.starId,
        this.isSudhaJathakam,
        this.isDoshaJathakam,
        this.starMatch,
        this.matchTypeId,
    });

    factory Horoscope.fromJson(Map<String, dynamic> json) => Horoscope(
        dobHoroscope: json["dob_horoscope"] == null ? null : DateTime.parse(json["dob_horoscope"]),
        birthTime: json["birth_time"],
        birthPlace: json["birth_place"],
        starId: json["star_id"],
        isSudhaJathakam: json["is_sudha_jathakam"],
        isDoshaJathakam: json["is_dosha_jathakam"],
        starMatch: json["star_match"],
        matchTypeId: json["match_type_id"],
    );

    Map<String, dynamic> toJson() => {
        "dob_horoscope": dobHoroscope == null ? null : "${dobHoroscope!.year.toString().padLeft(4, '0')}-${dobHoroscope!.month.toString().padLeft(2, '0')}-${dobHoroscope!.day.toString().padLeft(2, '0')}",
        "birth_time": birthTime,
        "birth_place": birthPlace,
        "star_id": starId,
        "is_sudha_jathakam": isSudhaJathakam,
        "is_dosha_jathakam": isDoshaJathakam,
        "star_match": starMatch,
        "match_type_id": matchTypeId,
    };
}

class Location {
    final int? nativeCountryId;
    final int? nativeStateId;
    final int? nativeDistrictId;
    final int? permanentCountryId;
    final int? permanentStateId;
    final int? permanentDistrictId;
    final int? currentCountryId;
    final int? currentStateId;
    final int? currentDistrictId;

    Location({
        this.nativeCountryId,
        this.nativeStateId,
        this.nativeDistrictId,
        this.permanentCountryId,
        this.permanentStateId,
        this.permanentDistrictId,
        this.currentCountryId,
        this.currentStateId,
        this.currentDistrictId,
    });

    factory Location.fromJson(Map<String, dynamic> json) => Location(
        nativeCountryId: json["native_country_id"],
        nativeStateId: json["native_state_id"],
        nativeDistrictId: json["native_district_id"],
        permanentCountryId: json["permanent_country_id"],
        permanentStateId: json["permanent_state_id"],
        permanentDistrictId: json["permanent_district_id"],
        currentCountryId: json["current_country_id"],
        currentStateId: json["current_state_id"],
        currentDistrictId: json["current_district_id"],
    );

    Map<String, dynamic> toJson() => {
        "native_country_id": nativeCountryId,
        "native_state_id": nativeStateId,
        "native_district_id": nativeDistrictId,
        "permanent_country_id": permanentCountryId,
        "permanent_state_id": permanentStateId,
        "permanent_district_id": permanentDistrictId,
        "current_country_id": currentCountryId,
        "current_state_id": currentStateId,
        "current_district_id": currentDistrictId,
    };
}

class Physical {
    final int? bodyTypeId;
    final int? skinTypeId;
    final int? bloodGroupId;
    final int? majorSurgery;
    final int? disabilityStatus;
    final dynamic disabilityDesc;

    Physical({
        this.bodyTypeId,
        this.skinTypeId,
        this.bloodGroupId,
        this.majorSurgery,
        this.disabilityStatus,
        this.disabilityDesc,
    });

    factory Physical.fromJson(Map<String, dynamic> json) => Physical(
        bodyTypeId: json["body_type_id"],
        skinTypeId: json["skin_type_id"],
        bloodGroupId: json["blood_group_id"],
        majorSurgery: json["major_surgery"],
        disabilityStatus: json["disability_status"],
        disabilityDesc: json["disability_desc"],
    );

    Map<String, dynamic> toJson() => {
        "body_type_id": bodyTypeId,
        "skin_type_id": skinTypeId,
        "blood_group_id": bloodGroupId,
        "major_surgery": majorSurgery,
        "disability_status": disabilityStatus,
        "disability_desc": disabilityDesc,
    };
}

class Religion {
    final int? motherTongueId;
    final dynamic religionId;
    final int? casteId;
    final int? subCasteId;
    final int? gotraId;

    Religion({
        this.motherTongueId,
        this.religionId,
        this.casteId,
        this.subCasteId,
        this.gotraId,
    });

    factory Religion.fromJson(Map<String, dynamic> json) => Religion(
        motherTongueId: json["mother_tongue_id"],
        religionId: json["religion_id"],
        casteId: json["caste_id"],
        subCasteId: json["sub_caste_id"],
        gotraId: json["gotra_id"],
    );

    Map<String, dynamic> toJson() => {
        "mother_tongue_id": motherTongueId,
        "religion_id": religionId,
        "caste_id": casteId,
        "sub_caste_id": subCasteId,
        "gotra_id": gotraId,
    };
}
