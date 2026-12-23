import 'package:bumiliy/bilicam/models/bilicam_result.dart';
import 'package:bumiliy/bilicam/processing/feature_extractor.dart';
import 'package:bumiliy/bilicam/processing/quality_gate.dart';
import 'package:bumiliy/bilicam/screens/retake_reasons.dart';
import 'package:bumiliy/data/app_store.dart';
import 'package:bumiliy/data/backend.dart';
import 'package:bumiliy/data/format.dart';
import 'package:bumiliy/data/ids.dart';
import 'package:bumiliy/data/youtube_videos.dart';
import 'package:bumiliy/data/models.dart';
import 'package:bumiliy/main.dart';
import 'package:bumiliy/screens/history_screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _birth = DateTime(2026, 12, 20, 12);

Exam _exam(ExamType type, int hours, double value) => Exam(
  id: '$hours',
  type: type,
  time: _birth.add(Duration(hours: hours)),
  mgDl: value,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('daftar, simpan, keluar, lalu masuk lagi', () async {
    final backend = LocalBackend();
    final account = await backend.register(
      name: 'Rina',
      email: ' Rina@Email.com ',
      password: 'rahasia123',
    );
    await backend.save(
      account.copyWith(
        baby: Baby(name: 'Aqila', birth: _birth, watchCleft: true),
        exams: [_exam(ExamType.tsb, 45, 10.4)],
      ),
    );
    await backend.signOut();
    expect(await backend.restoreSession(), isNull);

    await expectLater(
      backend.signIn(email: 'rina@email.com', password: 'salah'),
      throwsA(isA<BackendException>()),
    );
    final again = await backend.signIn(
      email: 'rina@email.com',
      password: 'rahasia123',
    );
    expect(again.baby!.name, 'Aqila');
    expect(again.baby!.watchCleft, isTrue);
    expect(again.exams.single.mgDl, 10.4);
    expect(await backend.restoreSession(), isNotNull);
  });

  test('email yang sama tidak bisa didaftarkan dua kali', () async {
    final backend = LocalBackend();
    await backend.register(name: 'A', email: 'a@b.co', password: '12345678');
    await expectLater(
      backend.register(name: 'B', email: 'A@b.co', password: '12345678'),
      throwsA(isA<BackendException>()),
    );
  });

  test('nomor data: UUID v4 dan tidak kembar', () {
    final ids = {for (var i = 0; i < 1000; i++) newId()};
    expect(ids.length, 1000);
    final uuid = RegExp(
      r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    );
    expect(ids.every(uuid.hasMatch), isTrue);
  });

  test('dua simpan artikel yang cepat tidak saling menimpa', () async {
    final backend = LocalBackend();
    await backend.register(name: 'A', email: 'a@b.co', password: '12345678');
    final store = AppStore.instance;
    await store.init(backend);
    await Future.wait([store.toggleArticle('x'), store.toggleArticle('y')]);
    expect(store.account!.savedArticles, {'x', 'y'});
  });

  test('ringkasan: perubahan hanya antar TcB/TSB', () {
    final rows = summaryRows([
      _exam(ExamType.tcb, 24, 8.1),
      _exam(ExamType.camera, 30, 15),
      _exam(ExamType.tsb, 45, 10.4),
      _exam(ExamType.tsb, 80, 9.4),
    ], Baby(name: 'Aqila', birth: _birth));
    expect(rows.map((r) => r.change), [
      'awal',
      'perkiraan',
      'naik 2,3',
      'turun 1,0',
    ]);
    expect(rows.map((r) => r.age), ['24 jam', '30 jam', '45 jam', '3 hari']);
  });

  test('video YouTube mengikuti kondisi, tautannya benar', () {
    final yellow = videosFor(bilirubin: true, cleft: false);
    final lip = videosFor(bilirubin: false, cleft: true);
    final both = videosFor(bilirubin: true, cleft: true);
    expect(yellow.any((v) => v.cleft), isFalse);
    expect(lip.every((v) => v.cleft), isTrue);
    expect(both.length, yellow.length + lip.length);
    expect(both.any((v) => v.advanced), isFalse);
    expect(both[0].cleft != both[1].cleft, isTrue);
    for (final v in youtubeVideos) {
      expect(v.id, matches(RegExp(r'^[A-Za-z0-9_-]{11}$')));
      expect(v.link.toString(), 'https://www.youtube.com/watch?v=${v.id}');
    }
  });

  test('angka memakai koma', () {
    expect(formatMgDl(9.75), anyOf('9,8', '9,7'));
    expect(parseDecimal('10,4'), 10.4);
    expect(parseDecimal('10.4'), 10.4);
    expect(parseDecimal('abc'), isNull);
  });

  test('setiap masalah foto punya penjelasan', () {
    for (final issue in QualityIssue.values) {
      expect(retakeReasons(quality: [issue]).single.$2, isNotEmpty);
    }
    for (final issue in FeatureIssue.values) {
      expect(retakeReasons(features: [issue]).single.$2, isNotEmpty);
    }
    expect(retakeReasons(status: EstimateStatus.outOfRange), hasLength(1));
  });

  testWidgets('layar pertama adalah pembuka', (tester) async {
    await AppStore.instance.init(LocalBackend());
    await tester.pumpWidget(StoreScope(child: const NewbornCareApp()));
    await tester.pumpAndSettle();
    expect(find.text('Buat akun'), findsOneWidget);
  });
}
