// To parse this JSON data, do
//
//     final subscriptionModel = subscriptionModelFromJson(jsonString);

import 'dart:convert';

SubscriptionModel subscriptionModelFromJson(String str) => SubscriptionModel.fromJson(json.decode(str));

String subscriptionModelToJson(SubscriptionModel data) => json.encode(data.toJson());

class SubscriptionModel {
    bool? success;
    String? message;
    List<Subscription>? subscriptions;
    final ActiveSubscription? activeSubscription;


    SubscriptionModel({
        this.success,
        this.message,
        this.subscriptions,
        this.activeSubscription,
    });

    factory SubscriptionModel.fromJson(Map<String, dynamic> json) => SubscriptionModel(
        success: json["success"] == null
            ? null
            : json["success"] == true || json["success"] == 1,
        message: json["message"]?.toString(),
        subscriptions: json["subscriptions"] is List
            ? (json["subscriptions"] as List)
                .whereType<Map<String, dynamic>>()
                .map(Subscription.fromJson)
                .toList()
            : null,
        activeSubscription: json["active_subscription"] == null ? null : ActiveSubscription.fromJson(json["active_subscription"]),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "subscriptions": subscriptions?.map((x) => x.toJson()).toList(),
        "active_subscription": activeSubscription?.toJson(),
    };
}

class ActiveSubscription {
    final int? subscriptionId;
    final String? startDate;
    final String? endDate;
    final String? rate;

    ActiveSubscription({
        this.subscriptionId,
        this.startDate,
        this.endDate,
        this.rate,
    });

    factory ActiveSubscription.fromJson(Map<String, dynamic> json) => ActiveSubscription(
        subscriptionId: json["subscription_id"],
        startDate: json["start_date"],
        endDate: json["end_date"],
        rate: json["rate"],
    );

    /// `end_date` as a calendar date (time of day dropped), or null.
    DateTime? get endsOn {
      final d = DateTime.tryParse(endDate ?? '');
      return d == null ? null : DateTime(d.year, d.month, d.day);
    }

    /// Whole days from [now]'s date to [endsOn]. The plan is active through
    /// the whole end day: 0 = ends today, negative = expired.
    int? daysLeft(DateTime now) {
      final end = endsOn;
      if (end == null) return null;
      final today = DateTime(now.year, now.month, now.day);
      // Hours / 24 rounded, so a DST shift can't make it off by one.
      return (end.difference(today).inHours / 24).round();
    }

    bool isExpired(DateTime now) {
      final d = daysLeft(now);
      return d != null && d < 0;
    }

    /// Ends within the next 7 days (today included).
    bool isEndingSoon(DateTime now) {
      final d = daysLeft(now);
      return d != null && d >= 0 && d <= 7;
    }

    Map<String, dynamic> toJson() => {
        "subscription_id": subscriptionId,
        "start_date": startDate,
        "end_date": endDate,
        "rate": rate,
    };
}

class Subscription {
    int? id;
    String? name;
    String? description;
    String? rate;
    String? strikeRate;
    int? contactViewLimit;
    int? chatLimit;
    int? nameLimit;
    int? interestLimit;
    int? requestLimit;
    int? shortlist;
    int? profileView;
    int? validity;
    int? level;
    int? status;
    DateTime? createdAt;
    DateTime? updatedAt;
    int? nameRequestLimit;
    int? photoRequestLimit;
    int? horoscopeRequestLimit;
    int? numberRequestLimit;
    /// True when this plan accepts a promo code — the app then asks for one
    /// (promo code popup) before choosing the plan.
    bool? hasPromocode;
    bool? isselected;

    Subscription({
        this.id,
        this.name,
        this.description,
        this.rate,
        this.strikeRate,
        this.contactViewLimit,
        this.chatLimit,
        this.nameLimit,
        this.interestLimit,
        this.requestLimit,
        this.shortlist,
        this.profileView,
        this.validity,
        this.level,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.nameRequestLimit,
        this.photoRequestLimit,
        this.horoscopeRequestLimit,
        this.numberRequestLimit,
        this.hasPromocode,
        this.isselected,
    });

    /// Accepts true / 1 / "1" / "true", or a non-empty promo code string.
    /// Null when the API doesn't send the field.
    static bool? _flag(dynamic v) {
      if (v == null) return null;
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final t = v.trim().toLowerCase();
        return t.isNotEmpty && t != '0' && t != 'false' && t != 'null';
      }
      return false;
    }

    /// Accepts int, double or a numeric string; null/invalid → null.
    static int? _int(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) {
        return int.tryParse(v.trim()) ?? double.tryParse(v.trim())?.toInt();
      }
      return null;
    }

    static String? _strOrNull(dynamic v) => v?.toString();

    static DateTime? _date(dynamic v) => v is String ? DateTime.tryParse(v) : null;

    factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: _int(json["id"]),
        name: _strOrNull(json["name"]),
        description: _strOrNull(json["description"]),
        rate: _strOrNull(json["rate"]),
        strikeRate: _strOrNull(json["strike_rate"]),
        contactViewLimit: _int(json["contact_view_limit"]),
        chatLimit: _int(json["chat_limit"]),
        nameLimit: _int(json["name_limit"]),
        interestLimit: _int(json["interest_limit"]),
        requestLimit: _int(json["request_limit"]),
        shortlist: _int(json["shortlist"]),
        profileView: _int(json["profile_view"]),
        validity: _int(json["validity"]),
        level: _int(json["level"]),
        status: _int(json["status"]),
        createdAt: _date(json["created_at"]),
        updatedAt: _date(json["updated_at"]),
        nameRequestLimit: _int(json["name_request_limit"]),
        photoRequestLimit: _int(json["photo_request_limit"]),
        horoscopeRequestLimit: _int(json["horoscope_request_limit"]),
        numberRequestLimit: _int(json["number_request_limit"]),
        hasPromocode: _flag(json["has_promocode"] ??
            json["is_promocode"] ??
            json["promocode_available"] ??
            json["promocode"] ??
            json["promo_code"]),
        isselected: _flag(json["is_selected"]),
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "rate": rate,
        "strike_rate": strikeRate,
        "contact_view_limit": contactViewLimit,
        "chat_limit": chatLimit,
        "name_limit": nameLimit,
        "interest_limit": interestLimit,
        "request_limit": requestLimit,
        "shortlist": shortlist,
        "profile_view": profileView,
        "validity": validity,
        "level": level,
        "status": status,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "name_request_limit": nameRequestLimit,
        "photo_request_limit": photoRequestLimit,
        "horoscope_request_limit": horoscopeRequestLimit,
        "number_request_limit": numberRequestLimit,
        "has_promocode": hasPromocode,
        "is_selected": isselected,
    };
}
