
import 'dart:convert';

import 'package:vivahbharath_app/model/match_profile.dart';

DashboardModel dashboardModelFromJson(String str) =>
    DashboardModel.fromJson(json.decode(str));

/// Parses a list of member cards; a missing/null list becomes empty.
List<MatchProfile> _profiles(dynamic v) => v is List
    ? [for (final x in v) if (x is Map<String, dynamic>) MatchProfile.fromJson(x)]
    : <MatchProfile>[];

// Lenient readers: the `home` API sends null for some fields (e.g. plan_name
// for free users), so never cast raw JSON straight into non-null fields.
Map<String, dynamic> _map(dynamic v) =>
    v is Map<String, dynamic> ? v : <String, dynamic>{};

String _str(dynamic v, [String fallback = '']) =>
    v == null ? fallback : v.toString();

int _int(dynamic v) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0);

bool _bool(dynamic v) =>
    v is bool ? v : (v is num ? v != 0 : '$v'.toLowerCase() == 'true');

class DashboardModel {
  String greeting;
  Profile profile;
  ProfileCompletion profileCompletion;
  Stats stats;
  ActivityCounts activityCounts;
  Messages notifications;
  Messages messages;
  Subscription subscription;
  Recommendations recommendations;
  List<MatchProfile> dailyMatches;
  List<MatchProfile> newMatches;
  List<MatchProfile> premiumMatches;
  List<MatchProfile> recentVisited;
  List<MatchProfile> fromYourSearch;

  DashboardModel({
    required this.greeting,
    required this.profile,
    required this.profileCompletion,
    required this.stats,
    required this.activityCounts,
    required this.notifications,
    required this.messages,
    required this.subscription,
    required this.recommendations,
    required this.dailyMatches,
    required this.newMatches,
    required this.premiumMatches,
    required this.recentVisited,
    required this.fromYourSearch,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) =>
      DashboardModel(
        greeting: _str(json["greeting"]),
        profile: Profile.fromJson(_map(json["profile"])),
        profileCompletion:
            ProfileCompletion.fromJson(_map(json["profile_completion"])),
        stats: Stats.fromJson(_map(json["stats"])),
        activityCounts:
            ActivityCounts.fromJson(_map(json["activity_counts"])),
        notifications: Messages.fromJson(_map(json["notifications"])),
        messages: Messages.fromJson(_map(json["messages"])),
        subscription: Subscription.fromJson(_map(json["subscription"])),
        recommendations:
            Recommendations.fromJson(_map(json["recommendations"])),
        dailyMatches: _profiles(json["daily_matches"]),
        newMatches: _profiles(json["new_matches"]),
        premiumMatches: _profiles(json["premium_matches"]),
        recentVisited: _profiles(json["recent_visited"]),
        fromYourSearch: _profiles(json["from_your_search"]),
      );
}

class ActivityCounts {
  int whoViewedMe;
  int shortlistedMe;
  int myInterestAccepted;
  int myRequestApproved;
  int viewedByMe;
  int shortlistedByMe;
  int interestYouReceived;
  int requestYouReceived;
  int interestSent;
  int requestSent;

  ActivityCounts({
    required this.whoViewedMe,
    required this.shortlistedMe,
    required this.myInterestAccepted,
    required this.myRequestApproved,
    required this.viewedByMe,
    required this.shortlistedByMe,
    required this.interestYouReceived,
    required this.requestYouReceived,
    required this.interestSent,
    required this.requestSent,
  });

  factory ActivityCounts.fromJson(Map<String, dynamic> json) =>
      ActivityCounts(
        whoViewedMe: _int(json["who_viewed_me"]),
        shortlistedMe: _int(json["shortlisted_me"]),
        myInterestAccepted: _int(json["my_interest_accepted"]),
        myRequestApproved: _int(json["my_request_approved"]),
        viewedByMe: _int(json["viewed_by_me"]),
        shortlistedByMe: _int(json["shortlisted_by_me"]),
        interestYouReceived: _int(json["interest_you_received"]),
        requestYouReceived: _int(json["request_you_received"]),
        interestSent: _int(json["interest_sent"]),
        requestSent: _int(json["request_sent"]),
      );

