import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/model/delete_reasons_model.dart';
import 'package:vivahbharath_app/provider/manage_account_provider.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';
import 'package:vivahbharath_app/view/dashboard/matche_screen.dart';
import 'package:vivahbharath_app/view/dashboard/search_screen.dart';
import 'package:vivahbharath_app/view/onboarding_screen.dart';


/// Where the forgot-password verification code is sent.
enum OtpChannel { mobile, email }

// /// Sample contact details — replace with the logged-in user's data from your API.
const kSampleAccountPhone = '+91 98765 40416';
const kSampleAccountEmail = 'ahvivah.user@gmail.com';

/// Manage Account: Change Password / Delete Account.
class ManageAccountScreen extends StatefulWidget {
  const ManageAccountScreen({
    super.key,
    this.initialTab = 0,
    this.showBottomNav = true,
    this.phone = kSampleAccountPhone,
    this.email = kSampleAccountEmail,
    this.onDeleteAccount,
    this.onHideProfile,
    this.onForgotPassword,
  });

  /// Account mobile number / email. Shown masked in the forgot-password flow.
  /// Pass null to hide that option.
  /// Change password and the forgot-current-password OTP flow call the APIs
  /// through [ManageAccountProvider].
  final String? phone;
  final String? email;

  /// 0 = Change Password, 1 = Delete Account.
  final int initialTab;
  final bool showBottomNav;

  /// Called after the account was deleted via the API and the session was
  /// cleared. Defaults to going to the welcome screen.
  final VoidCallback? onDeleteAccount;
  final VoidCallback? onHideProfile;

  /// Optional: notified when the user opens the forgot-password flow.
  final VoidCallback? onForgotPassword;

  @override
  State<ManageAccountScreen> createState() => _ManageAccountScreenState();
}

