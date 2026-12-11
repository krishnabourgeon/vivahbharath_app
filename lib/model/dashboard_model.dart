
// import 'dart:convert';

// import 'package:vivahbharath_app/model/match_profile.dart';

// DashboardModel dashboardModelFromJson(String str) =>
//     DashboardModel.fromJson(json.decode(str));

// /// Parses a list of member cards; a missing/null list becomes empty.
// List<MatchProfile> _profiles(dynamic v) => v is List
//     ? [for (final x in v) if (x is Map<String, dynamic>) MatchProfile.fromJson(x)]
//     : <MatchProfile>[];

// // Lenient readers: the `home` API sends null for some fields (e.g. plan_name
// // for free users), so never cast raw JSON straight into non-null fields.
// Map<String, dynamic> _map(dynamic v) =>
//     v is Map<String, dynamic> ? v : <String, dynamic>{};

// String _str(dynamic v, [String fallback = '']) =>
//     v == null ? fallback : v.toString();

// int _int(dynamic v) =>
//     v is int ? v : (v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0);

// bool _bool(dynamic v) =>
//     v is bool ? v : (v is num ? v != 0 : '$v'.toLowerCase() == 'true');

// class DashboardModel {
//   String greeting;
//   Profile profile;
//   ProfileCompletion profileCompletion;
//   Stats stats;
//   ActivityCounts activityCounts;
//   Messages notifications;
//   Messages messages;
//   Subscription subscription;
//   Recommendations recommendations;
//   List<MatchProfile> dailyMatches;
//   List<MatchProfile> newMatches;
//   List<MatchProfile> premiumMatches;
//   List<MatchProfile> recentVisited;
//   List<MatchProfile> fromYourSearch;

//   DashboardModel({
//     required this.greeting,
//     required this.profile,
//     required this.profileCompletion,
//     required this.stats,
//     required this.activityCounts,
//     required this.notifications,
//     required this.messages,
//     required this.subscription,
//     required this.recommendations,
//     required this.dailyMatches,
//     required this.newMatches,
//     required this.premiumMatches,
//     required this.recentVisited,
//     required this.fromYourSearch,
//   });

//   factory DashboardModel.fromJson(Map<String, dynamic> json) =>
//       DashboardModel(
//         greeting: _str(json["greeting"]),
//         profile: Profile.fromJson(_map(json["profile"])),
//         profileCompletion:
//             ProfileCompletion.fromJson(_map(json["profile_completion"])),
//         stats: Stats.fromJson(_map(json["stats"])),
//         activityCounts:
//             ActivityCounts.fromJson(_map(json["activity_counts"])),
//         notifications: Messages.fromJson(_map(json["notifications"])),
//         messages: Messages.fromJson(_map(json["messages"])),
//         subscription: Subscription.fromJson(_map(json["subscription"])),
//         recommendations:
//             Recommendations.fromJson(_map(json["recommendations"])),
//         dailyMatches: _profiles(json["daily_matches"]),
//         newMatches: _profiles(json["new_matches"]),
//         premiumMatches: _profiles(json["premium_matches"]),
//         recentVisited: _profiles(json["recent_visited"]),
//         fromYourSearch: _profiles(json["from_your_search"]),
//       );
// }

// class ActivityCounts {
//   int whoViewedMe;
//   int shortlistedMe;
//   int myInterestAccepted;
//   int myRequestApproved;
//   int viewedByMe;
//   int shortlistedByMe;
//   int interestYouReceived;
//   int requestYouReceived;
//   int interestSent;
//   int requestSent;

//   ActivityCounts({
//     required this.whoViewedMe,
//     required this.shortlistedMe,
//     required this.myInterestAccepted,
//     required this.myRequestApproved,
//     required this.viewedByMe,
//     required this.shortlistedByMe,
//     required this.interestYouReceived,
//     required this.requestYouReceived,
//     required this.interestSent,
//     required this.requestSent,
//   });

