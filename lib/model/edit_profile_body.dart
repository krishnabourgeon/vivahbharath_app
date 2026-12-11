// To parse this JSON data, do
//
//     final editProfileBody = editProfileBodyFromJson(jsonString);

import 'dart:convert';

EditProfileBody editProfileBodyFromJson(String str) => EditProfileBody.fromJson(json.decode(str));

String editProfileBodyToJson(EditProfileBody data) => json.encode(data.toJson());

class EditProfileBody {
    final String? about;
    final String? name;
    final DateTime? dob;
    final double? height;
    final int? weight;
    final int? maritalStatusId;
    final int? childCount;
    final int? dietId;
    final int? smokingHabitId;
    final int? drinkingHabitId;
    final int? havePet;
    final List<int>? hobbies;
    final String? otherHobbies;
    final int? bodyTypeId;
    final int? skinTypeId;
    final int? bloodGroupId;
    final int? majorSurgery;
    final int? disabilityStatus;
    final dynamic disabilityDesc;
    final int? motherTongueId;
    final int? religionId;
    final int? casteId;
    final int? subCasteId;
    final dynamic gotraId;
    final int? nativeCountryId;
    final int? nativeStateId;
    final int? nativeDistrictId;
    final int? permanentCountryId;
    final int? permanentStateId;
    final int? permanentDistrictId;
    final int? currentCountryId;
    final int? currentStateId;
    final int? currentDistrictId;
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
    final int? familyStatusId;
    final int? familyTypeId;
    final int? familyValueId;
    final int? familyPropertyValueId;
    final int? membersCount;
    final int? fatherJobId;
    final int? motherJobId;
    final int? brotherCount;
    final int? brotherMarriedCount;
    final int? sisterCount;
    final int? sisterMarriedCount;
    final DateTime? dobHoroscope;
    final String? birthTime;
    final String? birthPlace;
    final int? starId;
    final int? isSudhaJathakam;
    final int? isDoshaJathakam;
    final int? starMatch;
    final int? matchTypeId;

    EditProfileBody({
        this.about,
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
        this.bodyTypeId,
        this.skinTypeId,
        this.bloodGroupId,
        this.majorSurgery,
        this.disabilityStatus,
        this.disabilityDesc,
        this.motherTongueId,
        this.religionId,
        this.casteId,
        this.subCasteId,
        this.gotraId,
        this.nativeCountryId,
        this.nativeStateId,
        this.nativeDistrictId,
        this.permanentCountryId,
        this.permanentStateId,
        this.permanentDistrictId,
        this.currentCountryId,
        this.currentStateId,
        this.currentDistrictId,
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
        this.dobHoroscope,
        this.birthTime,
        this.birthPlace,
        this.starId,
        this.isSudhaJathakam,
        this.isDoshaJathakam,
        this.starMatch,
        this.matchTypeId,
    });

    factory EditProfileBody.fromJson(Map<String, dynamic> json) => EditProfileBody(
        about: json["about"],
        name: json["name"],
        dob: json["dob"] == null ? null : DateTime.parse(json["dob"]),
        height: json["height"]?.toDouble(),
        weight: json["weight"],
        maritalStatusId: json["marital_status_id"],
        childCount: json["child_count"],
        dietId: json["diet_id"],
        smokingHabitId: json["smoking_habit_id"],
        drinkingHabitId: json["drinking_habit_id"],
        havePet: json["have_pet"],
        hobbies: json["hobbies"] == null ? [] : List<int>.from(json["hobbies"]!.map((x) => x)),
        otherHobbies: json["other_hobbies"],
        bodyTypeId: json["body_type_id"],
        skinTypeId: json["skin_type_id"],
        bloodGroupId: json["blood_group_id"],
        majorSurgery: json["major_surgery"],
        disabilityStatus: json["disability_status"],
        disabilityDesc: json["disability_desc"],
        motherTongueId: json["mother_tongue_id"],
        religionId: json["religion_id"],
        casteId: json["caste_id"],
        subCasteId: json["sub_caste_id"],
        gotraId: json["gotra_id"],
        nativeCountryId: json["native_country_id"],
        nativeStateId: json["native_state_id"],
        nativeDistrictId: json["native_district_id"],
        permanentCountryId: json["permanent_country_id"],
        permanentStateId: json["permanent_state_id"],
        permanentDistrictId: json["permanent_district_id"],
        currentCountryId: json["current_country_id"],
        currentStateId: json["current_state_id"],
        currentDistrictId: json["current_district_id"],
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
        dobHoroscope: json["dob_horoscope"] == null ? null : DateTime.parse(json["dob_horoscope"]),
        birthTime: json["birth_time"],
        birthPlace: json["birth_place"],
        starId: json["star_id"],
        isSudhaJathakam: json["is_sudha_jathakam"],
        isDoshaJathakam: json["is_dosha_jathakam"],
        starMatch: json["star_match"],
        matchTypeId: json["match_type_id"],
    );

