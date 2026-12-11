// To parse this JSON data, do
//
//     final currentSubscriptionModel = currentSubscriptionModelFromJson(jsonString);

import 'dart:convert';

CurrentSubscriptionModel currentSubscriptionModelFromJson(String str) => CurrentSubscriptionModel.fromJson(json.decode(str));

String currentSubscriptionModelToJson(CurrentSubscriptionModel data) => json.encode(data.toJson());

class CurrentSubscriptionModel {
    final bool? success;
    final Data? data;

    CurrentSubscriptionModel({
        this.success,
        this.data,
    });

    factory CurrentSubscriptionModel.fromJson(Map<String, dynamic> json) => CurrentSubscriptionModel(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
    };
}

class Data {
    final String? status;
    final int? currentLevel;
    final bool? hasChosenSubscription;
    final Plan? plan;

    Data({
        this.status,
        this.currentLevel,
        this.hasChosenSubscription,
        this.plan,
    });

    factory Data.fromJson(Map<String, dynamic> json) => Data(
        status: json["status"],
        currentLevel: json["current_level"],
        hasChosenSubscription: json["has_chosen_subscription"],
        plan: json["plan"] == null ? null : Plan.fromJson(json["plan"]),
    );

    Map<String, dynamic> toJson() => {
        "status": status,
        "current_level": currentLevel,
        "has_chosen_subscription": hasChosenSubscription,
        "plan": plan?.toJson(),
    };
}

class Plan {
    final int? subscriptionId;
    final String? name;
    final int? level;
    final String? rate;
    final bool? paid;
    final String? startDate;
    final String? endDate;
    final int? daysLeft;
    final Usage? usage;

    Plan({
        this.subscriptionId,
        this.name,
        this.level,
        this.rate,
        this.paid,
        this.startDate,
        this.endDate,
        this.daysLeft,
        this.usage,
    });

    factory Plan.fromJson(Map<String, dynamic> json) => Plan(
        subscriptionId: json["subscription_id"],
        name: json["name"],
        level: json["level"],
        rate: json["rate"],
        paid: json["paid"],
        startDate: json["start_date"],
        endDate: json["end_date"],
        daysLeft: json["days_left"],
        usage: json["usage"] == null ? null : Usage.fromJson(json["usage"]),
    );

    Map<String, dynamic> toJson() => {
        "subscription_id": subscriptionId,
        "name": name,
        "level": level,
        "rate": rate,
        "paid": paid,
        "start_date": startDate,
        "end_date": endDate,
        "days_left": daysLeft,
        "usage": usage?.toJson(),
    };
}

class Usage {
    final ContactViews? interests;
    final ContactViews? profileViews;
    final ContactViews? contactViews;
    final ContactViews? requests;
    final ContactViews? shortlists;

    Usage({
        this.interests,
        this.profileViews,
        this.contactViews,
        this.requests,
        this.shortlists,
    });

    factory Usage.fromJson(Map<String, dynamic> json) => Usage(
        interests: json["interests"] == null ? null : ContactViews.fromJson(json["interests"]),
        profileViews: json["profile_views"] == null ? null : ContactViews.fromJson(json["profile_views"]),
        contactViews: json["contact_views"] == null ? null : ContactViews.fromJson(json["contact_views"]),
        requests: json["requests"] == null ? null : ContactViews.fromJson(json["requests"]),
        shortlists: json["shortlists"] == null ? null : ContactViews.fromJson(json["shortlists"]),
    );

    Map<String, dynamic> toJson() => {
        "interests": interests?.toJson(),
        "profile_views": profileViews?.toJson(),
        "contact_views": contactViews?.toJson(),
        "requests": requests?.toJson(),
        "shortlists": shortlists?.toJson(),
    };
}

class ContactViews {
    final String? label;
    final int? used;
    final int? limit;
    final int? remaining;

    ContactViews({
        this.label,
        this.used,
        this.limit,
        this.remaining,
    });

    factory ContactViews.fromJson(Map<String, dynamic> json) => ContactViews(
        label: json["label"],
        used: json["used"],
        limit: json["limit"],
        remaining: json["remaining"],
    );

    Map<String, dynamic> toJson() => {
        "label": label,
        "used": used,
        "limit": limit,
        "remaining": remaining,
    };
}
