import 'package:flutter/material.dart' show TimeOfDay;
import 'package:vivahbharath_app/model/get_my_profile_model.dart';

/// Display helpers for the logged-in member's `my-profile` response.
extension MyProfileView on Data {
  /// Main photo URL, else the first photo, else null.
  String? get photoUrl {
    final list = (images ?? const <Image>[])
        .where((i) => (i.imageUrl ?? '').trim().isNotEmpty)
        .toList();
    if (list.isEmpty) return null;
    return list
        .firstWhere((i) => i.mainImage == true, orElse: () => list.first)
        .imageUrl;
  }

  /// 0.0 – 1.0
  double get completionFraction =>
      ((profileCompletion ?? 0).clamp(0, 100)) / 100;

  /// The map shape used by [ProfileHeaderCard] and [EditProfileScreen].
  Map<String, Object?> toProfileMap() {
    final b = basicDetails;
    final f = familyDetails;
    final h = horoscopeDetails;
    final p = professionalDetails;
    final r = religiousDetails;
    final l = locationDetails;

    final map = <String, Object?>{
      'name': name,
      'createdFor': 'Myself',
      'phone': _s(mobileNumber),
      'phoneVerified': mobileVerify == true,
      'email': _s(email),
      'photoUrl': photoUrl,
      // Basic
      'about': _s(b?.about),
      'gender': _s(b?.gender),
      'dob': b?.dob,
      'height': _s(b?.height),
      'weight': _s(b?.weight),
      'marital': _s(b?.maritalStatus),
      'children': b?.childCount?.toString(),
      'diet': _s(b?.diet),
      'smoking': _s(b?.smoking),
      'drinking': _s(b?.drinking),
      'pet': _yesNo(b?.pet),
      'hobbies': <String>{...?b?.hobbies},
      'languages': _set(b?.languages),
      // Physical
      'bodyType': _s(b?.bodyType),
      'skinType': _s(b?.skinType),
      'bloodGroup': _s(b?.bloodGroup),
      'surgery': _yesNo(b?.majorSurgery),
      'disability': _yesNo(b?.disability),
      // Religion
      'religion': _s(r?.religion),
      'caste': _s(r?.caste),
      'subCaste': _s(r?.subCaste),
      'gotra': _s(r?.gotra),
      'motherTongue': _s(r?.motherTongue),
      // Location
      'nativeCountry': _s(l?.nativeCountry),
      'nativeState': _s(l?.nativeState),
      'nativeCity': _s(l?.nativeDistrict),
      'permCountry': _s(l?.permanentCountry),
      'permState': _s(l?.permanentState),
      'permCity': _s(l?.permanentDistrict),
      'curCountry': _s(l?.currentCountry),
      'curState': _s(l?.currentState),
      'curCity': _s(l?.currentDistrict),
      // Career
      'qualification': _s(p?.education),
      'educationNote': _s(p?.educationDesc),
      'occupation': _s(p?.occupation),
      'workCountry': _s(p?.country),
      'workState': _s(p?.state),
      'workCity': _s(p?.district),
      'residential': _s(p?.residentialStatus),
      'income': _s(p?.incomeSlab),
      // Family
      'familyStatus': _s(f?.familyStatus),
      'familyType': _s(f?.familyType),
      'familyValues': _s(f?.familyValue),
      'familyProperty': _s(f?.familyPropertyValue),
      'totalMembers': f?.membersCount?.toString(),
      'fatherJob': _s(f?.fatherJob),
      'motherJob': _s(f?.motherJob),
      'brothers': f?.brotherCount ?? 0,
      'brothersMarried': _int(f?.brotherMarriedCount),
      'sisters': f?.sisterCount ?? 0,
      'sistersMarried': f?.sisterMarriedCount ?? 0,
      // Horoscope
      'horoDob': h?.dobHoroscope ?? b?.dob,
      'birthTime': _time(h?.birthTime),
      'birthPlace': _s(h?.birthPlace),
      'sudha': _yesNo(h?.sudhajathakam),
      'dosha': _yesNo(h?.doshajathakam),
      'starMatchOnly': _yesNo(h?.starMatch),
    };
    map.removeWhere((_, v) => v == null);
    return map;
  }
}

String? _s(String? v) {
  final t = v?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

String? _yesNo(bool? v) => v == null ? null : (v ? 'Yes' : 'No');

int _int(dynamic v) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0);

Set<String> _set(String? csv) => {
  for (final s in (csv ?? '').split(','))
    if (s.trim().isNotEmpty) s.trim(),
};

/// Parses "HH:mm", "HH:mm:ss" or "hh:mm AM".
TimeOfDay? _time(String? v) {
  final m = RegExp(
    r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp][Mm])?$',
  ).firstMatch((v ?? '').trim());
  if (m == null) return null;
  var hour = int.parse(m.group(1)!);
  final minute = int.parse(m.group(2)!);
  final ampm = m.group(3)?.toLowerCase();
  if (ampm == 'pm' && hour < 12) hour += 12;
  if (ampm == 'am' && hour == 12) hour = 0;
  if (hour > 23 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}