class _ManageAccountScreenState extends State<ManageAccountScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBottom,
      // bottomNavigationBar:
      //     widget.showBottomNav ? const AppBottomNav(currentIndex: 4) : null,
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
              const SearchTopBar(title: 'Manage Account'),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  'Update your password or permanently delete your account',
                  style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _TabButton(
                        label: 'Change Password',
                        selected: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TabButton(
                        label: 'Delete Account',
                        selected: _tab == 1,
                        danger: true,
                        onTap: () => setState(() => _tab = 1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _tab == 0
                    ? _ChangePassword(
                        phone: widget.phone,
                        email: widget.email,
                        onForgot: widget.onForgotPassword,
                      )
                    : _DeleteAccount(
                        onDeleted: widget.onDeleteAccount,
                        onHide: widget.onHideProfile,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final bool selected;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.coral : AppColors.tealMid;
    return Semantics(
      selected: selected,
      child: PillButton(
        label: label,
        icon: const SizedBox.shrink(),
        foreground: selected ? Colors.white : color,
        background: selected ? color : Colors.white,
        gradient: selected && !danger ? kTealGradient : null,
        borderColor: selected ? null : color.withValues(alpha: 0.5),
        onTap: onTap,
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Change password
// ─────────────────────────────────────────────────────────────────────────────
class _ChangePassword extends StatefulWidget {
  const _ChangePassword({
    this.phone,
    this.email,
    this.onForgot,
  });
  final String? phone;
  final String? email;
  final VoidCallback? onForgot;

  @override
  State<_ChangePassword> createState() => _ChangePasswordState();
}

/// password = normal "current password" mode; the rest are the forgot flow.
enum _Step { password, choose, code, verified }

class _ChangePasswordState extends State<_ChangePassword> {
  static const _resendSeconds = 60;

  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  final _otp = TextEditingController();
  bool _busy = false;
  bool _tried = false;

  _Step _step = _Step.password;
  late OtpChannel _channel =
      widget.phone != null ? OtpChannel.mobile : OtpChannel.email;
  bool _sending = false;
  bool _verifying = false;
  String? _otpError;
  int _secondsLeft = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    for (final c in [_current, _next, _confirm]) {
      c.addListener(() => setState(() {}));
    }
    _otp.addListener(() => setState(() => _otpError = null));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    _otp.dispose();
    super.dispose();
  }

  ManageAccountProvider get _provider => context.read<ManageAccountProvider>();

  void _showSnack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? AppColors.coral : AppColors.navy,
      content: Text(message),
    ));
  }

  // ── Forgot-password / OTP flow ──
  /// Prefers the destination returned by send-otp, else masks the local value.
  String get _destination {
    final sent = _provider.forgotCurrentPasswordSendOtpModel?.data;
    // data is null when the server reply had no "data" object.
    if (sent != null && sent.destination.isNotEmpty) return sent.destination;
    return _channel == OtpChannel.mobile
        ? _maskPhone(widget.phone ?? '')
        : _maskEmail(widget.email ?? '');
  }

  void _openForgot() {
    widget.onForgot?.call();
    _provider.resetForgotFlow();
    setState(() {
      _step = _Step.choose;
      _current.clear();
      _tried = false;
    });
  }

  void _cancelForgot() {
    _timer?.cancel();
    _otp.clear();
    _provider.resetForgotFlow();
    setState(() {
      _step = _Step.password;
      _otpError = null;
      _secondsLeft = 0;
    });
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) t.cancel();
    });
  }

  Future<void> _sendCode() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _otpError = null;
    });
    final provider = _provider;
    final ok = await provider.forgotCurrentPasswordSendOtp(_channel.name);
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) {
      _otp.clear();
      setState(() => _step = _Step.code);
      _startTimer();
      final msg = provider.forgotCurrentPasswordSendOtpModel?.message;
      if (msg != null && msg.isNotEmpty) _showSnack(msg);
    } else {
      _showSnack(
        provider.forgotCurrentPasswordSendOtpError ??
            "Couldn't send the code. Please try again.",
        error: true,
      );
    }
  }

  Future<void> _verifyCode() async {
    if (_otp.text.length != 4 || _verifying) return;
    FocusScope.of(context).unfocus();
    setState(() => _verifying = true);
    final provider = _provider;
    final ok = await provider.forgotcurrentPasswordVerifyOtp(_otp.text) &&
        (provider.otpToken?.isNotEmpty ?? false);
    if (!mounted) return;
    setState(() {
      _verifying = false;
      if (ok) {
        _timer?.cancel();
        _step = _Step.verified;
      } else {
        _otpError = provider.forgotCurrentPasswordVerifyOtpError ??
            'That code is incorrect. Please try again.';
      }
    });
  }

  String get _n => _next.text;
  /// The only rule for a new password: at least 8 characters.
  bool get _len => _n.length >= 8;
  bool get _matches => _confirm.text.isNotEmpty && _confirm.text == _n;
  bool get _identityOk => _step == _Step.verified ||
      (_step == _Step.password && _current.text.isNotEmpty);

  Future<void> _submit() async {
    setState(() => _tried = true);
    if (_step == _Step.choose || _step == _Step.code) {
      _showSnack('Verify the code first to set a new password');
      return;
    }
    if (!_identityOk) {
      _showSnack('Enter your current password', error: true);
      return;
    }
    if (!_len) {
      _showSnack('New password must be at least 8 characters', error: true);
      return;
    }
    if (!_matches) {
      _showSnack("Passwords don't match", error: true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final provider = _provider;
    final viaOtp = _step == _Step.verified;
    final ok = await provider.changePasswordOtp(
      otptoken: viaOtp ? provider.otpToken : null,
      currentpassword: viaOtp ? null : _current.text,
      password: _n,
      passwordconfirmation: _confirm.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      _showSnack(
        provider.changePasswordOtpError ??
            'Could not change the password. Please try again',
        error: true,
      );
      return;
    }
    _timer?.cancel();
    _current.clear();
    _next.clear();
    _confirm.clear();
    _otp.clear();
    setState(() {
      _tried = false;
      _step = _Step.password;
      _secondsLeft = 0;
    });
    final msg = provider.changePasswordOtpModel?.message;
    _showSnack(msg != null && msg.isNotEmpty ? msg : 'Password updated');
  }

  Widget _identitySection() {
    switch (_step) {
      case _Step.password:
        return Column(
          key: const ValueKey('password'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PasswordField(
              label: 'Current Password',
              controller: _current,
              error: _tried && _current.text.isEmpty
                  ? 'Enter your current password'
                  : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _openForgot,
                style: TextButton.styleFrom(foregroundColor: AppColors.link),
                child: const Text('Forgot current password?',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        );

      case _Step.choose:
        return Column(
          key: const ValueKey('choose'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Verify it’s you',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 4),
            const Text('Choose where we should send your 4-digit code.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            const SizedBox(height: 14),
            if (widget.phone != null) ...[
              _ChannelTile(
                icon: Icons.smartphone_rounded,
                iconName: 'phone',
                label: 'Mobile',
                value: _maskPhone(widget.phone!),
                selected: _channel == OtpChannel.mobile,
                onTap: () => setState(() => _channel = OtpChannel.mobile),
              ),
              const SizedBox(height: 10),
            ],
            if (widget.email != null) ...[
              _ChannelTile(
                icon: Icons.mail_outline_rounded,
                iconName: 'mail',
                label: 'Email',
                value: _maskEmail(widget.email!),
                selected: _channel == OtpChannel.email,
                onTap: () => setState(() => _channel = OtpChannel.email),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            PillButton(
              label: _sending ? 'Sending…' : 'Send code',
              icon: matchIcon(Icons.send_rounded, 'send',
                  size: 17, color: Colors.white),
              foreground: Colors.white,
              gradient: kTealGradient,
              onTap: _sending ? null : _sendCode,
            ),
            _BackLink(onTap: _cancelForgot),
            const SizedBox(height: 8),
          ],
        );

      case _Step.code:
        final complete = _otp.text.length == 4;
        return Column(
          key: const ValueKey('code'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Enter verification code',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text('We sent a 4-digit code to ',
                    style:
                        TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                Text(_destination,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy)),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    _timer?.cancel();
                    setState(() => _step = _Step.choose);
                  },
                  child: const Text('Change',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tealMid,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColors.tealMid,
                      )),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _OtpBoxes(
              controller: _otp,
              hasError: _otpError != null,
              onCompleted: _verifyCode,
            ),
            if (_otpError != null) ...[
              const SizedBox(height: 8),
              Text(_otpError!,
                  style: const TextStyle(fontSize: 12, color: AppColors.coral)),
            ],
            const SizedBox(height: 14),
            Opacity(
              opacity: complete ? 1 : 0.5,
              child: PillButton(
                label: _verifying ? 'Verifying…' : 'Verify code',
                icon: matchIcon(Icons.verified_user_outlined, 'shield',
                    size: 17, color: Colors.white),
                foreground: Colors.white,
                gradient: kTealGradient,
                onTap: complete && !_verifying ? _verifyCode : null,
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: _secondsLeft > 0
                  ? Text(
                      'Resend code in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                          fontSize: 12.5, color: AppColors.textMuted),
                    )
                  : TextButton(
                      onPressed: _sending ? null : _sendCode,
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.tealMid),
                      child: Text(_sending ? 'Sending…' : 'Resend code',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
            ),
            _BackLink(onTap: () {
              _timer?.cancel();
              setState(() => _step = _Step.choose);
            }),
            const SizedBox(height: 8),
          ],
        );

      case _Step.verified:
        return Padding(
          key: const ValueKey('verified'),
          padding: const EdgeInsets.only(bottom: 14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.verified.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppColors.verified.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                matchIcon(Icons.verified_rounded, 'verified',
                    size: 22, color: AppColors.verified),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Identity verified',
                          style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.verified)),
                      Text('Code confirmed via $_destination. Set your new password below.',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _cancelForgot,
                  style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMuted),
                  child: const Text('Cancel', style: TextStyle(fontSize: 12.5)),
                ),
              ],
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        _Card(
          children: [
            const Text(
              'Update Password',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Minimum 8 characters',
              style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: _identitySection(),
            ),
            PasswordField(
              label: 'New Password',
              controller: _next,
              error: _tried && !_len
                  ? 'Password must be at least 8 characters'
                  : null,
            ),
            const SizedBox(height: 10),
            _Rule('At least 8 characters', _len),
            const SizedBox(height: 14),
            PasswordField(
              label: 'Confirm New Password',
              controller: _confirm,
              error: _confirm.text.isNotEmpty && !_matches
                  ? "Passwords don't match"
                  : (_tried && _confirm.text.isEmpty
                      ? 'Confirm your new password'
                      : null),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                matchIcon(Icons.info_outline_rounded, 'info',
                    size: 16, color: AppColors.textMuted),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    "You'll stay logged in on this phone. Other devices will be logged out.",
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PillButton(
              label: _busy ? 'Updating…' : 'Update Password',
              icon: matchIcon(Icons.lock_reset_rounded, 'lock',
                  size: 18, color: Colors.white),
              foreground: Colors.white,
              gradient: kTealGradient,
              onTap: _busy ? null : _submit,
            ),
          ],
        ),
      ],
    );
  }
}

// ── Forgot-password helpers ──

String _maskPhone(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  final tail =
      digits.length >= 4 ? digits.substring(digits.length - 4) : digits;
  return '••••••$tail';
}

String _maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0) return email;
  final name = email.substring(0, at);
  final head = name.length > 2 ? name.substring(0, 2) : name.substring(0, 1);
  return '$head••••••••${email.substring(at)}';
}

/// Selectable "Mobile" / "Email" destination card.
class _ChannelTile extends StatelessWidget {
  const _ChannelTile({
    required this.icon,
    required this.iconName,
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String iconName;
  final String label;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: '$label $value',
      child: Material(
        color: selected
            ? AppColors.tealMid.withValues(alpha: 0.07)
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected ? AppColors.tealMid : AppColors.fieldBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: selected ? kTealGradient : null,
                    color: selected ? null : AppColors.blueTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: matchIcon(icon, iconName,
                      size: 20,
                      color: selected ? Colors.white : AppColors.tealMid),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted)),
                      const SizedBox(height: 2),
                      Text(value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy)),
                    ],
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.tealMid : Colors.white,
                    border: Border.all(
                      color: selected ? AppColors.tealMid : AppColors.hint,
                      width: 1.4,
                    ),
                  ),
                  child: selected
                      ? const Icon(Icons.check_rounded,
                          size: 14, color: Colors.white)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Four code boxes backed by one hidden text field, so paste, SMS autofill
/// and backspace all work naturally.
class _OtpBoxes extends StatefulWidget {
  const _OtpBoxes({
    required this.controller,
    required this.onCompleted,
    this.hasError = false,
  });

  final TextEditingController controller;
  final VoidCallback onCompleted;
  final bool hasError;

  @override
  State<_OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<_OtpBoxes> {
  static const _length = 4;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focus.requestFocus(),
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < _length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                _box(i, text),
              ],
              const Spacer(),
            ],
          ),
          // Invisible input that receives the keyboard.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: _length,
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
                onChanged: (v) {
                  if (v.length == _length) widget.onCompleted();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(int i, String text) {
    final filled = i < text.length;
    final active = _focus.hasFocus &&
        (i == text.length || (text.length == _length && i == _length - 1));
    final borderColor = widget.hasError
        ? AppColors.coral
        : active
            ? AppColors.tealMid
            : filled
                ? AppColors.tealMid.withValues(alpha: 0.5)
                : AppColors.fieldBorder;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 54,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: active ? 1.6 : 1),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.tealMid.withValues(alpha: 0.15),
                  blurRadius: 0,
                  spreadRadius: 3,
                ),
              ]
            : null,
      ),
      child: filled
          ? Text(text[i],
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy))
          : active
              ? Container(width: 2, height: 22, color: AppColors.tealMid)
              : null,
    );
  }
}

