import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:vivahbharath_app/model/my_profile_view.dart';
import 'package:vivahbharath_app/provider/home_provider.dart';
import 'package:vivahbharath_app/provider/inbox_provider.dart';
import 'package:vivahbharath_app/view/custom/app_colors.dart';
import 'package:vivahbharath_app/view/custom/app_icon.dart';
import 'package:vivahbharath_app/view/custom/gender_avatr.dart';
import 'package:vivahbharath_app/view/dashboard/edit_profile_screen.dart';
import 'package:vivahbharath_app/view/drawer/chat_screen.dart';
import 'package:vivahbharath_app/view/drawer/manage_interset_screen.dart';
import 'package:vivahbharath_app/view/drawer/manage_photo_screen.dart';
import 'package:vivahbharath_app/view/drawer/manage_request.dart';
import 'package:vivahbharath_app/view/drawer/partner_preference_screen.dart';
import 'package:vivahbharath_app/view/drawer/privacy_settings.dart';
import 'package:vivahbharath_app/view/drawer/safe_matrminoy_screen.dart';
import 'package:vivahbharath_app/view/drawer/subscription_screen.dart';
import 'package:vivahbharath_app/view/drawer/trust_badge.dart';
import 'package:vivahbharath_app/view/drawer/verify_profile_screen.dart';

class HomeDrawer extends StatelessWidget {
  const HomeDrawer({super.key});

