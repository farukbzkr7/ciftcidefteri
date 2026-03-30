import 'package:cifci_rehberi/core/services/hive_service.dart';

import 'package:cifci_rehberi/core/services/version_check_service.dart';
import 'package:cifci_rehberi/core/utils/navigation_helper.dart';
import 'package:cifci_rehberi/features/navigation/bottom_navigation.dart';
import 'package:cifci_rehberi/features/onboarding/views/onboarding_view.dart';
import 'package:cifci_rehberi/features/splash/widgets/update_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> {
  @override
  void initState() {
    super.initState();
    _navigateBasedOnAuth();
  }

  Future<void> _navigateBasedOnAuth() async {
    // Önce versiyon kontrolü yap
    final isUpToDate = await VersionCheckService.isVersionUpToDate();

    if (!isUpToDate && mounted) {
      // Güncelleme gerekli, dialog göster
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const UpdateDialog(),
          );
        }
      });
      return;
    }

    // Versiyon güncel, normal akışa devam et
    final appSettingsBox = HiveService.getAppSettingsBox();
    final isFirstLaunch =
        appSettingsBox.get('isFirstLaunch', defaultValue: true);

    if (mounted) {
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          if (!isFirstLaunch) {
            NavigationHelper.navigateAndReplace(
                context, const BottomNavigation());
          } else {
            appSettingsBox.put('isFirstLaunch', false);
            NavigationHelper.navigateAndReplace(
                context, const OnboardingView());
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'assets/images/çiftçidefterilogo.png',
          width: 200.w,
          height: 150.h,
        ),
      ),
    );
  }
}