  Map<String, dynamic> toJson() => {
        "who_viewed_me": whoViewedMe,
        "shortlisted_me": shortlistedMe,
        "my_interest_accepted": myInterestAccepted,
        "my_request_approved": myRequestApproved,
        "viewed_by_me": viewedByMe,
        "shortlisted_by_me": shortlistedByMe,
        "interest_you_received": interestYouReceived,
        "request_you_received": requestYouReceived,
        "interest_sent": interestSent,
        "request_sent": requestSent,
      };
}

class DailyMatch {
  int id;
  String profileId;
  String name;
  bool isNameHidden;
  int age;
  String? height;
  String profession;
  String city;
  String motherTongue;
  String? community;
  String location;
  String? imageUrl;
  bool isPhotoHidden;
  int photoCount;
  bool isVerified;
  bool isFeatured;
  bool isPaidMember;
  bool isOnline;
  String lastSeen;
  bool isShortlisted;
  int? interestStatus;
  bool alreadyConnected;
  Privacy privacy;

  DailyMatch({
    required this.id,
    required this.profileId,
    required this.name,
    required this.isNameHidden,
    required this.age,
    required this.height,
    required this.profession,
    required this.city,
    required this.motherTongue,
    required this.community,
    required this.location,
    required this.imageUrl,
    required this.isPhotoHidden,
    required this.photoCount,
    required this.isVerified,
    required this.isFeatured,
    required this.isPaidMember,
    required this.isOnline,
    required this.lastSeen,
    required this.isShortlisted,
    required this.interestStatus,
    required this.alreadyConnected,
    required this.privacy,
  });

