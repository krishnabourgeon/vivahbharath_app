import 'package:flutter/material.dart';
import 'package:vivahbharath_app/services/search_options.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';
import 'package:vivahbharath_app/view/dashboard/matche_screen.dart';
import 'package:vivahbharath_app/view/dashboard/search_screen.dart';

const _kYesNo = ['Yes', 'No'];

/// Empty preferences. Values are a `String` (single picks, ranges, Yes/No)
/// or a `Set<String>` (multi-selects):
///
/// * Basic: `ageFrom`/`ageTo`, `heightFrom`/`heightTo` ("170 cm"),
///   `weightFrom`/`weightTo` ("60 kg"), `marital`, `disability`, `surgery`,
///   `familyStatus`, `bodyType`, `skinTone`, `familyType`, `foodType`,
///   `drinking`, `smoking`
/// * Religious: `religion`, `caste`, `gotra`
/// * Location: `country`, `state`, `city`
/// * Education & Professional: `education`, `employment`, `occupation`,
///   `currency`, `salary`, `languages`, `familyProperty`
///
/// Option ids for the API: `SearchOptions.instance.idsOf(storeKey, names)`.
Map<String, Object?> emptyPartnerPreferences() => {
      'ageFrom': null,
      'ageTo': null,
      'heightFrom': null,
      'heightTo': null,
      'weightFrom': null,
      'weightTo': null,
      'marital': <String>{},
      'disability': 'No',
      'surgery': null,
      'familyStatus': <String>{},
      'bodyType': <String>{},
      'skinTone': <String>{},
      'familyType': <String>{},
      'foodType': <String>{},
      'drinking': null,
      'smoking': null,
      'religion': <String>{},
      'caste': <String>{},
      'gotra': <String>{},
      'country': <String>{},
      'state': <String>{},
      'city': <String>{},
      'education': <String>{},
      'employment': <String>{},
      'occupation': <String>{},
      'currency': null,
      'salary': <String>{},
      'languages': <String>{},
      'familyProperty': <String>{},
    };

class PartnerPreferencesScreen extends StatefulWidget {
  const PartnerPreferencesScreen({
    super.key,
    this.initial,
    this.onSave,
    this.showBottomNav = true,
  });

  /// Saved preferences to start from (keys: see [emptyPartnerPreferences]).
  final Map<String, Object?>? initial;

  /// TODO: send to the partner preference API once it exists.
  final Future<void> Function(Map<String, Object?> prefs)? onSave;
  final bool showBottomNav;

  @override
  State<PartnerPreferencesScreen> createState() =>
      _PartnerPreferencesScreenState();
}

