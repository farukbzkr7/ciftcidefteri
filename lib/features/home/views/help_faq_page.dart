import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpFAQPage extends StatelessWidget {
  const HelpFAQPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yardım ve S.S.S'),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Genel Bilgiler
            _buildSection(
              title: 'Genel Bilgiler',
              icon: Icons.info_outline,
              children: [
                _buildFAQItem(
                  question: 'Uygulama nasıl çalışır?',
                  answer:
                      'Çiftçi Rehberi tamamen offline çalışan bir uygulamadır. Tüm verileriniz sadece telefonunuzda saklanır. İnternet bağlantısı gerektirmez.',
                ),
                _buildFAQItem(
                  question: 'Verilerim nerede saklanıyor?',
                  answer:
                      'Tüm verileriniz (tarlalar, masraflar, borçlar, notlar) sadece telefonunuzun hafızasında saklanır. Hiçbir sunucuya gönderilmez.',
                ),
                _buildFAQItem(
                  question: 'Uygulamayı silsem verilerim kaybolur mu?',
                  answer:
                      'Evet, uygulamayı silerseniz tüm verileriniz kalıcı olarak silinir. Önemli verilerinizi düzenli olarak yedeklemenizi öneririz.',
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Tarlalar
            _buildSection(
              title: 'Tarlalar',
              icon: Icons.agriculture,
              children: [
                _buildFAQItem(
                  question: 'Tarla nasıl eklenir?',
                  answer:
                      'Ana sayfadan "Tarlalar" sekmesine gidin ve sağ alttaki + butonuna tıklayın. Tarla adı, ürün türü ve ekim tarihi bilgilerini girin. İsterseniz haritadan tarlanızın konumunu seçebilirsiniz.',
                ),
                _buildFAQItem(
                  question: 'Tarla konumu nasıl seçilir?',
                  answer:
                      'Tarla ekleme sayfasında "Haritadan Seç" butonuna tıklayın. Uydu görünümünde tarlanızın köşelerine tıklayarak en az 3 nokta ile tarlanızı işaretleyin.',
                ),
                _buildFAQItem(
                  question: 'Tarla notları nasıl eklenir?',
                  answer:
                      'Tarla detay sayfasında "Not Ekle" butonuna tıklayarak işlemler ve sulamalar için not ekleyebilirsiniz.',
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Masraflar
            _buildSection(
              title: 'Masraflar',
              icon: Icons.receipt,
              children: [
                _buildFAQItem(
                  question: 'Masraf nasıl eklenir?',
                  answer:
                      'Ana sayfadan "Masraflar" sekmesine gidin ve sağ alttaki + butonuna tıklayın. Masraf türünü (Mazot, Gübre, İlaç, Tohum, Diğer), tutarı, tarihi ve açıklamayı girin.',
                ),
                _buildFAQItem(
                  question: 'Masraf tarlaya bağlanabilir mi?',
                  answer:
                      'Evet, masraf eklerken "Tarla Seç" seçeneğinden masrafı bir tarlaya bağlayabilirsiniz. Bu sayede tarla detay sayfasında o tarlaya ait masrafları görebilirsiniz.',
                ),
                _buildFAQItem(
                  question: 'Bu ay toplam masraf nasıl hesaplanır?',
                  answer:
                      'Ana sayfadaki "Bu Ay Masraf" kartı, içinde bulunduğunuz ay içindeki tüm masrafların toplamını gösterir.',
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Borç Defteri
            _buildSection(
              title: 'Borç Defteri',
              icon: Icons.account_balance_wallet,
              children: [
                _buildFAQItem(
                  question: 'Kişi nasıl eklenir?',
                  answer:
                      'Borç Defteri sayfasından sağ alttaki + butonuna tıklayarak yeni kişi ekleyebilirsiniz. Kişi adı ve telefon numarası (isteğe bağlı) girin.',
                ),
                _buildFAQItem(
                  question: 'Borç/Alacak nasıl eklenir?',
                  answer:
                      'Kişi detay sayfasından "İşlem Ekle" butonuna tıklayın. Borç veya Alacak türünü seçin, tutarı ve notu girin.',
                ),
                _buildFAQItem(
                  question: 'Ödeme nasıl yapılır?',
                  answer:
                      'Kişi detay sayfasında bir işlemin yanındaki "Ödeme" butonuna tıklayarak ödeme ekleyebilirsiniz. Kısmi ödeme yapabilirsiniz.',
                ),
                _buildFAQItem(
                  question: 'Filtreleme nasıl yapılır?',
                  answer:
                      'Borç Defteri sayfasının üstündeki filtrelerden "Bize Borçlular", "Bizim Borçlularımız" veya "Her İkisi" seçeneklerinden birini seçerek listeyi filtreleyebilirsiniz.',
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Notlar
            _buildSection(
              title: 'Notlar',
              icon: Icons.note,
              children: [
                _buildFAQItem(
                  question: 'Not nasıl eklenir?',
                  answer:
                      'Ana sayfadan "Notlar" sekmesine gidin (henüz eklenmediyse, yakında eklenecektir) ve yeni not ekleyebilirsiniz.',
                ),
              ],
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
    required List<Widget> children,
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
        ...children,
      ],
    );
  }

  Widget _buildFAQItem({
    required String question,
    required String answer,
  }) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ExpansionTile(
        title: Text(
          question,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              answer,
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