//   factory ActivityCounts.fromJson(Map<String, dynamic> json) =>
//       ActivityCounts(
//         whoViewedMe: _int(json["who_viewed_me"]),
//         shortlistedMe: _int(json["shortlisted_me"]),
//         myInterestAccepted: _int(json["my_interest_accepted"]),
//         myRequestApproved: _int(json["my_request_approved"]),
//         viewedByMe: _int(json["viewed_by_me"]),
//         shortlistedByMe: _int(json["shortlisted_by_me"]),
//         interestYouReceived: _int(json["interest_you_received"]),
//         requestYouReceived: _int(json["request_you_received"]),
//         interestSent: _int(json["interest_sent"]),
//         requestSent: _int(json["request_sent"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "who_viewed_me": whoViewedMe,
//         "shortlisted_me": shortlistedMe,
//         "my_interest_accepted": myInterestAccepted,
//         "my_request_approved": myRequestApproved,
//         "viewed_by_me": viewedByMe,
//         "shortlisted_by_me": shortlistedByMe,
//         "interest_you_received": interestYouReceived,
//         "request_you_received": requestYouReceived,
//         "interest_sent": interestSent,
//         "request_sent": requestSent,
//       };
// }

// class DailyMatch {
//   int id;
//   String profileId;
//   String name;
//   bool isNameHidden;
//   int age;
//   String? height;
//   String profession;
//   String city;
//   String motherTongue;
//   String? community;
//   String location;
//   String? imageUrl;
//   bool isPhotoHidden;
//   int photoCount;
//   bool isVerified;
//   bool isFeatured;
//   bool isPaidMember;
//   bool isOnline;
//   String lastSeen;
//   bool isShortlisted;
//   int? interestStatus;
//   bool alreadyConnected;
//   Privacy privacy;

//   DailyMatch({
//     required this.id,
//     required this.profileId,
//     required this.name,
//     required this.isNameHidden,
//     required this.age,
//     required this.height,
//     required this.profession,
//     required this.city,
//     required this.motherTongue,
//     required this.community,
//     required this.location,
//     required this.imageUrl,
//     required this.isPhotoHidden,
//     required this.photoCount,
//     required this.isVerified,
//     required this.isFeatured,
//     required this.isPaidMember,
//     required this.isOnline,
//     required this.lastSeen,
//     required this.isShortlisted,
//     required this.interestStatus,
//     required this.alreadyConnected,
//     required this.privacy,
//   });

//   factory DailyMatch.fromJson(Map<String, dynamic> json) => DailyMatch(
//         id: json["id"],
//         profileId: json["profile_id"],
//         name: json["name"],
//         isNameHidden: json["is_name_hidden"],
//         age: json["age"],
//         height: json["height"],
//         profession: json["profession"],
//         city: json["city"],
//         motherTongue: json["mother_tongue"],
//         community: json["community"],
//         location: json["location"],
//         imageUrl: json["image_url"],
//         isPhotoHidden: json["is_photo_hidden"],
//         photoCount: json["photo_count"],
//         isVerified: json["is_verified"],
//         isFeatured: json["is_featured"],
//         isPaidMember: json["is_paid_member"],
//         isOnline: json["is_online"],
//         lastSeen: json["last_seen"],
//         isShortlisted: json["is_shortlisted"],
//         interestStatus: json["interest_status"],
//         alreadyConnected: json["already_connected"],
//         privacy: Privacy.fromJson(json["privacy"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "profile_id": profileId,
//         "name": name,
//         "is_name_hidden": isNameHidden,
//         "age": age,
//         "height": height,
//         "profession": profession,
//         "city": city,
//         "mother_tongue": motherTongue,
//         "community": community,
//         "location": location,
//         "image_url": imageUrl,
//         "is_photo_hidden": isPhotoHidden,
//         "photo_count": photoCount,
//         "is_verified": isVerified,
//         "is_featured": isFeatured,
//         "is_paid_member": isPaidMember,
//         "is_online": isOnline,
//         "last_seen": lastSeen,
//         "is_shortlisted": isShortlisted,
//         "interest_status": interestStatus,
//         "already_connected": alreadyConnected,
//         "privacy": privacy.toJson(),
//       };
// }

// class Privacy {
//   bool hideName;
//   bool hidePhoto;
//   bool hideHoroscope;
//   bool hideMobile;
//   bool canViewName;
//   bool canViewPhoto;
//   bool canViewHoroscope;
//   bool canViewMobile;

//   Privacy({
//     required this.hideName,
//     required this.hidePhoto,
//     required this.hideHoroscope,
//     required this.hideMobile,
//     required this.canViewName,
//     required this.canViewPhoto,
//     required this.canViewHoroscope,
//     required this.canViewMobile,
//   });