class _PartnerPreferencesScreenState extends State<PartnerPreferencesScreen>
    with ApiOptionsState {
  late Map<String, Object?> _saved = {
    ...emptyPartnerPreferences(),
    ..._clone(widget.initial ?? const {}),
  };
  late Map<String, Object?> _p = _clone(_saved);
  bool _saving = false;

  /// Form key → API list (see SearchOptions). Dependent lists get a
  /// `pref.` key so they don't clash with the Search screen's.
  static const _sources = {
    'marital': 'marital',
    'familyStatus': 'familyStatus',
    'bodyType': 'bodyType',
    'skinTone': 'skinTone',
    'familyType': 'familyType',
    'foodType': 'foodType',
    'drinking': 'drinking',
    'smoking': 'smoking',
    'religion': 'religion',
    'caste': 'pref.caste',
    'gotra': 'gotra',
    'country': 'country',
    'state': 'pref.state',
    'city': 'pref.city',
    'education': 'education',
    'employment': 'employment',
    'occupation': 'occupation',
    'currency': 'currency',
    'salary': 'pref.salary',
    'languages': 'languages',
    'familyProperty': 'familyProperty',
  };

  static const _deps = {
    'caste': ('caste', 'religion'),
    'state': ('state', 'country'),
    'city': ('city', 'state'),
    'salary': ('salary', 'currency'),
  };

  static const _parentLabels = {
    'caste': 'Religion',
    'state': 'Country',
    'city': 'State',
    'salary': 'Salary currency',
  };

  @override
  Map<String, String> get optionSources => _sources;

  @override
  Map<String, (String, String)> get optionDeps => _deps;

  @override
  Object? optionValue(String key) => _p[key];

  @override
  void setOptionValue(String key, Object? value) => _p[key] = value;

  static Map<String, Object?> _clone(Map<String, Object?> m) => {
        for (final e in m.entries)
          e.key: e.value is Set<String> ? {...(e.value as Set<String>)} : e.value,
      };

  void _set(String k, Object? v) {
    setState(() => _p[k] = v);
    optionPicked(k);
  }
  Set<String> _multi(String k) => (_p[k] as Set<String>?) ?? <String>{};
  String? _single(String k) => _p[k] as String?;

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(msg, style: const TextStyle(fontSize: 13)),
      ));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.onSave?.call(_clone(_p));
      if (!mounted) return;
      setState(() => _saved = _clone(_p));
      _snack('Partner preferences saved');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _reset() {
    setState(() => _p = _clone(_saved));
    syncOptionValues();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBottom,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.bgTop, AppColors.bgBottom],
            stops: [0, 0.4],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SearchTopBar(title: 'Partner Preferences'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    _intro(),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Basic preferences',
                      icon: Icons.person_outline_rounded,
                      iconName: 'basic',
                      tint: AppColors.blueTint,
                      accent: AppColors.link,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _range('Age', 'ageFrom', 'ageTo', kAgeOptions, ' yrs'),
                          _range('Height', 'heightFrom', 'heightTo', kHeightOptions, ''),
                          _range('Weight', 'weightFrom', 'weightTo', kWeightOptions, ''),
                          _multiField('Marital status', 'marital'),
                          _singleField('Disability status', 'disability', options: _kYesNo),
                          const FieldLabel(
                              'Are you preferring persons who have undergone major surgery or organ transplantation?'),
                          RadioRow(
                            options: _kYesNo,
                            value: _single('surgery'),
                            onChanged: (v) => _set('surgery', v),
                          ),
                          const SizedBox(height: 12),
                          _multiField('Family status', 'familyStatus'),
                          _multiField('Body type', 'bodyType'),
                          _multiField('Body skin tone', 'skinTone'),
                          _multiField('Family type', 'familyType'),
                          _multiField('Food type', 'foodType'),
                          _singleField('Drinking habits', 'drinking'),
                          _singleField('Smoking habits', 'smoking', last: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Religious details',
                      icon: Icons.temple_hindu_outlined,
                      iconName: 'family',
                      tint: const Color(0xFFFBF0EE),
                      accent: AppColors.coral,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _multiField('Religion', 'religion'),
                          _multiField('Caste', 'caste'),
                          _multiField('Gotra', 'gotra', last: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Location',
                      icon: Icons.location_on_outlined,
                      iconName: 'location',
                      tint: const Color(0xFFF1EEF9),
                      accent: AppColors.purple,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _multiField('Country', 'country'),
                          _multiField('State', 'state'),
                          _multiField('City', 'city', last: true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SectionCard(
                      title: 'Education & professional',
                      icon: Icons.school_outlined,
                      iconName: 'education',
                      tint: AppColors.cream,
                      accent: AppColors.brown,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _multiField('Qualification', 'education'),
                          _multiField('Employment type', 'employment'),
                          _multiField('Occupation', 'occupation'),
                          _singleField('Salary currency', 'currency'),
                          _multiField('Salary', 'salary'),
                          _multiField('Languages known', 'languages'),
                          _multiField('Family property', 'familyProperty', last: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border:
                      Border(top: BorderSide(color: AppColors.blueTintBorder)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: PillButton(
                        label: 'Reset',
                        icon: matchIcon(Icons.restart_alt_rounded, 'reset',
                            size: 17, color: AppColors.textMuted),
                        foreground: AppColors.textMuted,
                        background: Colors.white,
                        borderColor: AppColors.fieldBorder,
                        onTap: _reset,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: PillButton(
                        label: _saving ? 'Saving…' : 'Save preferences',
                        icon: matchIcon(Icons.check_rounded, 'check',
                            size: 18, color: Colors.white),
                        foreground: Colors.white,
                        gradient: kTealGradient,
                        onTap: _saving ? null : _save,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _intro() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealB, AppColors.tealC],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.sparkleGold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: matchIcon(Icons.favorite_rounded, 'heart',
                size: 22, color: AppColors.goldDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Who you're looking for",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'We use these to choose your matches. Leave a field empty if it doesn’t matter to you.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _range(String label, String fromKey, String toKey, List<String> opts,
      String suffix) {
    final from = _single(fromKey);
    final to = _single(toKey);
    final fromIdx = from == null ? 0 : opts.indexOf(from).clamp(0, opts.length - 1);
    final toIdx =
        to == null ? opts.length - 1 : opts.indexOf(to).clamp(0, opts.length - 1);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(label),
          Row(
            children: [
              Expanded(
                child: SelectField(
                  hint: 'From',
                  title: '$label from',
                  options: opts.sublist(0, toIdx + 1),
                  value: from,
                  onChanged: (v) => _set(fromKey, v),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('to',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ),
              Expanded(
                child: SelectField(
                  hint: 'To',
                  title: '$label to',
                  options: opts.sublist(fromIdx),
                  value: to,
                  onChanged: (v) => _set(toKey, v),
                ),
              ),
              if (suffix.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(suffix.trim(),
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textMuted)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Options for [key]: [fixed] when given, else the API list. Returns null
  /// (and [placeholder] shows instead) while an API list is empty.
  List<String>? _options(String key, List<String>? fixed) {
    if (fixed != null) return fixed;
    if (optionsFor(key).isEmpty) return null;
    return optionsFor(key);
  }

  Widget _placeholder(String key) => OptionsPlaceholderField(
        text: emptyOptionsText(key, parentLabel: _parentLabels[key]) ??
            'No options available',
        loading: optionsLoading(key),
      );

  Widget _multiField(String label, String key,
      {List<String>? options, bool last = false}) {
    final opts = _options(key, options);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(label),
          if (opts == null)
            _placeholder(key)
          else
            MultiSelectField(
              hint: 'Any',
              title: label,
              options: opts,
              values: _multi(key),
              onChanged: (v) => _set(key, v),
            ),
        ],
      ),
    );
  }

  Widget _singleField(String label, String key,
      {List<String>? options, bool last = false}) {
    final opts = _options(key, options);
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(label),
          if (opts == null)
            _placeholder(key)
          else
            SelectField(
              hint: 'Any',
              title: label,
              options: opts,
              value: _single(key),
              onChanged: (v) => _set(key, v),
            ),
        ],
      ),
    );
  }
}
