// To parse this JSON data, do
//
//     final incomeModel = incomeModelFromJson(jsonString);

import 'dart:convert';

IncomeModel incomeModelFromJson(String str) => IncomeModel.fromJson(json.decode(str));

String incomeModelToJson(IncomeModel data) => json.encode(data.toJson());

class IncomeModel {
    final List<Income>? incomes;

    IncomeModel({
        this.incomes,
    });

    factory IncomeModel.fromJson(Map<String, dynamic> json) => IncomeModel(
        incomes: json["incomes"] == null ? [] : List<Income>.from(json["incomes"]!.map((x) => Income.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "incomes": incomes == null ? [] : List<dynamic>.from(incomes!.map((x) => x.toJson())),
    };
}

class Income {
    final int? id;
    final String? name;
    final String? valueFrom;
    final String? valueTo;

    Income({
        this.id,
        this.name,
        this.valueFrom,
        this.valueTo,
    });

    factory Income.fromJson(Map<String, dynamic> json) => Income(
        id: json["id"],
        name: json["name"],
        valueFrom: json["value_from"],
        valueTo: json["value_to"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "value_from": valueFrom,
        "value_to": valueTo,
    };
}
