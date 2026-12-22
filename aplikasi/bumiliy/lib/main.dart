
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import 'bilicam/bilicam.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStore.instance.init();
  runApp(const NewbornCareApp());
}

const pink = Color(0xFFD94F83);
const softPink = Color(0xFFF8DCE7);
const bg = Color(0xFFFFF5F7);
const maroon = Color(0xFF542137);
const secondaryPink = Color(0xFFEBA8C2);
const purple = Color(0xFFA99BD8);
const green = Color(0xFFB8DDB8);

class AppStore extends ChangeNotifier {
  AppStore._();

  static final instance = AppStore._();

  late SharedPreferences prefs;
  List<Map<String, dynamic>> screenings = [];
  Set<String> favorites = {};
  List<Map<String, dynamic>> babies = [];
  String userName = 'Bunda';
  String email = '';
  int textScale = 0;

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    screenings = _decodeList(prefs.getString('screenings'));
    babies = _decodeList(prefs.getString('babies'));
    favorites = (prefs.getStringList('favorites') ?? []).toSet();
    userName = prefs.getString('userName') ?? 'Bunda';
    email = prefs.getString('email') ?? '';
    textScale = prefs.getInt('textScale') ?? 0;

    if (babies.isEmpty) {
      babies.add({
        'id': 'default',
        'name': 'Si Kecil',
        'birth': DateTime.now().toIso8601String(),
        'gender': 'Belum diatur',
      });
      await _saveBabies();
    }
  }

  List<Map<String, dynamic>> _decodeList(String? value) {
    if (value == null) return [];

    try {
      return (jsonDecode(value) as List)
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveScreenings() async {
    await prefs.setString('screenings', jsonEncode(screenings));
    notifyListeners();
  }

  Future<void> _saveBabies() async {
    await prefs.setString('babies', jsonEncode(babies));
    notifyListeners();
  }

  Future<void> addScreening(Map<String, dynamic> item) async {
    screenings.insert(0, item);
    await _saveScreenings();
  }

  Future<void> toggleFavorite(String id) async {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }

    await prefs.setStringList('favorites', favorites.toList());
    notifyListeners();
  }

  Future<void> saveProfile(String name, String userEmail) async {
    userName = name;
    email = userEmail;
    await prefs.setString('userName', name);
    await prefs.setString('email', userEmail);
    notifyListeners();
  }

  Future<void> addBaby(Map<String, dynamic> baby) async {
    babies.add({
      ...baby,
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
    });
    await _saveBabies();
  }

  Future<void> saveScale(int value) async {
    textScale = value;
    await prefs.setInt('textScale', value);
    notifyListeners();
  }
}

class Article {
  final String id;
  final String title;
  final String category;
  final String description;
  final String image;
  final String readTime;
  final List<String> headings;
  final List<String> paragraphs;

  const Article(
      this.id,
      this.title,
      this.category,
      this.description,
      this.image,
      this.readTime,
      this.headings,
      this.paragraphs,
      );
}