  factory DailyMatch.fromJson(Map<String, dynamic> json) => DailyMatch(
        id: json["id"],
        profileId: json["profile_id"],
        name: json["name"],
        isNameHidden: json["is_name_hidden"],
        age: json["age"],
        height: json["height"],
        profession: json["profession"],
        city: json["city"],
        motherTongue: json["mother_tongue"],
        community: json["community"],
        location: json["location"],
        imageUrl: json["image_url"],
        isPhotoHidden: json["is_photo_hidden"],
        photoCount: json["photo_count"],
        isVerified: json["is_verified"],
        isFeatured: json["is_featured"],
        isPaidMember: json["is_paid_member"],
        isOnline: json["is_online"],
        lastSeen: json["last_seen"],
        isShortlisted: json["is_shortlisted"],
        interestStatus: json["interest_status"],
        alreadyConnected: json["already_connected"],
        privacy: Privacy.fromJson(json["privacy"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "profile_id": profileId,
        "name": name,
        "is_name_hidden": isNameHidden,
        "age": age,
        "height": height,
        "profession": profession,
        "city": city,
        "mother_tongue": motherTongue,
        "community": community,
        "location": location,
        "image_url": imageUrl,
        "is_photo_hidden": isPhotoHidden,
        "photo_count": photoCount,
        "is_verified": isVerified,
        "is_featured": isFeatured,
        "is_paid_member": isPaidMember,
        "is_online": isOnline,
        "last_seen": lastSeen,
        "is_shortlisted": isShortlisted,
        "interest_status": interestStatus,
        "already_connected": alreadyConnected,
        "privacy": privacy.toJson(),
      };
}

class Privacy {
  bool hideName;
  bool hidePhoto;
  bool hideHoroscope;
  bool hideMobile;
  bool canViewName;
  bool canViewPhoto;
  bool canViewHoroscope;
  bool canViewMobile;

  Privacy({
    required this.hideName,
    required this.hidePhoto,
    required this.hideHoroscope,
    required this.hideMobile,
    required this.canViewName,
    required this.canViewPhoto,
    required this.canViewHoroscope,
    required this.canViewMobile,
  });

  factory Privacy.fromJson(Map<String, dynamic> json) => Privacy(
        hideName: json["hide_name"],
        hidePhoto: json["hide_photo"],
        hideHoroscope: json["hide_horoscope"],
        hideMobile: json["hide_mobile"],
        canViewName: json["can_view_name"],
        canViewPhoto: json["can_view_photo"],
        canViewHoroscope: json["can_view_horoscope"],
        canViewMobile: json["can_view_mobile"],
      );

  Map<String, dynamic> toJson() => {
        "hide_name": hideName,
        "hide_photo": hidePhoto,
        "hide_horoscope": hideHoroscope,
        "hide_mobile": hideMobile,
        "can_view_name": canViewName,
        "can_view_photo": canViewPhoto,
        "can_view_horoscope": canViewHoroscope,
        "can_view_mobile": canViewMobile,
      };
}

class Messages {
  int unreadCount;

  Messages({required this.unreadCount});

  factory Messages.fromJson(Map<String, dynamic> json) =>
      Messages(unreadCount: _int(json["unread_count"]));

  Map<String, dynamic> toJson() => {
        "unread_count": unreadCount,
      };
}

class Profile {
  int id;
  String name;
  String initial;
  String profileId;
  String? imageUrl;
  bool isPremium;

  Profile({
    required this.id,
    required this.name,
    required this.initial,
    required this.profileId,
    required this.imageUrl,
    required this.isPremium,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    final name = _str(json["name"]);
    final image = _str(json["image_url"]).trim();
    return Profile(
      id: _int(json["id"]),
      name: name,
      initial: _str(
          json["initial"], name.isNotEmpty ? name[0].toUpperCase() : ''),
      profileId: _str(json["profile_id"]),
      // Empty string from the API means "no photo".
      imageUrl: image.isEmpty ? null : image,
      isPremium: _bool(json["is_premium"]),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "initial": initial,
        "profile_id": profileId,
        "image_url": imageUrl,
        "is_premium": isPremium,
      };
}

class ProfileCompletion {
  int percentage;
  List<String> incompleteSections;

  ProfileCompletion({
    required this.percentage,
    required this.incompleteSections,
  });

  factory ProfileCompletion.fromJson(Map<String, dynamic> json) =>
      ProfileCompletion(
        percentage: _int(json["percentage"]),
        incompleteSections: [
          for (final x in (json["incomplete_sections"] as List? ?? const []))
            if (x != null) x.toString(),
        ],
      );

  Map<String, dynamic> toJson() => {
        "percentage": percentage,
        "incomplete_sections":
            List<dynamic>.from(incompleteSections.map((x) => x)),
      };
}

class Recommendations {
  String title;
  String subtitle;
  bool hasPartnerPreferences;
  List<MatchProfile> profiles;

  Recommendations({
    required this.title,
    required this.subtitle,
    required this.hasPartnerPreferences,
    required this.profiles,
  });

  factory Recommendations.fromJson(Map<String, dynamic> json) =>
      Recommendations(
        title: _str(json["title"]),
        subtitle: _str(json["subtitle"]),
        hasPartnerPreferences: _bool(json["has_partner_preferences"]),
        profiles: _profiles(json["profiles"]),
      );
}

class Stats {
  int interestReceived;
  int interestAccepted;
  int contactsViewed;

  Stats({
    required this.interestReceived,
    required this.interestAccepted,
    required this.contactsViewed,
  });

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        interestReceived: _int(json["interest_received"]),
        interestAccepted: _int(json["interest_accepted"]),
        contactsViewed: _int(json["contacts_viewed"]),
      );

  Map<String, dynamic> toJson() => {
        "interest_received": interestReceived,
        "interest_accepted": interestAccepted,
        "contacts_viewed": contactsViewed,
      };
}

class Subscription {
  bool isPremium;
  String planName;

  Subscription({
    required this.isPremium,
    required this.planName,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
        isPremium: _bool(json["is_premium"]),
        planName: _str(json["plan_name"]),
      );

  Map<String, dynamic> toJson() => {
        "is_premium": isPremium,
        "plan_name": planName,
      };
}