class _BackLink extends StatelessWidget {
  const _BackLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.tealMid,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        ),
        icon: const Icon(Icons.arrow_back_rounded, size: 16),
        label: const Text('Back',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.text, this.ok);
  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          matchIcon(
            ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            'check',
            size: 16,
            color: ok ? AppColors.verified : AppColors.hint,
          ),
          const SizedBox(width: 6),
          Text(text,
              style: TextStyle(
                  fontSize: 12.5,
                  color: ok ? AppColors.verified : AppColors.textMuted)),
        ],
      ),
    );
  }
}

/// Password field with a show / hide toggle.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
  });

  final String label;
  final TextEditingController controller;
  final String? error;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: w),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            widget.label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
        TextField(
          controller: widget.controller,
          obscureText: _hidden,
          enableSuggestions: false,
          autocorrect: false,
          style: const TextStyle(fontSize: 14, color: AppColors.navy),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            isDense: true,
            errorText: widget.error,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: b(AppColors.fieldBorder),
            enabledBorder: b(AppColors.fieldBorder),
            focusedBorder: b(AppColors.tealMid, 1.4),
            errorBorder: b(AppColors.coral),
            focusedErrorBorder: b(AppColors.coral, 1.4),
            suffixIcon: IconButton(
              tooltip: _hidden ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _hidden = !_hidden),
              icon: matchIcon(
                _hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                _hidden ? 'eye_off' : 'eye',
                size: 20,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Delete account
// ─────────────────────────────────────────────────────────────────────────────
class _DeleteAccount extends StatefulWidget {
  const _DeleteAccount({this.onDeleted, this.onHide});

  /// Called after the API deleted the account and the session was cleared.
  /// Defaults to going to the welcome screen.
  final VoidCallback? onDeleted;
  final VoidCallback? onHide;

  @override
  State<_DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends State<_DeleteAccount> {
  // static const _reasons = [
  //   'I found my match on Vivah Bharath',
  //   'I found my match elsewhere',
  //   'Not getting relevant matches',
  //   'Privacy concerns',
  //   'Too many calls or messages',
  //   'Other',
  // ];

  final _password = TextEditingController();
  final _otherReason = TextEditingController();
  DeleteReason? _reason;
  bool _understood = false;
  bool _busy = false;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(() => setState(() {}));
    _otherReason.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ManageAccountProvider>().getDeleteReasons();
    });
  }

  @override
  void dispose() {
    _password.dispose();
    _otherReason.dispose();
    super.dispose();
  }

  bool get _needsOther => _reason?.isOther ?? false;
  bool get _otherOk => !_needsOther || _otherReason.text.trim().isNotEmpty;

  bool get _canDelete =>
      _reason != null &&
      _otherOk &&
      _password.text.isNotEmpty &&
      _understood &&
      !_busy;

  void _showSnack(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? AppColors.coral : AppColors.navy,
      content: Text(message),
    ));
  }

  Future<void> _delete() async {
    setState(() => _tried = true);
    if (!_canDelete) return;
    FocusScope.of(context).unfocus();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete your account?',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy)),
        content: const Text(
          'Your profile and all its data will be permanently deleted. This can’t be undone.',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep account',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final provider = context.read<ManageAccountProvider>();
    final deleted = await provider.accountDelete(
      password: _password.text,
      reason: _reason!.key,
      otherreason: _needsOther ? _otherReason.text : null,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!deleted) {
      _showSnack(
        provider.accountDeleteError ??
            'Could not delete the account. Please try again',
        error: true,
      );
      return;
    }
    final msg = provider.accountDeleteModel?.message;
    _showSnack(msg != null && msg.isNotEmpty ? msg : 'Your account was deleted');
    if (widget.onDeleted != null) {
      widget.onDeleted!();
    } else {
      // Root navigator: this screen lives inside a dashboard tab, whose own
      // Navigator would keep the bottom bar on screen.
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (r) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reasons =
        context.watch<ManageAccountProvider>().getDeleteReasonsModel?.data;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        // Warning
        _Card(
          tint: AppColors.coral.withValues(alpha: 0.06),
          border: AppColors.coral.withValues(alpha: 0.3),
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.coral.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: matchIcon(Icons.warning_amber_rounded, 'warning',
                      size: 22, color: AppColors.coral),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delete Account',
                          style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy)),
                      Text("We're sorry to see you go. Please read the following before you continue.",
                          style: TextStyle(
                              fontSize: 13, color: AppColors.coral)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Deleting your account is permanent and cannot be undone.',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy)),
            const SizedBox(height: 6),
            for (final t in const [
              'Your profile, photos and partner preferences will be removed.',
              'All interests, requests, shortlists, messages and notifications will be removed.',
              'Your profile will no longer appear to other members.',
              'Any remaining days on your subscription will be lost and cannot be refunded.'
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    matchIcon(Icons.close_rounded, 'close',
                        size: 15, color: AppColors.coral),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(t,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textMuted)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // Need a break?
        // _Card(
        //   tint: AppColors.cream,
        //   border: AppColors.goldBorder,
        //   children: [
        //     const Text('Need a break instead?',
        //         style: TextStyle(
        //             fontSize: 15,
        //             fontWeight: FontWeight.w700,
        //             color: AppColors.navy)),
        //     const SizedBox(height: 4),
        //     const Text(
        //       'Hide your profile for a while. Nobody can find you, and you keep everything for when you come back.',
        //       style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        //     ),
        //     const SizedBox(height: 12),
        //     PillButton(
        //       label: 'Hide my profile',
        //       icon: matchIcon(Icons.visibility_off_outlined, 'eye_off',
        //           size: 17, color: AppColors.goldDark),
        //       foreground: AppColors.goldDark,
        //       gradient: const LinearGradient(
        //           colors: [AppColors.loginA, AppColors.loginB]),
        //       borderColor: AppColors.goldBorder,
        //       onTap: widget.onHide ?? () {/* TODO */},
        //     ),
        //   ],
        // ),
        // const SizedBox(height: 12),

        // Reason + confirm
        _Card(
          children: [
            const Text('Why are you leaving?',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 8),
            if (reasons == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.tealMid),
                  ),
                ),
              ),
            for (final r in reasons ?? const <DeleteReason>[])
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _reason = r),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      matchIcon(
                        r.key == _reason?.key
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        'radio',
                        size: 20,
                        color: r.key == _reason?.key
                            ? AppColors.tealMid
                            : AppColors.hint,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(r.label,
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.navy)),
                      ),
                    ],
                  ),
                ),
              ),
            if (_tried && _reason == null) ...[
              const SizedBox(height: 4),
              const Text('Select a reason',
                  style: TextStyle(fontSize: 12, color: AppColors.coral)),
            ],
            if (_needsOther) ...[
              const SizedBox(height: 6),
              TextField(
                controller: _otherReason,
                maxLines: 3,
                minLines: 2,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(fontSize: 14, color: AppColors.navy),
                decoration: InputDecoration(
                  hintText: 'Tell us your reason',
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  errorText: _tried && !_otherOk ? 'Enter your reason' : null,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.fieldBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                        const BorderSide(color: AppColors.fieldBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                        color: AppColors.tealMid, width: 1.4),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            const Divider(color: AppColors.blueTintBorder),
            const SizedBox(height: 10),
            const Text('Confirm it’s you',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy)),
            const SizedBox(height: 10),
            PasswordField(
              label: 'Password',
              controller: _password,
              error: _tried && _password.text.isEmpty
                  ? 'Enter your password'
                  : null,
            ),
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _understood = !_understood),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    matchIcon(
                      _understood
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      'checkbox',
                      size: 22,
                      color: _understood ? AppColors.coral : AppColors.hint,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'I understand my profile and all its data will be permanently deleted.',
                        style: TextStyle(fontSize: 13, color: AppColors.navy),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: PillButton(
                    label: 'Keep account',
                    icon: const SizedBox.shrink(),
                    foreground: Colors.white,
                    gradient: kTealGradient,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Opacity(
                    opacity: _canDelete ? 1 : 0.5,
                    child: PillButton(
                      label: _busy ? 'Deleting…' : 'Delete account',
                      icon: const SizedBox.shrink(),
                      foreground: AppColors.coral,
                      background: Colors.white,
                      borderColor: AppColors.coral,
                      onTap: _busy ? null : _delete,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children, this.tint, this.border});
  final List<Widget> children;
  final Color? tint;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border ?? AppColors.blueTintBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}