final articles = <Article>[
  Article(
    'bilirubin',
    'Apa Itu Bilirubin?',
    'Bilirubin',
    'Kenali zat kuning yang terbentuk saat sel darah merah dipecah.',
    '💧',
    '5 menit',
    [
      'Apa itu bilirubin?',
      'Mengapa kadarnya meningkat?',
      'Tanda dan gejala',
      'Pemeriksaan dan penanganan',
    ],
    [
      'Bilirubin adalah pigmen berwarna kuning yang terbentuk ketika tubuh memecah sel darah merah. Hati membantu memproses bilirubin agar dapat dikeluarkan dari tubuh.',
      'Pada bayi baru lahir, kadar bilirubin dapat meningkat karena pergantian sel darah merah berlangsung lebih cepat dan fungsi hati masih berkembang.',
      'Kulit atau bagian putih mata yang tampak kekuningan dapat menjadi tanda jaundice. Perubahan warna saja tidak cukup untuk menentukan kadar bilirubin.',
      'Penilaian dilakukan oleh tenaga kesehatan melalui pemeriksaan bilirubin, misalnya TcB atau TSB. Ikuti jadwal pemeriksaan dan anjuran klinis.',
    ],
  ),
  Article(
    'jaundice',
    'Mengenal Jaundice',
    'Bilirubin',
    'Tanda, penyebab, dan cara memahami ikterus neonatal.',
    '👶',
    '4 menit',
    [
      'Apa itu jaundice?',
      'Penyebab',
      'Kapan perlu diperiksa?',
    ],
    [
      'Jaundice atau ikterus adalah kondisi ketika kulit dan mata bayi tampak kuning akibat peningkatan bilirubin.',
      'Penyebabnya beragam, termasuk proses adaptasi normal setelah lahir maupun kondisi medis yang membutuhkan evaluasi.',
      'Segera hubungi tenaga kesehatan bila bayi tampak sangat kuning, sulit dibangunkan, tidak mau menyusu, demam, atau menunjukkan perilaku yang tidak biasa.',
    ],
  ),
  Article(
    'cleft',
    'Mengenal Bibir Sumbing',
    'Cleft Lip and Palate',
    'Informasi dasar tentang celah bibir dan langit-langit.',
    '🩷',
    '6 menit',
    [
      'Apa itu celah bibir dan langit-langit?',
      'Nutrisi dan menyusui',
      'Perawatan dan tindak lanjut',
    ],
    [
      'Cleft lip dan cleft palate merupakan kondisi bawaan ketika jaringan pembentuk bibir atau langit-langit tidak menyatu sepenuhnya selama perkembangan janin.',
      'Sebagian bayi memerlukan strategi pemberian makan khusus. Tenaga kesehatan dapat membantu memilih posisi, alat bantu, dan pemantauan pertumbuhan yang sesuai.',
      'Rencana perawatan bersifat individual dan dapat melibatkan tim multidisiplin. Konsultasikan pilihan perawatan dan waktu tindakan dengan tim medis.',
    ],
  ),
  Article(
    'feeding',
    'Nutrisi dan Menyusui',
    'Cleft Lip and Palate',
    'Panduan umum pemberian makan bayi dengan celah bibir atau langit-langit.',
    '🍼',
    '5 menit',
    [
      'Tantangan pemberian makan',
      'Dukungan yang tersedia',
      'Pemantauan',
    ],
    [
      'Beberapa bayi dengan celah langit-langit mengalami kesulitan membentuk tekanan isap yang efektif.',
      'Konselor laktasi dan tim perawatan dapat mengajarkan posisi serta penggunaan alat bantu yang sesuai.',
      'Pantau kecukupan asupan dan kenaikan berat badan bersama tenaga kesehatan.',
    ],
  ),
  Article(
    'nasal',
    'Mengenal Nasal Stent',
    'Cleft Lip and Palate',
    'Mengenal alat bantu yang mungkin digunakan pada sebagian bayi.',
    '🌸',
    '4 menit',
    [
      'Apa itu nasal stent?',
      'Perawatan',
      'Kontrol',
    ],
    [
      'Nasal stent adalah alat yang pada kondisi tertentu digunakan sebagai bagian dari rencana perawatan hidung.',
      'Penggunaan dan perawatannya harus mengikuti instruksi tim klinis. Jangan mengubah posisi atau membersihkan alat dengan cara yang belum diajarkan.',
      'Hubungi tim perawatan jika alat bergeser, menimbulkan luka, atau bayi tampak tidak nyaman.',
    ],
  ),
  Article(
    'care',
    'Perawatan Bayi Setelah Lahir',
    'Bayi',
    'Tips umum menjaga kenyamanan dan kesehatan bayi baru lahir.',
    '🤱',
    '4 menit',
    [
      'Kebersihan',
      'Pemberian makan',
      'Pemantauan',
    ],
    [
      'Cuci tangan sebelum menyentuh bayi dan jaga kebersihan perlengkapan.',
      'Berikan ASI atau asupan sesuai anjuran tenaga kesehatan dan perhatikan tanda bayi cukup minum.',
      'Ikuti jadwal kunjungan neonatal, imunisasi, dan pemantauan tumbuh kembang.',
    ],
  ),
  Article(
    'skin',
    'Perawatan Kulit Bayi',
    'Kesehatan',
    'Perawatan kulit bayi yang lembut dan aman.',
    '🌼',
    '3 menit',
    [
      'Mandi dan kebersihan',
      'Kulit kering atau iritasi',
      'Kapan berkonsultasi',
    ],
    [
      'Gunakan air hangat suam-suam kuku dan produk lembut yang sesuai untuk bayi.',
      'Hindari penggunaan produk berpewangi kuat dan hentikan produk yang menyebabkan iritasi.',
      'Konsultasikan ruam yang meluas, luka, atau disertai demam kepada tenaga kesehatan.',
    ],
  ),
  Article(
    'growth',
    'Pemantauan Tumbuh Kembang Bayi',
    'Bayi',
    'Mengapa pemantauan rutin penting untuk si kecil.',
    '📈',
    '3 menit',
    [
      'Apa yang dipantau?',
      'Catatan orang tua',
      'Konsultasi',
    ],
    [
      'Pemantauan mencakup berat badan, panjang badan, lingkar kepala, dan perkembangan sesuai usia.',
      'Catat hasil pengukuran dan perubahan pola makan atau perilaku bayi.',
      'Diskusikan hasil pengukuran dengan tenaga kesehatan; satu angka saja tidak cukup untuk menyimpulkan kondisi bayi.',
    ],
  ),
];