  /// Closes the drawer, then opens [page].
  void _go(BuildContext context, Widget page) {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width * 0.78,
      backgroundColor: const Color(0xFFF7F9FD),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(36.r),
          bottomRight: Radius.circular(36.r),
        ),
      ),
      child: Column(
        children: [
          const _DrawerHeader(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              children: [
                // ── MY PROFILE ─────────────────────────────────────────────
                const _GroupLabel('MY PROFILE'),
                _DrawerItem(
                  icon: 'edit_profile',
                  label: 'Edit Profile',
                  bg: const Color(0xFFDCE7F7),
                  fg: AppColors.navy,
                  onTap: () => _go(
                    context,
                    EditProfileScreen(
                      initial: context
                          .read<InboxProvider>()
                          .getMyProfileModel
                          ?.data
                          ?.toProfileMap(),
                    ),
                  ),
                ),
                _DrawerItem(
                  icon: 'manage_photos',
                  label: 'Manage photos',
                  bg: const Color(0xFFFBE6D0),
                  fg: AppColors.brown,
                  onTap: () => _go(context, ManagePhotosScreen()),
                ),
                _DrawerItem(
                  icon: 'partner_preference',
                  label: 'Edit partner preference',
                  bg: const Color(0xFFFADDD6),
                  fg: AppColors.coral,
                  onTap: () => _go(context, PartnerPreferencesScreen()),
                ),
                _DrawerItem(
                  icon: 'trust_badge',
                  label: 'Add trust badge',
                  bg: const Color(0xFFDDF1E4),
                  fg: AppColors.verified,
                  onTap: () => _go(context, TrustBadgeScreen()),
                ),
                _DrawerItem(
                  icon: 'verify_profile',
                  label: 'Verify your profile',
                  bg: const Color(0xFFDDF1E4),
                  fg: AppColors.verified,
                  onTap: () {
                    _go(context, VerifyProfileScreen());
                  },
                ),

                // ── ACTIVITY ───────────────────────────────────────────────
                const _GroupLabel('ACTIVITY'),
                _DrawerItem(
                  icon: 'chats',
                  label: 'Chat',
                  bg: const Color(0xFFDCE7F7),
                  fg: AppColors.navy,
                  onTap: () {
                    _go(context, const ChatsScreen());
                  },
                ),
                _DrawerItem(
                  icon: 'manage_interest',
                  label: 'Manage interest',
                  bg: const Color(0xFFFBE6D0),
                  fg: AppColors.brown,
                  onTap: () => _go(context, ManageInterestScreen()),
                ),
                _DrawerItem(
                  icon: 'manage_request',
                  label: 'Manage request',
                  bg: const Color(0xFFE6E1F6),
                  fg: AppColors.purple,
                  onTap: () => _go(context, ManageRequestScreen()),
                ),

                // ── ACCOUNT ────────────────────────────────────────────────
                const _GroupLabel('ACCOUNT'),
                _DrawerItem(
                  icon: 'subscription',
                  label: 'View subscriptions',
                  bg: const Color(0xFFFBE6D0),
                  fg: AppColors.brown,
                  onTap: () {
                    _go(context, SubscriptionScreen());
                  },
                ),
                _DrawerItem(
                  icon: 'privacy_settings',
                  label: 'Privacy Settings',
                  bg: const Color(0xFFDCE7F7),
                  fg: AppColors.navy,
                  onTap: () {
                    _go(context, PrivacySettingsScreen());
                  },
                ),
                _DrawerItem(
                  icon: 'safe_matrimony',
                  label: 'Safe matrimony',
                  bg: const Color(0xFFDCE7F7),
                  fg: AppColors.navy,
                  onTap: () => _go(context, SafeMatrimonyScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerHeader extends StatefulWidget {
  const _DrawerHeader();

  @override
  State<_DrawerHeader> createState() => _DrawerHeaderState();
}

class _DrawerHeaderState extends State<_DrawerHeader> {
  @override
  void initState() {
    super.initState();
    // Refresh every time the drawer opens; cached data shows meanwhile.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<InboxProvider>().getMyProfile();
    });
  }

  Widget _avatar(String? url, String? gender) {
    final fallback = Image.asset(
      normGender(gender) == 'female'
          ? 'assets/images/avatar_female.png'
          : 'assets/images/avatar_male.png',
      fit: BoxFit.cover,
    );
    if (url == null) return fallback;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : Container(color: Colors.white.withValues(alpha: 0.2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.watch<InboxProvider>();
    final me = inbox.getMyProfileModel?.data;
    final profileId = context.select<HomeProvider, String?>(
      (h) => h.dashboardModel?.profile?.profileId,
    );
    final loadingFirstTime = me == null && inbox.myProfileLoading;
    final fraction = me?.completionFraction ?? 0;
    final pct = (fraction * 100).round();
    final name = (me?.name ?? '').trim();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20.w,
        MediaQuery.of(context).padding.top + 16.h,
        20.w,
        20.h,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(topRight: Radius.circular(36.r)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.tealLight, AppColors.tealMid, AppColors.tealDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 76.w,
                height: 76.w,
                padding: EdgeInsets.all(3.w),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.goldBorder,
                ),
                child: ClipOval(
                  child: _avatar(
                    me?.photoUrl,
                    me?.basicDetails?.gender ?? UserGender.current,
                  ),
                ),
              ),
              const Spacer(),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Center(
                      child: AppIcon('close', size: 20, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (loadingFirstTime)
            SizedBox(
              height: 20.w,
              width: 20.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          else if (name.isNotEmpty)
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmSans(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            )
          else if (inbox.myProfileError != null)
            Row(
              children: [
                Flexible(
                  child: Text(
                    inbox.myProfileError!,
                    style: GoogleFonts.dmSans(
                      fontSize: 15.sp,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.goldBorder,
                  ),
                  onPressed: () => context.read<InboxProvider>().getMyProfile(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          if ((profileId ?? '').isNotEmpty) ...[
            SizedBox(height: 2.h),
            Text(
              profileId!,
              style: GoogleFonts.dmSans(
                fontSize: 15.sp,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Profile completed',
                  style: GoogleFonts.dmSans(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '$pct%',
                style: GoogleFonts.dmSans(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldBorder,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 7.h,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation(AppColors.gold),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 20.h, 0, 8.h),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.6,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    this.onTap,
  });
  final String icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          children: [
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Center(child: AppIcon(icon, size: 22, color: fg)),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmSans(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navyDark,
                ),
              ),
            ),
            const AppIcon(
              'chevron_right',
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
