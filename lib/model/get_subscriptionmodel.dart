// To parse this JSON data, do
//
//     final subscriptionModel = subscriptionModelFromJson(jsonString);

import 'dart:convert';

SubscriptionModel subscriptionModelFromJson(String str) => SubscriptionModel.fromJson(json.decode(str));

String subscriptionModelToJson(SubscriptionModel data) => json.encode(data.toJson());

class SubscriptionModel {
    bool success;
    String message;
    List<Subscription> subscriptions;

    SubscriptionModel({
        required this.success,
        required this.message,
        required this.subscriptions,
    });

    factory SubscriptionModel.fromJson(Map<String, dynamic> json) => SubscriptionModel(
        success: json["success"] == true || json["success"] == 1,
        message: json["message"]?.toString() ?? '',
        subscriptions: (json["subscriptions"] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Subscription.fromJson)
            .toList(),
    );

    Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "subscriptions": List<dynamic>.from(subscriptions.map((x) => x.toJson())),
    };
}

class Subscription {
    int id;
    String name;
    String? description;
    String rate;
    String? strikeRate;
    int contactViewLimit;
    int chatLimit;
    int nameLimit;
    int interestLimit;
    int requestLimit;
    int shortlist;
    int profileView;
    int validity;
    int level;
    int status;
    DateTime createdAt;
    DateTime updatedAt;
    int nameRequestLimit;
    int photoRequestLimit;
    int horoscopeRequestLimit;
    int numberRequestLimit;
    /// True when this plan accepts a promo code — the app then asks for one
    /// (promo code popup) before choosing the plan.
    bool hasPromocode;

    Subscription({
        required this.id,
        required this.name,
        required this.description,
        required this.rate,
        required this.strikeRate,
        required this.contactViewLimit,
        required this.chatLimit,
        required this.nameLimit,
        required this.interestLimit,
        required this.requestLimit,
        required this.shortlist,
        required this.profileView,
        required this.validity,
        required this.level,
        required this.status,
        required this.createdAt,
        required this.updatedAt,
        required this.nameRequestLimit,
        required this.photoRequestLimit,
        required this.horoscopeRequestLimit,
        required this.numberRequestLimit,
        this.hasPromocode = false,
    });

    /// Accepts true / 1 / "1" / "true", or a non-empty promo code string.
    static bool _flag(dynamic v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final t = v.trim().toLowerCase();
        return t.isNotEmpty && t != '0' && t != 'false' && t != 'null';
      }
      return false;
    }

    /// Null-safe int: accepts int, double, numeric string; null/invalid → 0.
    static int _int(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v.trim()) ?? double.tryParse(v.trim())?.toInt() ?? 0;
      return 0;
    }

    static String? _strOrNull(dynamic v) => v?.toString();

    static DateTime _date(dynamic v) =>
        (v is String ? DateTime.tryParse(v) : null) ?? DateTime.fromMillisecondsSinceEpoch(0);

    factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        id: _int(json["id"]),
        name: _strOrNull(json["name"]) ?? '',
        description: _strOrNull(json["description"]),
        rate: _strOrNull(json["rate"]) ?? '0',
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
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "name_request_limit": nameRequestLimit,
        "photo_request_limit": photoRequestLimit,
        "horoscope_request_limit": horoscopeRequestLimit,
        "number_request_limit": numberRequestLimit,
        "has_promocode": hasPromocode,
    };
}