    /// Only fields that are set are sent, so saving one section of the
    /// profile does not clear the other sections on the server.
    Map<String, dynamic> toJson() => {
        if (about != null) "about": about,
        if (name != null) "name": name,
        if (dob != null) "dob": _date(dob!),
        if (height != null) "height": height,
        if (weight != null) "weight": weight,
        if (maritalStatusId != null) "marital_status_id": maritalStatusId,
        if (childCount != null) "child_count": childCount,
        if (dietId != null) "diet_id": dietId,
        if (smokingHabitId != null) "smoking_habit_id": smokingHabitId,
        if (drinkingHabitId != null) "drinking_habit_id": drinkingHabitId,
        if (havePet != null) "have_pet": havePet,
        if (hobbies != null) "hobbies": List<dynamic>.from(hobbies!),
        if (otherHobbies != null) "other_hobbies": otherHobbies,
        if (bodyTypeId != null) "body_type_id": bodyTypeId,
        if (skinTypeId != null) "skin_type_id": skinTypeId,
        if (bloodGroupId != null) "blood_group_id": bloodGroupId,
        if (majorSurgery != null) "major_surgery": majorSurgery,
        if (disabilityStatus != null) "disability_status": disabilityStatus,
        if (disabilityDesc != null) "disability_desc": disabilityDesc,
        if (motherTongueId != null) "mother_tongue_id": motherTongueId,
        if (religionId != null) "religion_id": religionId,
        if (casteId != null) "caste_id": casteId,
        if (subCasteId != null) "sub_caste_id": subCasteId,
        if (gotraId != null) "gotra_id": gotraId,
        if (nativeCountryId != null) "native_country_id": nativeCountryId,
        if (nativeStateId != null) "native_state_id": nativeStateId,
        if (nativeDistrictId != null) "native_district_id": nativeDistrictId,
        if (permanentCountryId != null) "permanent_country_id": permanentCountryId,
        if (permanentStateId != null) "permanent_state_id": permanentStateId,
        if (permanentDistrictId != null) "permanent_district_id": permanentDistrictId,
        if (currentCountryId != null) "current_country_id": currentCountryId,
        if (currentStateId != null) "current_state_id": currentStateId,
        if (currentDistrictId != null) "current_district_id": currentDistrictId,
        if (highestEducationId != null) "highest_education_id": highestEducationId,
        if (educationDesc != null) "education_desc": educationDesc,
        if (jobIndustryId != null) "job_industry_id": jobIndustryId,
        if (occupationId != null) "occupation_id": occupationId,
        if (workingCountryId != null) "working_country_id": workingCountryId,
        if (workingStateId != null) "working_state_id": workingStateId,
        if (workingDistrictId != null) "working_district_id": workingDistrictId,
        if (residentialStatusId != null) "residential_status_id": residentialStatusId,
        if (incomeId != null) "income_id": incomeId,
        if (languages != null) "languages": List<dynamic>.from(languages!),
        if (familyStatusId != null) "family_status_id": familyStatusId,
        if (familyTypeId != null) "family_type_id": familyTypeId,
        if (familyValueId != null) "family_value_id": familyValueId,
        if (familyPropertyValueId != null) "family_property_value_id": familyPropertyValueId,
        if (membersCount != null) "members_count": membersCount,
        if (fatherJobId != null) "father_job_id": fatherJobId,
        if (motherJobId != null) "mother_job_id": motherJobId,
        if (brotherCount != null) "brother_count": brotherCount,
        if (brotherMarriedCount != null) "brother_married_count": brotherMarriedCount,
        if (sisterCount != null) "sister_count": sisterCount,
        if (sisterMarriedCount != null) "sister_married_count": sisterMarriedCount,
        if (dobHoroscope != null) "dob_horoscope": _date(dobHoroscope!),
        if (birthTime != null) "birth_time": birthTime,
        if (birthPlace != null) "birth_place": birthPlace,
        if (starId != null) "star_id": starId,
        if (isSudhaJathakam != null) "is_sudha_jathakam": isSudhaJathakam,
        if (isDoshaJathakam != null) "is_dosha_jathakam": isDoshaJathakam,
        if (starMatch != null) "star_match": starMatch,
        if (matchTypeId != null) "match_type_id": matchTypeId,
    };

    static String _date(DateTime d) =>
        "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
}