class NewbornCareApp extends StatelessWidget {
  const NewbornCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NewbornCare Assistant',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: bg,
          colorScheme: ColorScheme.fromSeed(
            seedColor: pink,
            primary: pink,
          ),
          textTheme: GoogleFonts.nunitoTextTheme().apply(
            bodyColor: maroon,
            displayColor: maroon,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: bg,
            foregroundColor: maroon,
            elevation: 0,
            centerTitle: true,
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Text(
                '💗  NewbornCare Assistant',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: pink,
                ),
              ),
              const SizedBox(height: 35),
              const Text('🤱🏻', style: TextStyle(fontSize: 120)),
              const SizedBox(height: 20),
              const Text(
                'Teman Perjalanan\nBunda & Si Kecil',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Edukasi, skrining, dan panduan kesehatan bayi dalam satu aplikasi yang hangat dan terpercaya.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15),
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Mulai Sekarang',
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OnboardingScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final page = PageController();
  int index = 0;

  final titles = [
    'Dukung Tumbuh Kembang Si Kecil',
    'Pantau Kesehatan dengan Mudah',
    'Informasi untuk Setiap Perjalanan',
  ];

  final desc = [
    'Akses informasi, pantau kesehatan, dan dapatkan tips terbaik untuk buah hati Anda.',
    'Catat hasil pemeriksaan dan simpan riwayat si kecil dalam satu tempat.',
    'Pelajari bilirubin, perawatan bayi, serta cleft lip and palate.',
  ];

