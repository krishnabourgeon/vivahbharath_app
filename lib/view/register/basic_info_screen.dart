import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/function.dart';
import 'package:vivahbharath_app/provider/register_provider.dart';
import 'package:vivahbharath_app/services/register_helpers.dart';
import 'package:vivahbharath_app/services/validation_helper.dart';
import 'package:vivahbharath_app/view/register/community_location_screen.dart';
import 'package:vivahbharath_app/view/register/sign_up_data.dart';
import 'package:vivahbharath_app/view/register/sign_up_widget.dart';

class BasicInfoScreen extends StatefulWidget {
  BasicInfoScreen({super.key, SignUpData? data}) : data = data ?? SignUpData();

  final SignUpData data;

  @override
  State<BasicInfoScreen> createState() => _BasicInfoScreenState();
}

class _BasicInfoScreenState extends State<BasicInfoScreen> {
  SignUpData get d => widget.data;

  late final _dobCtrl = TextEditingController(text: _formatDate(d.dob));
  late final _emailCtrl = TextEditingController(text: d.email);
  late final _passCtrl = TextEditingController(text: d.password);
  late final _confirmCtrl = TextEditingController(text: d.password);

  bool _busy = false;
  List<Opt> _genders = [];

  @override
  void initState() {
    super.initState();
    CommonFunctions.afterInit(_loadGenders);
  }

  @override
  void dispose() {
    _dobCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadGenders() async {
    final rp = context.read<RegisterProvider>();
    setState(() => _busy = true);
    await rp.getGenders();
    if (!mounted) return;
    final list = (rp.genderModel?.genders ?? [])
        .map((e) => Opt(e.id, e.name))
        .toList();
    setState(() {
      _genders = list;
      // If the signup step already gave us a gender, it's fixed: select it
      // and don't let the user change it here.
      _lockedGender = list.nameOf(rp.signupModel?.genderId);
      d.gender = _lockedGender ?? list.match(d.gender) ?? d.gender;
      _busy = false;
    });
  }

  /// Gender name from the signup step's gender id; when set, the gender
  /// field is shown read-only.
  String? _lockedGender;

  static String _formatDate(DateTime? date) {
    if (date == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}-${two(date.month)}-${date.year}';
  }

  /// dd-MM-yyyy (PHP "d-m-Y"), the format the API expects.
  static String _apiDate(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(date.day)}-${two(date.month)}-${date.year}';
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final latest = DateTime(now.year - 18, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: d.dob ?? latest,
      firstDate: DateTime(now.year - 80),
      lastDate: latest,
    );
    if (picked == null) return;
    setState(() {
      d.dob = picked;
      _dobCtrl.text = _formatDate(picked);
    });
  }

  Future<void> _onContinue() async {
    FocusScope.of(context).unfocus();
    if (_busy) return;
    d.email = _emailCtrl.text.trim();
    d.password = _passCtrl.text;

    final rp = context.read<RegisterProvider>();
    final genderId = _lockedGender != null
        ? rp.signupModel?.genderId
        : _genders.idOf(d.gender) ?? rp.signupModel?.genderId;

    if (genderId == null) return showMsg('Please select your gender');
    if (d.dob == null) return showMsg('Please select your date of birth');
    final emailErr = ValidationHelperClass.validateEmail(d.email);
    if (emailErr != null) return showMsg(emailErr);
    if (d.password.length < 8 || d.password.length > 20) {
      return showMsg('Password must be 8–20 characters');
    }
    if (d.password != _confirmCtrl.text) {
      return showMsg('Passwords do not match');
    }

    setState(() => _busy = true);
    final ok = await rp.basicInfo(
      d.email,
      d.password,
      _confirmCtrl.text,
      _apiDate(d.dob!),
      genderId,
    );
    if (!mounted) return;
    setState(() => _busy = false);

    if (!ok) {
      return showMsg(
        rp.basicInfoError ?? 'Something went wrong. Please try again',
      );
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CommunityLocationScreen(data: d)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BusyOverlay(
      busy: _busy,
      child: SignUpScaffold(
        step: 1,
        title: 'Basic information',
        subtitle: "Let's start with the essentials for your profile.",
        primaryLabel: 'Continue',
        onPrimary: _onContinue,
        children: [
          FormCard(
            title: 'About you',
            children: [
              LabeledField(
                label: 'Gender',
                required: true,
                child: ChoiceChips(
                  // All genders are always listed; when the signup step
                  // already set one, it's shown selected and can't be changed.
                  options: _genders.isEmpty
                      ? const ['Male', 'Female']
                      : _genders.names,
                  enabled: _lockedGender == null,
                  isSelected: (o) => o == d.gender,
                  onTap: (o) {
                    if (_lockedGender != null) return;
                    setState(() => d.gender = o);
                  },
                ),
              ),
              LabeledField(
                label: 'Date of birth',
                required: true,
                child: AppTextInput(
                  controller: _dobCtrl,
                  hint: 'DD-MM-YYYY',
                  readOnly: true,
                  onTap: _pickDob,
                ),
              ),
              LabeledField(
                label: 'Email',
                required: true,
                helper: "We'll send your account updates here",
                child: AppTextInput(
                  controller: _emailCtrl,
                  hint: 'you@example.com',
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
            ],
          ),
          FormCard(
            title: 'Create a password',
            children: [
              LabeledField(
                label: 'Password',
                required: true,
                helper: 'Use 8–20 characters, e.g. Abcdefgh',
                child: PasswordInput(controller: _passCtrl),
              ),
              LabeledField(
                label: 'Confirm password',
                required: true,
                child: PasswordInput(controller: _confirmCtrl, isConfirm: true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
