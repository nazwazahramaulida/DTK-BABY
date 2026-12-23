import 'package:bumiliy_education/bumiliy_education.dart'
    show
        ArticlePage,
        BumiliyEducation,
        BumiliyEducationScope,
        EducationHost,
        EducationPalette,
        EducationRepository,
        GlossaryPage;
import 'package:bumiliy_education/bumiliy_education.dart' as edu;
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/app_store.dart';
import '../data/articles.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'youtube_screen.dart';

/// Penghubung antara aplikasi dan paket edukasi: warna ikut tema aplikasi.
class _EducationHost extends EducationHost {
  const _EducationHost();

  @override
  EducationPalette palette(BuildContext context) => const EducationPalette(
    primary: AppColors.pink,
    background: Colors.white,
    surface: AppColors.pinkPale,
    text: AppColors.ink,
    soft: AppColors.pinkSoft,
    secondary: AppColors.border,
  );
}

const _host = _EducationHost();

/// Id artikel di paket edukasi yang dibuka langsung dari layar lain.
abstract final class Lessons {
  static const aboutBilirubin = 'ART-B01';
  static const whyYellow = 'ART-B02';
  static const dangerSigns = 'ART-B07';
  static const aboutCleft = 'ART-C01';
  static const cleftFeeding = 'ART-C04';
}

Future<edu.ArticleEntry?> findLesson(String id) async =>
    (await EducationRepository.shared.catalog()).article(id);

Future<void> openLesson(BuildContext context, String id) async {
  final entry = await findLesson(id);
  if (entry == null || !context.mounted) return;
  await _pushEducation(context, ArticlePage(entry: entry));
}

/// Paket edukasi tanpa tombol pilihan topik, supaya isinya satu topik saja.
/// Topiknya ditentukan lewat `initialModule`.
class _SingleTopicRepository extends EducationRepository {
  @override
  Future<edu.EducationCatalog> catalog() async {
    final all = await super.catalog();
    return edu.EducationCatalog(
      schema: all.schema,
      modules: const [],
      articles: all.articles,
      videos: all.videos,
      greetings: all.greetings,
    );
  }
}

final _singleTopic = _SingleTopicRepository();

const _bilirubin = 'bilirubin';
const _cleft = 'cleft';

/// Buka satu topik sebagai halaman sendiri.
Future<void> _openTopic(BuildContext context, String topic) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BumiliyEducation.center(
          host: _host,
          repository: _singleTopic,
          initialModule: topic,
        ),
      ),
    );

Future<void> openCleftLessons(BuildContext context) =>
    _openTopic(context, _cleft);

Future<void> _pushEducation(BuildContext context, Widget page) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BumiliyEducationScope(host: _host, child: page),
      ),
    );

void openArticle(BuildContext context, Article article) => Navigator.of(context)
    .push(
      MaterialPageRoute<void>(builder: (_) => ArticleScreen(article: article)),
    );

/// Tab Edukasi: paket edukasi (video, narasi, kuis) dan artikel perawatan.
///
/// Topiknya mengikuti perhatian khusus yang dipilih Bunda. Kalau hanya satu,
/// topik lain dibuka lewat tombol di bawah.
class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  bool _care = false;

  @override
  Widget build(BuildContext context) {
    final baby = AppStore.watch(context).baby!;
    final only = baby.watchBilirubin == baby.watchCleft
        ? null // dua-duanya, atau belum ada: tampilkan semua
        : (baby.watchCleft ? _cleft : _bilirubin);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
          child: Row(
            children: [
              const Expanded(child: Text('Edukasi', style: AppText.tabTitle)),
              TextButton.icon(
                onPressed: () => _pushEducation(context, const GlossaryPage()),
                icon: const Icon(Icons.sort_by_alpha_rounded, size: 20),
                label: const Text('Glosarium'),
              ),
              IconButton(
                tooltip: 'Video YouTube',
                onPressed: () => openYoutubeScreen(context),
                color: AppColors.pinkText,
                icon: const Icon(Icons.smart_display_outlined),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: TwoTabs(
            left: switch (only) {
              _bilirubin => 'Bilirubin',
              _cleft => 'Bibir sumbing',
              _ => 'Bilirubin & sumbing',
            },
            right: 'Perawatan bayi',
            showRight: _care,
            onChanged: (v) => setState(() => _care = v),
          ),
        ),
        Expanded(
          child: _care
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [for (final a in articles) ArticleTile(article: a)],
                )
              : BumiliyEducation.center(
                  host: _host,
                  showAppBar: false,
                  repository: only == null ? null : _singleTopic,
                  initialModule: only ?? _bilirubin,
                ),
        ),
        if (only != null && !_care)
          TextButton.icon(
            onPressed: () =>
                _openTopic(context, only == _cleft ? _bilirubin : _cleft),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
            label: Text(
              only == _cleft
                  ? 'Lihat topik lain: bilirubin'
                  : 'Lihat topik lain: bibir sumbing',
            ),
          ),
      ],
    );
  }
}