  void goHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MainShell()),
          (_) => false,
    );
  }

  @override
  void dispose() {
    page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: goHome,
                  child: const Text('Lewati'),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: page,
                  itemCount: 3,
                  onPageChanged: (value) {
                    setState(() => index = value);
                  },
                  itemBuilder: (_, i) => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        i == 0
                            ? '👶🏻🧸'
                            : i == 1
                            ? '💗🩺'
                            : '🤱🏻🌷',
                        style: const TextStyle(fontSize: 100),
                      ),
                      const SizedBox(height: 35),
                      Text(
                        titles[i],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        desc[i],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  3,
                      (i) => Container(
                    margin: const EdgeInsets.all(4),
                    width: index == i ? 20 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: index == i ? pink : softPink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: index == 2 ? 'Mulai' : 'Lanjutkan',
                onTap: () {
                  if (index < 2) {
                    page.nextPage(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                    );
                  } else {
                    goHome();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Material(
          color: bg,
          child: IndexedStack(
            index: tab,
            children: [
              HomeScreen(onTab: (value) => setState(() => tab = value)),
              const EducationScreen(),
              const ScreeningScreen(),
              const ProfileScreen(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: pink.withOpacity(.12),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedIndex: tab,
          onDestinationSelected: (value) {
            setState(() => tab = value);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Edukasi',
            ),
            NavigationDestination(
              icon: Icon(Icons.water_drop_outlined),
              selectedIcon: Icon(Icons.water_drop),
              label: 'Skrining',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onTab;

  const HomeScreen({super.key, required this.onTab});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      children: [
        Row(
          children: [
            const CircleAvatar(
              backgroundColor: softPink,
              child: Text('👩🏻', style: TextStyle(fontSize: 25)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${AppStore.instance.userName} 👋',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text('Bagaimana kabar Bunda hari ini?'),
                ],
              ),
            ),
            IconButton(
              onPressed: () => showInfo(
                context,
                'Notifikasi',
                'Belum ada notifikasi baru.',
              ),
              icon: const Icon(
                Icons.notifications_none,
                color: maroon,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            hintText: 'Cari edukasi, skrining, atau artikel...',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
          onSubmitted: (query) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EducationScreen(initialQuery: query),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        const SectionTitle('Kategori Utama'),
        Row(
          children: [
            CategoryItem(
              '💧',
              'Skrining\nBilirubin',
                  () => onTab(2),
            ),
            CategoryItem(
              '👶',
              'Edukasi\nBilirubin',
                  () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EducationScreen(
                    filter: 'Bilirubin',
                  ),
                ),
              ),
            ),
            CategoryItem(
              '🩷',
              'Edukasi\nBibir Sumbing',
                  () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EducationScreen(
                    filter: 'Cleft Lip and Palate',
                  ),
                ),
              ),
            ),
            CategoryItem(
              '📖',
              'Edukasi\nLainnya',
                  () => onTab(1),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SectionTitle('Sorotan untuk Bunda'),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFA99BD8), Color(0xFFD6C9F2)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kenali Bilirubin Bayi',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 19,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Penyebab, tanda, dan cara memahami jaundice pada bayi.',
                      style: TextStyle(color: Colors.white),
                    ),
                    TextButton(
                      onPressed: () => openArticle(context, articles[0]),
                      child: const Text(
                        'Pelajari Sekarang →',
                        style: TextStyle(
                          color: maroon,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Text('👶🏻💧', style: TextStyle(fontSize: 55)),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionTitle(
          'Edukasi Populer',
          action: 'Lihat Semua',
          onAction: () => onTab(1),
        ),
        ...articles
            .where((article) => ['cleft', 'bilirubin'].contains(article.id))
            .map((article) => ArticleTile(article: article)),
        const SizedBox(height: 10),
        const Text(
          'Informasi dalam aplikasi ini bersifat edukasi dan tidak menggantikan pemeriksaan tenaga kesehatan.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}

class EducationScreen extends StatefulWidget {
  final String? filter;
  final String? initialQuery;

  const EducationScreen({
    super.key,
    this.filter,
    this.initialQuery,
  });

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  late String category = widget.filter ?? 'Semua';
  late String query = widget.initialQuery ?? '';

  final categories = [
    'Semua',
    'Bilirubin',
    'Bayi',
    'Kesehatan',
    'Cleft Lip and Palate',
  ];

  @override
  Widget build(BuildContext context) {
    final shown = articles.where((article) {
      final categoryMatch =
          category == 'Semua' || article.category == category;
      final queryMatch =
          article.title.toLowerCase().contains(query.toLowerCase()) ||
              article.description.toLowerCase().contains(query.toLowerCase());

      return categoryMatch && queryMatch;
    }).toList();

    return Material(
      color: bg,
      child: Column(
        children: [
          const SizedBox(height: 15),
          const Text(
            'Edukasi',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari artikel edukasi...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories
                  .map(
                    (item) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(item),
                    selected: category == item,
                    selectedColor: softPink,
                    onSelected: (_) {
                      setState(() => category = item);
                    },
                  ),
                ),
              )
                  .toList(),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('Artikel tidak ditemukan.'))
                : ListView(
              padding: const EdgeInsets.all(14),
              children: shown
                  .map((article) => ArticleTile(article: article))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({
    super.key,
    required this.article,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  final tts = FlutterTts();
  bool speaking = false;

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    final store = AppStore.instance;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              store.favorites.contains(article.id)
                  ? Icons.bookmark
                  : Icons.bookmark_border,
              color: pink,
            ),
            onPressed: () => store.toggleFavorite(article.id),
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => Share.share(
              '${article.title}\n${article.description}',
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            height: 175,
            decoration: BoxDecoration(
              color: softPink,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                article.image,
                style: const TextStyle(fontSize: 90),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Chip(
            label: Text('Edukasi ${article.category}'),
            backgroundColor: softPink,
            side: BorderSide.none,
          ),
          Text(
            article.title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '◷  ${article.readTime} membaca   •   Edukasi dasar',
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 16),
          const Text(
            'Dalam artikel ini',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          ...article.headings.asMap().entries.map(
                (entry) => ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.play_circle_fill,
                color: pink,
              ),
              title: Text(entry.value),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Bagian: ${entry.value}'),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          ...article.headings.asMap().entries.map(
                (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.value,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.paragraphs[entry.key],
                    style: TextStyle(
                      fontSize: 16 + store.textScale.toDouble(),
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9D6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Catatan: Artikel ini merupakan informasi edukasi. Untuk diagnosis dan keputusan perawatan, konsultasikan kondisi bayi dengan tenaga kesehatan.',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    if (speaking) {
                      await tts.stop();
                      setState(() => speaking = false);
                    } else {
                      await tts.setLanguage('id-ID');
                      await tts.speak(
                        '${article.title}. ${article.paragraphs.join(' ')}',
                      );
                      setState(() => speaking = true);
                    }
                  },
                  icon: Icon(
                    speaking ? Icons.stop : Icons.play_arrow,
                  ),
                  label: Text(
                    speaking ? 'Hentikan Audio' : 'Putar Audio',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => StatefulBuilder(
                      builder: (ctx, setSheetState) => Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Ukuran tulisan'),
                            Slider(
                              value: store.textScale.toDouble(),
                              min: 0,
                              max: 8,
                              divisions: 4,
                              onChanged: (value) {
                                store.saveScale(value.round());
                                setSheetState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.text_fields),
                label: const Text('Aa'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ScreeningScreen extends StatelessWidget {
  const ScreeningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (_, __) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const SizedBox(height: 8),
          const Text(
            'Skrining',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          Container(
            margin: const EdgeInsets.only(top: 18),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: softPink,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              children: [
                const Text('💧', style: TextStyle(fontSize: 48)),
                const Text(
                  'Skrining Bilirubin',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Text(
                  'Pantau dan catat hasil pemeriksaan bilirubin si kecil dengan mudah.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  text: 'Mulai Skrining',
                  onTap: () => showScreeningOptions(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle(
            'Riwayat Skrining',
            action: 'Lihat Semua',
            onAction: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const HistoryScreen(),
                ),
              );
            },
          ),
          if (AppStore.instance.screenings.isEmpty)
            const EmptyCard(
              text: 'Belum ada hasil pemeriksaan yang disimpan.',
            )
          else
            ...AppStore.instance.screenings
                .take(5)
                .map((item) => ScreeningTile(data: item)),
          const SizedBox(height: 20),
          const Text(
            'Informasi tanda bahaya',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Text(
                'Segera cari pertolongan medis jika bayi sulit dibangunkan, tidak mau menyusu, demam, tampak sangat kuning, atau menunjukkan gejala yang mengkhawatirkan. Jangan menunda pemeriksaan untuk mengandalkan aplikasi ini.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

void showScreeningOptions(BuildContext context) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(24),
      ),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Pilih jenis skrining',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          ListTile(
            leading: const Icon(Icons.edit_note, color: pink),
            title: const Text('Catat hasil TcB'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScreeningForm(type: 'TcB'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.science_outlined, color: pink),
            title: const Text('Catat hasil TSB'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ScreeningForm(type: 'TSB'),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.center_focus_strong, color: pink),
            title: const Text('BiliCam (eksperimen)'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BiliCamScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined, color: pink),
            title: const Text('Mode Kamera Penelitian'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ResearchCameraScreen(),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );
}

class ScreeningForm extends StatefulWidget {
  final String type;

  const ScreeningForm({
    super.key,
    required this.type,
  });

  @override
  State<ScreeningForm> createState() => _ScreeningFormState();
}

class _ScreeningFormState extends State<ScreeningForm> {
  final form = GlobalKey<FormState>();
  final value = TextEditingController();
  final note = TextEditingController();

  DateTime date = DateTime.now();
  String? babyId;

  @override
  void dispose() {
    value.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pencatatan ${widget.type}'),
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Data pemeriksaan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Profil bayi',
              ),
              items: AppStore.instance.babies
                  .map(
                    (baby) => DropdownMenuItem<String>(
                  value: baby['id'] as String,
                  child: Text(baby['name'] as String),
                ),
              )
                  .toList(),
              onChanged: (value) => babyId = value,
              validator: (value) =>
              value == null ? 'Pilih profil bayi' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Hasil ${widget.type}',
                suffixText: 'mg/dL',
              ),
              validator: (input) {
                final number = double.tryParse(
                  (input ?? '').replaceAll(',', '.'),
                );

                if (number == null || number <= 0 || number > 50) {
                  return 'Masukkan nilai yang valid';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Tanggal pemeriksaan: ${DateFormat('dd MMM yyyy').format(date)}',
              ),
              trailing: const Icon(Icons.calendar_month),
              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  initialDate: date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );

                if (selected != null) {
                  setState(() => date = selected);
                }
              },
            ),
            TextFormField(
              controller: note,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan tambahan (opsional)',
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              text: 'Simpan Hasil Pemeriksaan',
              onTap: save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;

    final baby = AppStore.instance.babies.firstWhere(
          (item) => item['id'] == babyId,
    );

    await AppStore.instance.addScreening({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'babyId': babyId,
      'babyName': baby['name'],
      'type': widget.type,
      'value': double.parse(value.text.replaceAll(',', '.')),
      'date': date.toIso8601String(),
      'note': note.text,
    });

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tersimpan'),
        content: const Text(
          'Hasil pemeriksaan telah disimpan pada riwayat lokal perangkat.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class ResearchCameraScreen extends StatefulWidget {
  const ResearchCameraScreen({super.key});

  @override
  State<ResearchCameraScreen> createState() =>
      _ResearchCameraScreenState();
}

class _ResearchCameraScreenState extends State<ResearchCameraScreen> {
  XFile? photo;
  final picker = ImagePicker();

  Future<void> take() async {
    try {
      final selected = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (selected != null) {
        setState(() => photo = selected);
      }
    } catch (error) {
      if (mounted) {
        showInfo(
          context,
          'Kamera tidak tersedia',
          'Periksa izin kamera perangkat. $error',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode Kamera Penelitian'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mode penelitian',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Kamera hanya digunakan untuk dokumentasi penelitian dengan persetujuan pengguna. Mode ini TIDAK menghitung bilirubin, memberikan angka hasil, atau menentukan diagnosis dari foto.',
          ),
          const SizedBox(height: 18),
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: softPink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: photo == null
                ? const Center(
              child: Text(
                '📷\nBelum ada foto',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 25),
              ),
            )
                : ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(
                File(photo!.path),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            text: 'Buka Kamera',
            onTap: take,
          ),
          if (photo != null)
            TextButton(
              onPressed: () => setState(() => photo = null),
              child: const Text('Hapus foto'),
            ),
          const SizedBox(height: 10),
          const Text(
            'Pastikan pencahayaan cukup, wajah bayi tidak terhalang, dan jangan gunakan foto sebagai pengganti pemeriksaan TcB/TSB.',
          ),
        ],
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (_, __) {
        final data = AppStore.instance.screenings;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Skrining'),
          ),
          body: data.isEmpty
              ? const Center(
            child: Text('Belum ada riwayat pemeriksaan.'),
          )
              : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Grafik hasil pemeriksaan tersimpan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (data.length > 1)
                SizedBox(
                  height: 210,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true),
                      titlesData: const FlTitlesData(show: true),
                      lineBarsData: [
                        LineChartBarData(
                          isCurved: true,
                          color: pink,
                          barWidth: 3,
                          dotData: const FlDotData(show: true),
                          spots: data.reversed
                              .toList()
                              .asMap()
                              .entries
                              .map(
                                (entry) => FlSpot(
                              entry.key.toDouble(),
                              (entry.value['value'] as num)
                                  .toDouble(),
                            ),
                          )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ...data.map(
                    (item) => ScreeningTile(data: item),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (_, __) {
        final store = AppStore.instance;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 10),
            const Text(
              'Profil',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 15),
            const Center(
              child: CircleAvatar(
                radius: 42,
                backgroundColor: softPink,
                child: Text('👩🏻', style: TextStyle(fontSize: 42)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              store.userName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              store.email.isEmpty ? 'Email belum diatur' : store.email,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ProfileMenu(
              icon: Icons.edit,
              title: 'Edit Profil',
              onTap: () => editProfile(context),
            ),
            ProfileMenu(
              icon: Icons.child_care,
              title: 'Profil Bayi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BabyProfilesScreen(),
                  ),
                );
              },
            ),
            ProfileMenu(
              icon: Icons.history,
              title: 'Riwayat Skrining',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HistoryScreen(),
                  ),
                );
              },
            ),
            ProfileMenu(
              icon: Icons.favorite_border,
              title: 'Favorit Artikel',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FavoritesScreen(),
                  ),
                );
              },
            ),
            ProfileMenu(
              icon: Icons.notifications_none,
              title: 'Pengaturan Notifikasi',
              onTap: () => showInfo(
                context,
                'Notifikasi',
                'Pengaturan notifikasi akan tersedia saat layanan notifikasi dikonfigurasi.',
              ),
            ),
            ProfileMenu(
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              onTap: () => showInfo(
                context,
                'NewbornCare Assistant',
                'Your Companion in Newborn Care. Aplikasi edukasi dan pencatatan kesehatan bayi. Versi 1.0.0.',
              ),
            ),
            ProfileMenu(
              icon: Icons.help_outline,
              title: 'Bantuan & Dukungan',
              onTap: () => showInfo(
                context,
                'Bantuan',
                'Gunakan menu Edukasi untuk membaca artikel dan Skrining untuk mencatat hasil pemeriksaan.',
              ),
            ),
            ProfileMenu(
              icon: Icons.logout,
              title: 'Keluar Akun',
              onTap: () => showInfo(
                context,
                'Keluar Akun',
                'Versi ini menggunakan penyimpanan lokal tanpa sistem autentikasi akun.',
              ),
            ),
          ],
        );
      },
    );
  }
}

class BabyProfilesScreen extends StatelessWidget {
  const BabyProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
          title: const Text('Profil Bayi'),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: pink,
          onPressed: () => showAddBaby(context),
          child: const Icon(Icons.add, color: Colors.white),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: AppStore.instance.babies.map((baby) {
            final birthDate =
                DateTime.tryParse(baby['birth'] ?? '') ?? DateTime.now();

            return Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: softPink,
                  child: Text('👶'),
                ),
                title: Text(baby['name'] ?? ''),
                subtitle: Text(
                  '${baby['gender']} • Lahir ${DateFormat('dd MMM yyyy').format(birthDate)}',
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

void showAddBaby(BuildContext context) {
  final name = TextEditingController();
  String gender = 'Belum diatur';
  DateTime birth = DateTime.now();

  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: const Text('Tambah Profil Bayi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'Nama bayi',
              ),
            ),
            DropdownButtonFormField<String>(
              value: gender,
              items: [
                'Belum diatur',
                'Laki-laki',
                'Perempuan',
              ]
                  .map(
                    (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                ),
              )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setDialogState(() => gender = value);
                }
              },
            ),
            TextButton(
              onPressed: () async {
                final selected = await showDatePicker(
                  context: ctx,
                  initialDate: birth,
                  firstDate: DateTime(2010),
                  lastDate: DateTime.now(),
                );

                if (selected != null) {
                  setDialogState(() => birth = selected);
                }
              },
              child: Text(
                'Tanggal lahir: ${DateFormat('dd MMM yyyy').format(birth)}',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;

              await AppStore.instance.addBaby({
                'name': name.text.trim(),
                'gender': gender,
                'birth': birth.toIso8601String(),
              });

              if (ctx.mounted) {
                Navigator.pop(ctx);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}

void editProfile(BuildContext context) {
  final name = TextEditingController(
    text: AppStore.instance.userName,
  );
  final email = TextEditingController(
    text: AppStore.instance.email,
  );

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Edit Profil'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nama'),
          ),
          TextField(
            controller: email,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () async {
            await AppStore.instance.saveProfile(
              name.text.trim().isEmpty ? 'Bunda' : name.text.trim(),
              email.text.trim(),
            );

            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppStore.instance,
      builder: (_, __) {
        final list = articles
            .where(
              (article) =>
              AppStore.instance.favorites.contains(article.id),
        )
            .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Favorit Artikel'),
          ),
          body: list.isEmpty
              ? const Center(
            child: Text('Belum ada artikel favorit.'),
          )
              : ListView(
            padding: const EdgeInsets.all(14),
            children: list
                .map((article) => ArticleTile(article: article))
                .toList(),
          ),
        );
      },
    );
  }
}

class ArticleTile extends StatelessWidget {
  final Article article;

  const ArticleTile({
    super.key,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(10),
        leading: Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: softPink,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Center(
            child: Text(
              article.image,
              style: const TextStyle(fontSize: 28),
            ),
          ),
        ),
        title: Text(
          article.title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          article.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: pink,
        ),
        onTap: () => openArticle(context, article),
      ),
    );
  }
}

void openArticle(BuildContext context, Article article) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ArticleDetailScreen(article: article),
    ),
  );
}

class ScreeningTile extends StatelessWidget {
  final Map<String, dynamic> data;

  const ScreeningTile({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(data['date']?.toString() ?? '');

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(top: 9),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: softPink,
          child: Icon(Icons.show_chart, color: pink),
        ),
        title: Text(
          '${data['type']}  •  ${data['value']} mg/dL',
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${data['babyName']} • ${date == null ? '-' : DateFormat('dd MMM yyyy').format(date)}',
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const CategoryItem(
      this.icon,
      this.label,
      this.onTap, {
        super.key,
      });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: softPink,
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 23),
                ),
              ),
              const SizedBox(height: 7),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const SectionTitle(
      this.title, {
        super.key,
        this.action,
        this.onAction,
      });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              child: Text(
                action!,
                style: const TextStyle(color: pink),
              ),
            ),
        ],
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: pink,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class ProfileMenu extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileMenu({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 7),
      child: ListTile(
        leading: Icon(icon, color: pink),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class EmptyCard extends StatelessWidget {
  final String text;

  const EmptyCard({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.black54),
      ),
    );
  }
}

void showInfo(
    BuildContext context,
    String title,
    String message,
    ) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    ),
  );
}