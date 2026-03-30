import 'package:cifci_rehberi/core/services/version_check_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutContactPage extends StatefulWidget {
  const AboutContactPage({super.key});

  @override
  State<AboutContactPage> createState() => _AboutContactPageState();
}

class _AboutContactPageState extends State<AboutContactPage> {
  static const String contactEmail = 'ciftcirehberi42@gmail.com';
  String _appVersion = '1.0.0';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final version = await VersionCheckService.getCurrentVersion();
    if (mounted) {
      setState(() {
        _appVersion = version;
      });
    }
  }

  Future<void> _sendEmail(BuildContext context) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: contactEmail,
      queryParameters: {
        'subject': 'Çiftçi Defteri - İletişim',
      },
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        // E-posta uygulaması yoksa, e-posta adresini panoya kopyala
        await Clipboard.setData(ClipboardData(text: contactEmail));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('E-posta uygulaması bulunamadı. E-posta adresi kopyalandı'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      // Hata durumunda e-posta adresini panoya kopyala
      await Clipboard.setData(ClipboardData(text: contactEmail));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('E-posta adresi kopyalandı'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Future<void> _copyEmail() async {
    await Clipboard.setData(ClipboardData(text: contactEmail));
    // SnackBar gösterilecek (context gerekiyor, bu yüzden build metodunda kullanılacak)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hakkımızda / İletişim'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo veya Icon
            Center(
              child: Container(
                width: 120.w,
                height: 120.w,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Icon(
                  Icons.agriculture,
                  size: 64.sp,
                  color: Colors.green,
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // Uygulama Adı
            Center(
              child: Text(
                'Çiftçi Defteri',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(height: 8.h),

            // Versiyon
            Center(
              child: Text(
                'Versiyon $_appVersion',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[600],
                ),
              ),
            ),
            SizedBox(height: 32.h),

            // Hakkımızda
            _buildSection(
              title: 'Hakkımızda',
              icon: Icons.info,
              child: Text(
                'Çiftçi Defteri, çiftçilerin günlük işlerini kolaylaştırmak için tasarlanmış bir uygulamadır. '
                'Tarla takibi, masraf yönetimi, borç/alacak takibi ve not tutma gibi temel ihtiyaçları karşılar.\n\n'
                'Uygulama tamamen offline çalışır ve tüm verileriniz sadece cihazınızda saklanır. '
                'İnternet bağlantısı gerektirmez ve hiçbir veri dışarıya gönderilmez.\n\n'
                'Çiftçilerin işlerini daha kolay yönetmelerine yardımcı olmak için tasarlanmıştır.',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey[700],
                  height: 1.6,
                ),
              ),
            ),
            SizedBox(height: 24.h),

            // Özellikler
            _buildSection(
              title: 'Özellikler',
              icon: Icons.star,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFeatureItem('Tamamen offline çalışır'),
                  _buildFeatureItem('Tarla takibi ve harita entegrasyonu'),
                  _buildFeatureItem('Masraf yönetimi ve kategorilendirme'),
                  _buildFeatureItem('Borç/Alacak takibi ve ödeme yönetimi'),
                  _buildFeatureItem('Not tutma ve hatırlatmalar'),
                  _buildFeatureItem('Veriler sadece cihazınızda saklanır'),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // İletişim
            _buildSection(
              title: 'İletişim',
              icon: Icons.email,
              child: Column(
                children: [
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.email, color: Colors.green),
                      title: Text(
                        'E-posta',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        contactEmail,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey[700],
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.copy, size: 20.sp),
                            onPressed: () async {
                              await _copyEmail();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('E-posta adresi kopyalandı'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.send, size: 20.sp),
                            onPressed: () async {
                              await _sendEmail(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'Sorularınız, önerileriniz veya geri bildirimleriniz için bizimle iletişime geçebilirsiniz.',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Telif Hakkı
            Center(
              child: Text(
                '© 2024 Çiftçi Defteri\nTüm hakları saklıdır.',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 32.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 24.sp, color: Colors.green),
            SizedBox(width: 8.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        child,
      ],
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            size: 20.sp,
            color: Colors.green,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