class ArticleTile extends StatelessWidget {
  const ArticleTile({super.key, required this.article});
  final Article article;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => openArticle(context, article),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.pinkSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.child_care_rounded,
              color: AppColors.pinkText,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                Text(
                  '${article.category}, ${article.readTime}',
                  style: AppText.small,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    ),
  );
}

class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.article});
  final Article article;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  final _tts = FlutterTts();
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    void done() {
      if (mounted) setState(() => _speaking = false);
    }

    _tts
      ..setCompletionHandler(done)
      ..setCancelHandler(done)
      ..setErrorHandler((_) => done());
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _toggleSpeech() async {
    if (_speaking) {
      setState(() => _speaking = false);
      await _tts.stop();
      return;
    }
    final a = widget.article;
    setState(() => _speaking = true);
    try {
      await _tts.setLanguage('id-ID');
      await _tts.setSpeechRate(0.45);
      await _tts.speak(
        [
          a.title,
          for (var i = 0; i < a.headings.length; i++) ...[
            a.headings[i],
            a.paragraphs[i],
          ],
        ].join('. '),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _speaking = false);
      showMessage(context, 'Suara tidak tersedia di HP ini.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStore.watch(context);
    final account = store.account!;
    final a = widget.article;
    final saved = account.savedArticles.contains(a.id);
    final bodySize = 17.0 + account.textScale;

    return PageFrame(
      trailing: IconButton(
        tooltip: saved ? 'Hapus dari simpanan' : 'Simpan artikel',
        onPressed: () => trySave(context, store.toggleArticle(a.id)),
        color: saved ? AppColors.pink : AppColors.ink,
        icon: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        ),
      ),
      children: [
        Text('${a.category}, ${a.readTime} baca', style: AppText.small),
        const SizedBox(height: 4),
        Text(a.title, style: AppText.h1.copyWith(fontSize: 30)),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _toggleSpeech,
                style: _softButton,
                icon: Icon(
                  _speaking ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(_speaking ? 'Berhenti' : 'Dengarkan'),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 68,
              child: FilledButton(
                onPressed: () => trySave(context, store.cycleTextScale()),
                style: _softButton.copyWith(
                  padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                child: const Text('Aa', semanticsLabel: 'Ubah ukuran tulisan'),
              ),
            ),
          ],
        ),
        for (var i = 0; i < a.headings.length; i++) ...[
          const SizedBox(height: 20),
          Text(a.headings[i], style: AppText.h2.copyWith(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            a.paragraphs[i],
            style: TextStyle(
              fontSize: bodySize,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Informasi edukasi, bukan pengganti pemeriksaan tenaga kesehatan.',
          style: AppText.small,
        ),
      ],
    );
  }

  static final _softButton = FilledButton.styleFrom(
    backgroundColor: AppColors.pinkSoft,
    foregroundColor: const Color(0xFFA92A5B),
    minimumSize: const Size.fromHeight(50),
  );
}

class SavedArticlesScreen extends StatelessWidget {
  const SavedArticlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = AppStore.watch(context).account!.savedArticles;
    final saved = [
      for (final a in articles)
        if (ids.contains(a.id)) a,
    ];
    return PageFrame(
      title: 'Artikel tersimpan',
      children: [
        if (saved.isEmpty)
          const Text(
            'Belum ada. Tekan ikon penanda di pojok artikel untuk '
            'menyimpannya di sini.',
            style: AppText.small,
          ),
        for (final a in saved) ArticleTile(article: a),
      ],
    );
  }
}
