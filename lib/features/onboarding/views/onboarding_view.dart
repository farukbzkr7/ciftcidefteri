import 'package:cifci_rehberi/core/utils/navigation_helper.dart';
import 'package:cifci_rehberi/features/navigation/bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  late PageController _pageController;
  int _currentPage = 0;

  final List<String> _titles = [
    'Hoş Geldiniz',
    'Ne İşe Yarar',
    'Veri Güvenliği',
    'Kullanım Koşulları',
    'Kullanmaya Başla',
  ];

  final List<String> _descriptions = [
    'Bu uygulama internet olmadan çalışır',
    'Tarla, Masraf, Borç ve Not takibi yapabilirsiniz',
    'Tüm bilgiler telefonunuzda saklanır',
    'Kullanım koşullarını ve gizlilik politikasını kabul edin',
    'Çiftçi Defterine hoş geldiniz!',
  ];

  bool _acceptedTerms = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else if (_currentPage == 3) {
      // Kullanım koşulları sayfası
      if (_acceptedTerms) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Lütfen kullanım koşullarını ve gizlilik politikasını kabul edin'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      NavigationHelper.navigateAndReplace(context, const BottomNavigation());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: 5,
                itemBuilder: (context, index) {
                  if (index == 1) {
                    return _buildFeaturesPage();
                  } else if (index == 3) {
                    return _buildTermsPage();
                  }
                  return _buildSimplePage(index);
                },
              ),
            ),
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: _currentPage == index ? 24.w : 8.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4.r),
                    color: _currentPage == index
                        ? Theme.of(context).primaryColor
                        : Colors.grey[300],
                  ),
                ),
              ),
            ),
            SizedBox(height: 24.h),
            // Next/Start button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: _nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    _currentPage == 4 ? 'Başla' : 'Devam Et',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSimplePage(int index) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 40.h),
          Icon(
            index == 0
                ? Icons.waving_hand
                : index == 2
                    ? Icons.lock
                    : Icons.check_circle,
            size: 80.sp,
            color: Theme.of(context).primaryColor,
          ),
          SizedBox(height: 40.h),
          Text(
            _titles[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            _descriptions[index],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesPage() {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 20.h),
          Text(
            _titles[1],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            _descriptions[1],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 40.h),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16.w,
              mainAxisSpacing: 16.h,
              childAspectRatio: 1.1,
              children: [
                _buildFeatureCard(
                  icon: Icons.agriculture,
                  title: 'Tarla',
                  description: 'Tarla takibi',
                ),
                _buildFeatureCard(
                  icon: Icons.receipt,
                  title: 'Masraf',
                  description: 'Gider takibi',
                ),
                _buildFeatureCard(
                  icon: Icons.account_balance_wallet,
                  title: 'Borç',
                  description: 'Borç/Alacak',
                ),
                _buildFeatureCard(
                  icon: Icons.note,
                  title: 'Not',
                  description: 'Notlar',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48.sp,
              color: Theme.of(context).primaryColor,
            ),
            SizedBox(height: 12.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsPage() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 40.h),
          Icon(
            Icons.description,
            size: 80.sp,
            color: Theme.of(context).primaryColor,
          ),
          SizedBox(height: 24.h),
          Text(
            _titles[3],
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 32.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 32.h),
          // Kullanım Koşulları
          Text(
            'Kullanım Koşulları',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            '1. Bu uygulama çiftçilerin tarla, masraf, borç/alacak ve not takibi yapması için tasarlanmıştır.\n\n'
            '2. Uygulama tamamen offline çalışır ve internet bağlantısı gerektirmez.\n\n'
            '3. Tüm veriler sadece cihazınızda saklanır ve hiçbir sunucuya gönderilmez.\n\n'
            '4. Uygulamayı kullanarak bu koşulları kabul etmiş sayılırsınız.\n\n'
            '5. Uygulama içindeki verilerinizin yedeklenmesi kullanıcının sorumluluğundadır.',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          SizedBox(height: 12.h),
          InkWell(
            onTap: () async {
              final uri =
                  Uri.parse('https://www.ciftcidefteri.site/privacy.html');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            child: Text(
              'Detaylı kullanım koşulları için: https://www.ciftcidefteri.site/privacy.html',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.blue,
                decoration: TextDecoration.underline,
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: 24.h),
          // Gizlilik Politikası
          Text(
            'Gizlilik Politikası',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            '1. Çiftçi Defteri uygulaması hiçbir kişisel veriyi toplamaz, saklamaz veya paylaşmaz.\n\n'
            '2. Tüm veriler (tarlalar, masraflar, borçlar, notlar) sadece cihazınızda saklanır.\n\n'
            '3. Uygulama internet bağlantısı kullanmaz ve hiçbir veri dışarıya gönderilmez.\n\n'
            '4. Verilerinizin güvenliği tamamen cihazınızın güvenliğine bağlıdır.\n\n'
            '5. Uygulamayı silerseniz tüm veriler kalıcı olarak silinir.\n\n'
            '6. Üçüncü taraf servisler (Google Maps) kullanılıyorsa, bu servislerin kendi gizlilik politikaları geçerlidir.',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          SizedBox(height: 12.h),
          InkWell(
            onTap: () async {
              final uri =
                  Uri.parse('https://www.ciftcidefteri.site/privacy.html');
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
            child: Text(
              'Detaylı gizlilik politikası için: https://www.ciftcidefteri.site/privacy.html',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.blue,
                decoration: TextDecoration.underline,
                height: 1.5,
              ),
            ),
          ),
          SizedBox(height: 32.h),
          // Kabul checkbox
          Row(
            children: [
              Checkbox(
                value: _acceptedTerms,
                onChanged: (value) {
                  setState(() {
                    _acceptedTerms = value ?? false;
                  });
                },
              ),
              Expanded(
                child: Text(
                  'Kullanım koşullarını ve gizlilik politikasını okudum ve kabul ediyorum',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
