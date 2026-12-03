// To parse this JSON data, do
//
//     final getDeleteReasonsModel = getDeleteReasonsModelFromJson(jsonString);

import 'dart:convert';

GetDeleteReasonsModel getDeleteReasonsModelFromJson(String str) => GetDeleteReasonsModel.fromJson(json.decode(str));

String getDeleteReasonsModelToJson(GetDeleteReasonsModel data) => json.encode(data.toJson());

class GetDeleteReasonsModel {
    final bool success;
    final List<DeleteReason> data;

    GetDeleteReasonsModel({
        required this.success,
        required this.data,
    });

    factory GetDeleteReasonsModel.fromJson(Map<String, dynamic> json) => GetDeleteReasonsModel(
        success: json["success"] == true,
        data: json["data"] is List
            ? List<DeleteReason>.from((json["data"] as List)
                .map((x) => DeleteReason.fromJson(Map<String, dynamic>.from(x))))
            : <DeleteReason>[],
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
    };
}

class DeleteReason {
    final String key;
    final String label;

    DeleteReason({
        required this.key,
        required this.label,
    });

    factory DeleteReason.fromJson(Map<String, dynamic> json) => DeleteReason(
        key: json["key"]?.toString() ?? '',
        label: json["label"]?.toString() ?? '',
    );

    /// The "Other" reason, which needs a free-text explanation.
    bool get isOther =>
        key.toLowerCase() == 'other' || label.trim().toLowerCase() == 'other';

    Map<String, dynamic> toJson() => {
        "key": key,
        "label": label,
    };
}
