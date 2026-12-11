// To parse this JSON data, do
//
//     final saveSearchModel = saveSearchModelFromJson(jsonString);

import 'dart:convert';

SaveSearchModel saveSearchModelFromJson(String str) => SaveSearchModel.fromJson(json.decode(str));

String saveSearchModelToJson(SaveSearchModel data) => json.encode(data.toJson());

class SaveSearchModel {
    final bool? success;
    final String? message;
    final Data? data;

    SaveSearchModel({
        this.success,
        this.message,
        this.data,
    });

    factory SaveSearchModel.fromJson(Map<String, dynamic> json) => SaveSearchModel(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
    };
}

class Data {
    final int? id;
    final String? name;
    final SearchCriteria? searchCriteria;

    Data({
        this.id,
        this.name,
        this.searchCriteria,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        id: json["id"],
        name: json["name"],
        searchCriteria: json["search_criteria"] == null ? null : SearchCriteria.fromJson(json["search_criteria"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "search_criteria": searchCriteria?.toJson(),
    };
}

class SearchCriteria {
    final String? type;
    final String? title;
    final int? filterCount;
    final List<Filter>? filters;

    SearchCriteria({
        this.type,
        this.title,
        this.filterCount,
        this.filters,
    });

    factory SearchCriteria.fromJson(Map<String, dynamic> json) => SearchCriteria(
        type: json["type"],
        title: json["title"],
        filterCount: json["filter_count"],
        filters: json["filters"] == null ? [] : List<Filter>.from(json["filters"]!.map((x) => Filter.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "type": type,
        "title": title,
        "filter_count": filterCount,
        "filters": filters == null ? [] : List<dynamic>.from(filters!.map((x) => x.toJson())),
    };
}

class Filter {
    final String? label;
    final String? value;
    final List<String>? keys;

    Filter({
        this.label,
        this.value,
        this.keys,
    });

    factory Filter.fromJson(Map<String, dynamic> json) => Filter(
        label: json["label"],
        value: json["value"],
        keys: json["keys"] == null ? [] : List<String>.from(json["keys"]!.map((x) => x)),
    );

    Map<String, dynamic> toJson() => {
        "label": label,
        "value": value,
        "keys": keys == null ? [] : List<dynamic>.from(keys!.map((x) => x)),
    };
}