//   factory Privacy.fromJson(Map<String, dynamic> json) => Privacy(
//         hideName: json["hide_name"],
//         hidePhoto: json["hide_photo"],
//         hideHoroscope: json["hide_horoscope"],
//         hideMobile: json["hide_mobile"],
//         canViewName: json["can_view_name"],
//         canViewPhoto: json["can_view_photo"],
//         canViewHoroscope: json["can_view_horoscope"],
//         canViewMobile: json["can_view_mobile"],
//       );

//   Map<String, dynamic> toJson() => {
//         "hide_name": hideName,
//         "hide_photo": hidePhoto,
//         "hide_horoscope": hideHoroscope,
//         "hide_mobile": hideMobile,
//         "can_view_name": canViewName,
//         "can_view_photo": canViewPhoto,
//         "can_view_horoscope": canViewHoroscope,
//         "can_view_mobile": canViewMobile,
//       };
// }

// class Messages {
//   int unreadCount;

//   Messages({required this.unreadCount});

//   factory Messages.fromJson(Map<String, dynamic> json) =>
//       Messages(unreadCount: _int(json["unread_count"]));

//   Map<String, dynamic> toJson() => {
//         "unread_count": unreadCount,
//       };
// }

// class Profile {
//   int id;
//   String name;
//   String initial;
//   String profileId;
//   String? imageUrl;
//   bool isPremium;

//   Profile({
//     required this.id,
//     required this.name,
//     required this.initial,
//     required this.profileId,
//     required this.imageUrl,
//     required this.isPremium,
//   });

//   factory Profile.fromJson(Map<String, dynamic> json) {
//     final name = _str(json["name"]);
//     final image = _str(json["image_url"]).trim();
//     return Profile(
//       id: _int(json["id"]),
//       name: name,
//       initial: _str(
//           json["initial"], name.isNotEmpty ? name[0].toUpperCase() : ''),
//       profileId: _str(json["profile_id"]),
//       // Empty string from the API means "no photo".
//       imageUrl: image.isEmpty ? null : image,
//       isPremium: _bool(json["is_premium"]),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//         "id": id,
//         "name": name,
//         "initial": initial,
//         "profile_id": profileId,
//         "image_url": imageUrl,
//         "is_premium": isPremium,
//       };
// }

// class ProfileCompletion {
//   int percentage;
//   List<String> incompleteSections;

//   ProfileCompletion({
//     required this.percentage,
//     required this.incompleteSections,
//   });

//   factory ProfileCompletion.fromJson(Map<String, dynamic> json) =>
//       ProfileCompletion(
//         percentage: _int(json["percentage"]),
//         incompleteSections: [
//           for (final x in (json["incomplete_sections"] as List? ?? const []))
//             if (x != null) x.toString(),
//         ],
//       );

//   Map<String, dynamic> toJson() => {
//         "percentage": percentage,
//         "incomplete_sections":
//             List<dynamic>.from(incompleteSections.map((x) => x)),
//       };
// }

// class Recommendations {
//   String title;
//   String subtitle;
//   bool hasPartnerPreferences;
//   List<MatchProfile> profiles;

//   Recommendations({
//     required this.title,
//     required this.subtitle,
//     required this.hasPartnerPreferences,
//     required this.profiles,
//   });

//   factory Recommendations.fromJson(Map<String, dynamic> json) =>
//       Recommendations(
//         title: _str(json["title"]),
//         subtitle: _str(json["subtitle"]),
//         hasPartnerPreferences: _bool(json["has_partner_preferences"]),
//         profiles: _profiles(json["profiles"]),
//       );
// }

// class Stats {
//   int interestReceived;
//   int interestAccepted;
//   int contactsViewed;

//   Stats({
//     required this.interestReceived,
//     required this.interestAccepted,
//     required this.contactsViewed,
//   });

//   factory Stats.fromJson(Map<String, dynamic> json) => Stats(
//         interestReceived: _int(json["interest_received"]),
//         interestAccepted: _int(json["interest_accepted"]),
//         contactsViewed: _int(json["contacts_viewed"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "interest_received": interestReceived,
//         "interest_accepted": interestAccepted,
//         "contacts_viewed": contactsViewed,
//       };
// }

// class Subscription {
//   bool isPremium;
//   String planName;

//   Subscription({
//     required this.isPremium,
//     required this.planName,
//   });

//   factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
//         isPremium: _bool(json["is_premium"]),
//         planName: _str(json["plan_name"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "is_premium": isPremium,
//         "plan_name": planName,
//       };
// }














import 'dart:convert';

import 'package:vivahbharath_app/model/match_profile.dart';

