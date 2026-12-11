// To parse this JSON data, do
//
//     final saveSearchBody = saveSearchBodyFromJson(jsonString);

import 'dart:convert';

SaveSearchBody saveSearchBodyFromJson(String str) => SaveSearchBody.fromJson(json.decode(str));

String saveSearchBodyToJson(SaveSearchBody data) => json.encode(data.toJson());

class SaveSearchBody {
    final String? type;
    final String? name;
    final int? ageFrom;
    final int? ageTo;
    final List<int>? highestEducationId;
    final int? permanentStateId;
    final int? dietId;
    final int? religionId;
    final int? maritalStatusId;

    SaveSearchBody({
        this.type,
        this.name,
        this.ageFrom,
        this.ageTo,
        this.highestEducationId,
        this.permanentStateId,
        this.dietId,
        this.religionId,
        this.maritalStatusId,
    });

    factory SaveSearchBody.fromJson(Map<String, dynamic> json) => SaveSearchBody(
        type: json["type"],
        name: json["name"],
        ageFrom: json["age_from"],
        ageTo: json["age_to"],
        highestEducationId: json["highest_education_id"] == null ? [] : List<int>.from(json["highest_education_id"]!.map((x) => x)),
        permanentStateId: json["permanent_state_id"],
        dietId: json["diet_id"],
        religionId: json["religion_id"],
        maritalStatusId: json["marital_status_id"],
    );

    Map<String, dynamic> toJson() => {
        "type": type,
        "name": name,
        "age_from": ageFrom,
        "age_to": ageTo,
        "highest_education_id": highestEducationId == null ? [] : List<dynamic>.from(highestEducationId!.map((x) => x)),
        "permanent_state_id": permanentStateId,
        "diet_id": dietId,
        "religion_id": religionId,
        "marital_status_id": maritalStatusId,
    };
}