DashboardModel dashboardModelFromJson(String str) =>
    DashboardModel.fromJson(json.decode(str));

String dashboardModelToJson(DashboardModel data) =>
    json.encode(data.toJson());

class DashboardModel {
  final String? greeting;
  final Profile? profile;
  final ProfileCompletion? profileCompletion;
  final Stats? stats;
  final ActivityCounts? activityCounts;
  final Messages? notifications;
  final Messages? messages;
  final Subscription? subscription;
  final Recommendations? recommendations;
  final List<MatchProfile> dailyMatches;
  final List<MatchProfile> newMatches;
  final List<MatchProfile> premiumMatches;
  final List<MatchProfile> recentVisited;
  final List<MatchProfile> fromYourSearch;

  DashboardModel({
    this.greeting,
    this.profile,
    this.profileCompletion,
    this.stats,
    this.activityCounts,
    this.notifications,
    this.messages,
    this.subscription,
    this.recommendations,
    this.dailyMatches = const [],
    this.newMatches = const [],
    this.premiumMatches = const [],
    this.recentVisited = const [],
    this.fromYourSearch = const [],
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) =>
      DashboardModel(
        greeting: json["greeting"],
        profile: json["profile"] == null
            ? null
            : Profile.fromJson(json["profile"]),
        profileCompletion: json["profile_completion"] == null
            ? null
            : ProfileCompletion.fromJson(json["profile_completion"]),
        stats: json["stats"] == null
            ? null
            : Stats.fromJson(json["stats"]),
        activityCounts: json["activity_counts"] == null
            ? null
            : ActivityCounts.fromJson(json["activity_counts"]),
        notifications: json["notifications"] == null
            ? null
            : Messages.fromJson(json["notifications"]),
        messages: json["messages"] == null
            ? null
            : Messages.fromJson(json["messages"]),
        subscription: json["subscription"] == null
            ? null
            : Subscription.fromJson(json["subscription"]),
        recommendations: json["recommendations"] == null
            ? null
            : Recommendations.fromJson(json["recommendations"]),
        dailyMatches: json["daily_matches"] == null
            ? []
            : List<MatchProfile>.from(
                json["daily_matches"].map((x) => MatchProfile.fromJson(x))),
        newMatches: json["new_matches"] == null
            ? []
            : List<MatchProfile>.from(
                json["new_matches"].map((x) => MatchProfile.fromJson(x))),
        premiumMatches: json["premium_matches"] == null
            ? []
            : List<MatchProfile>.from(
                json["premium_matches"].map((x) => MatchProfile.fromJson(x))),
        recentVisited: json["recent_visited"] == null
            ? []
            : List<MatchProfile>.from(
                json["recent_visited"].map((x) => MatchProfile.fromJson(x))),
        fromYourSearch: json["from_your_search"] == null
            ? []
            : List<MatchProfile>.from(
                json["from_your_search"].map((x) => MatchProfile.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "greeting": greeting,
        "profile": profile?.toJson(),
        "profile_completion": profileCompletion?.toJson(),
        "stats": stats?.toJson(),
        "activity_counts": activityCounts?.toJson(),
        "notifications": notifications?.toJson(),
        "messages": messages?.toJson(),
        "subscription": subscription?.toJson(),
        "recommendations": recommendations?.toJson(),
        // Profile lists (MatchProfile) are app-side cards and are not serialised.
      };
}

class ActivityCounts {
  final int? whoViewedMe;
  final int? shortlistedMe;
  final int? myInterestAccepted;
  final int? myRequestApproved;
  final int? viewedByMe;
  int? shortlistedByMe; // updated locally when the member (un)shortlists
  final int? interestYouReceived;
  final int? requestYouReceived;
  final int? interestSent;
  final int? requestSent;

  ActivityCounts({
    this.whoViewedMe,
    this.shortlistedMe,
    this.myInterestAccepted,
    this.myRequestApproved,
    this.viewedByMe,
    this.shortlistedByMe,
    this.interestYouReceived,
    this.requestYouReceived,
    this.interestSent,
    this.requestSent,
  });

  factory ActivityCounts.fromJson(Map<String, dynamic> json) =>
      ActivityCounts(
        whoViewedMe: json["who_viewed_me"],
        shortlistedMe: json["shortlisted_me"],
        myInterestAccepted: json["my_interest_accepted"],
        myRequestApproved: json["my_request_approved"],
        viewedByMe: json["viewed_by_me"],
        shortlistedByMe: json["shortlisted_by_me"],
        interestYouReceived: json["interest_you_received"],
        requestYouReceived: json["request_you_received"],
        interestSent: json["interest_sent"],
        requestSent: json["request_sent"],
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
  final int? id;
  final String? profileId;
  final String? name;
  final bool? isNameHidden;
  final int? age;
  final String? height;
  final String? profession;
  final String? city;
  final String? motherTongue;
  final String? community;
  final String? location;
  final String? imageUrl;
  final bool? isPhotoHidden;
  final int? photoCount;
  final bool? isVerified;
  final bool? isFeatured;
  final bool? isPaidMember;
  final bool? isOnline;
  final String? lastSeen;
  final bool? isShortlisted;
  final int? interestStatus;
  final bool? alreadyConnected;
  final InterestButton? interestButton;
  final bool? isAwaitingResponse;
  final Requests? requests;
  final Privacy? privacy;
  final bool? emailVerify;
  final bool? mobileVerify;
  final List<TrustBadge>? trustBadges;

  DailyMatch({
    this.id,
    this.profileId,
    this.name,
    this.isNameHidden,
    this.age,
    this.height,
    this.profession,
    this.city,
    this.motherTongue,
    this.community,
    this.location,
    this.imageUrl,
    this.isPhotoHidden,
    this.photoCount,
    this.isVerified,
    this.isFeatured,
    this.isPaidMember,
    this.isOnline,
    this.lastSeen,
    this.isShortlisted,
    this.interestStatus,
    this.alreadyConnected,
    this.interestButton,
    this.isAwaitingResponse,
    this.requests,
    this.privacy,
    this.emailVerify,
    this.mobileVerify,
    this.trustBadges,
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
        interestButton: json["interest_button"] == null
            ? null
            : InterestButton.fromJson(json["interest_button"]),
        isAwaitingResponse: json["is_awaiting_response"],
        requests: json["requests"] == null
            ? null
            : Requests.fromJson(json["requests"]),
        privacy: json["privacy"] == null
            ? null
            : Privacy.fromJson(json["privacy"]),
        emailVerify: json["email_verify"],
        mobileVerify: json["mobile_verify"],
        trustBadges: json["trust_badges"] == null
            ? []
            : List<TrustBadge>.from(
                json["trust_badges"].map((x) => TrustBadge.fromJson(x))),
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
        "interest_button": interestButton?.toJson(),
        "is_awaiting_response": isAwaitingResponse,
        "requests": requests?.toJson(),
        "privacy": privacy?.toJson(),
        "email_verify": emailVerify,
        "mobile_verify": mobileVerify,
        "trust_badges": trustBadges?.map((x) => x.toJson()).toList() ?? [],
      };
}

class InterestButton {
  final String? state;
  final String? label;
  final String? action;
  final bool? isDisabled;
  final int? receivedInterestId;

  InterestButton({
    this.state,
    this.label,
    this.action,
    this.isDisabled,
    this.receivedInterestId,
  });

  factory InterestButton.fromJson(Map<String, dynamic> json) =>
      InterestButton(
        state: json["state"],
        label: json["label"],
        action: json["action"],
        isDisabled: json["is_disabled"],
        receivedInterestId: json["received_interest_id"],
      );

  Map<String, dynamic> toJson() => {
        "state": state,
        "label": label,
        "action": action,
        "is_disabled": isDisabled,
        "received_interest_id": receivedInterestId,
      };
}

class Privacy {
  final bool? hideName;
  final bool? hidePhoto;
  final bool? hideHoroscope;
  final bool? hideMobile;
  final bool? canViewName;
  final bool? canViewPhoto;
  final bool? canViewHoroscope;
  final bool? canViewMobile;

  Privacy({
    this.hideName,
    this.hidePhoto,
    this.hideHoroscope,
    this.hideMobile,
    this.canViewName,
    this.canViewPhoto,
    this.canViewHoroscope,
    this.canViewMobile,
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

class Requests {
  final Horoscope? name;
  final Horoscope? photo;
  final Horoscope? number;
  final Horoscope? horoscope;

  Requests({
    this.name,
    this.photo,
    this.number,
    this.horoscope,
  });

  factory Requests.fromJson(Map<String, dynamic> json) => Requests(
        name: json["name"] == null ? null : Horoscope.fromJson(json["name"]),
        photo: json["photo"] == null ? null : Horoscope.fromJson(json["photo"]),
        number: json["number"] == null ? null : Horoscope.fromJson(json["number"]),
        horoscope: json["horoscope"] == null
            ? null
            : Horoscope.fromJson(json["horoscope"]),
      );

  Map<String, dynamic> toJson() => {
        "name": name?.toJson(),
        "photo": photo?.toJson(),
        "number": number?.toJson(),
        "horoscope": horoscope?.toJson(),
      };
}

class Horoscope {
  final int? status;
  final String? label;
  final bool? isSent;

  Horoscope({
    this.status,
    this.label,
    this.isSent,
  });

  factory Horoscope.fromJson(Map<String, dynamic> json) => Horoscope(
        status: json["status"],
        label: json["label"],
        isSent: json["is_sent"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "label": label,
        "is_sent": isSent,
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

class Messages {
  final int? unreadCount;

  Messages({this.unreadCount});

  factory Messages.fromJson(Map<String, dynamic> json) =>
      Messages(unreadCount: json["unread_count"]);

  Map<String, dynamic> toJson() => {
        "unread_count": unreadCount,
      };
}

class Profile {
  final int? id;
  final String? name;
  final String? initial;
  final String? profileId;
  final String? imageUrl;
  final bool? isPremium;
  final bool? emailVerify;
  final bool? mobileVerify;
  final List<TrustBadge>? trustBadges;

  Profile({
    this.id,
    this.name,
    this.initial,
    this.profileId,
    this.imageUrl,
    this.isPremium,
    this.emailVerify,
    this.mobileVerify,
    this.trustBadges,
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
        id: json["id"],
        name: json["name"],
        initial: json["initial"],
        profileId: json["profile_id"],
        imageUrl: json["image_url"],
        isPremium: json["is_premium"],
        emailVerify: json["email_verify"],
        mobileVerify: json["mobile_verify"],
        trustBadges: json["trust_badges"] == null
            ? []
            : List<TrustBadge>.from(
                json["trust_badges"].map((x) => TrustBadge.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "initial": initial,
        "profile_id": profileId,
        "image_url": imageUrl,
        "is_premium": isPremium,
        "email_verify": emailVerify,
        "mobile_verify": mobileVerify,
        "trust_badges": trustBadges?.map((x) => x.toJson()).toList() ?? [],
      };
}

class ProfileCompletion {
  final int? percentage;
  final List<String>? incompleteSections;

  ProfileCompletion({
    this.percentage,
    this.incompleteSections,
  });

  factory ProfileCompletion.fromJson(Map<String, dynamic> json) =>
      ProfileCompletion(
        percentage: json["percentage"],
        incompleteSections: json["incomplete_sections"] == null
            ? []
            : List<String>.from(json["incomplete_sections"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "percentage": percentage,
        "incomplete_sections": incompleteSections ?? [],
      };
}

class Recommendations {
  final String? title;
  final String? subtitle;
  final bool? hasPartnerPreferences;
  final List<MatchProfile> profiles;

  Recommendations({
    this.title,
    this.subtitle,
    this.hasPartnerPreferences,
    this.profiles = const [],
  });

  factory Recommendations.fromJson(Map<String, dynamic> json) =>
      Recommendations(
        title: json["title"],
        subtitle: json["subtitle"],
        hasPartnerPreferences: json["has_partner_preferences"],
        profiles: json["profiles"] == null
            ? []
            : List<MatchProfile>.from(
                json["profiles"].map((x) => MatchProfile.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "subtitle": subtitle,
        "has_partner_preferences": hasPartnerPreferences,
      };
}

class Stats {
  final int? interestReceived;
  final int? interestAccepted;
  final int? contactsViewed;

  Stats({
    this.interestReceived,
    this.interestAccepted,
    this.contactsViewed,
  });

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        interestReceived: json["interest_received"],
        interestAccepted: json["interest_accepted"],
        contactsViewed: json["contacts_viewed"],
      );

  Map<String, dynamic> toJson() => {
        "interest_received": interestReceived,
        "interest_accepted": interestAccepted,
        "contacts_viewed": contactsViewed,
      };
}

class Subscription {
  final bool? isPremium;
  final String? planName;

  Subscription({
    this.isPremium,
    this.planName,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) =>
      Subscription(
        isPremium: json["is_premium"],
        planName: json["plan_name"],
      );

  Map<String, dynamic> toJson() => {
        "is_premium": isPremium,
        "plan_name": planName,
      };
}
