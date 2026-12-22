/// Data satu akun: satu Bunda, satu bayi.
library;

enum ExamType {
  tcb('TcB'),
  tsb('TSB'),
  camera('Cek kamera');

  const ExamType(this.label);
  final String label;

  /// TcB/TSB dari nakes. Hasil kamera hanya perkiraan.
  bool get isLab => this != ExamType.camera;
}

class Baby {
  const Baby({
    required this.name,
    required this.birth,
    this.gender = 'Perempuan',
    this.gestationWeeks,
    this.birthWeightGram,
    this.watchBilirubin = false,
    this.watchCleft = false,
    this.cleftOperated = false,
  });

  final String name;

  /// Tanggal DAN jam lahir. Umur bayi dihitung dalam jam.
  final DateTime birth;
  final String gender;
  final int? gestationWeeks;
  final int? birthWeightGram;

  /// Perhatian khusus yang dipilih Bunda.
  final bool watchBilirubin;
  final bool watchCleft;
  final bool cleftOperated;

  int ageHoursAt(DateTime time) => time.difference(birth).inHours;

  Baby copyWith({
    String? name,
    DateTime? birth,
    String? gender,
    int? gestationWeeks,
    int? birthWeightGram,
    bool? watchBilirubin,
    bool? watchCleft,
    bool? cleftOperated,
  }) => Baby(
    name: name ?? this.name,
    birth: birth ?? this.birth,
    gender: gender ?? this.gender,
    gestationWeeks: gestationWeeks ?? this.gestationWeeks,
    birthWeightGram: birthWeightGram ?? this.birthWeightGram,
    watchBilirubin: watchBilirubin ?? this.watchBilirubin,
    watchCleft: watchCleft ?? this.watchCleft,
    cleftOperated: cleftOperated ?? this.cleftOperated,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'birth': birth.toIso8601String(),
    'gender': gender,
    'gestationWeeks': gestationWeeks,
    'birthWeightGram': birthWeightGram,
    'watchBilirubin': watchBilirubin,
    'watchCleft': watchCleft,
    'cleftOperated': cleftOperated,
  };

  factory Baby.fromJson(Map<String, dynamic> j) => Baby(
    name: j['name'] as String,
    birth: DateTime.parse(j['birth'] as String),
    gender: j['gender'] as String? ?? 'Perempuan',
    gestationWeeks: j['gestationWeeks'] as int?,
    birthWeightGram: j['birthWeightGram'] as int?,
    watchBilirubin: j['watchBilirubin'] as bool? ?? false,
    watchCleft: j['watchCleft'] as bool? ?? false,
    cleftOperated: j['cleftOperated'] as bool? ?? false,
  );
}

/// Satu hasil bilirubin.
class Exam {
  const Exam({
    required this.id,
    required this.type,
    required this.time,
    required this.mgDl,
    this.note = '',
  });

  final String id;
  final ExamType type;

  /// Waktu pemeriksaan, bukan waktu dicatat.
  final DateTime time;
  final double mgDl;
  final String note;

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'time': time.toIso8601String(),
    'mgDl': mgDl,
    'note': note,
  };

  factory Exam.fromJson(Map<String, dynamic> j) => Exam(
    id: j['id'] as String,
    type: ExamType.values.byName(j['type'] as String),
    time: DateTime.parse(j['time'] as String),
    mgDl: (j['mgDl'] as num).toDouble(),
    note: j['note'] as String? ?? '',
  );
}

/// Jadwal kontrol.
class Visit {
  const Visit({
    required this.id,
    required this.title,
    required this.place,
    required this.date,
  });

  final String id;
  final String title;
  final String place;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'place': place,
    'date': date.toIso8601String(),
  };

  factory Visit.fromJson(Map<String, dynamic> j) => Visit(
    id: j['id'] as String,
    title: j['title'] as String,
    place: j['place'] as String? ?? '',
    date: DateTime.parse(j['date'] as String),
  );
}

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.email,
    this.baby,
    this.exams = const [],
    this.visits = const [],
    this.doctorNote = '',
    this.savedArticles = const {},
    this.textScale = 0,
  });

  final String id;
  final String name;
  final String email;

  /// null sampai data bayi diisi.
  final Baby? baby;
  final List<Exam> exams;
  final List<Visit> visits;
  final String doctorNote;
  final Set<String> savedArticles;

  /// Tambahan ukuran huruf artikel (0, 2, atau 4).
  final int textScale;

  Account copyWith({
    String? name,
    Baby? baby,
    List<Exam>? exams,
    List<Visit>? visits,
    String? doctorNote,
    Set<String>? savedArticles,
    int? textScale,
  }) => Account(
    id: id,
    name: name ?? this.name,
    email: email,
    baby: baby ?? this.baby,
    exams: exams ?? this.exams,
    visits: visits ?? this.visits,
    doctorNote: doctorNote ?? this.doctorNote,
    savedArticles: savedArticles ?? this.savedArticles,
    textScale: textScale ?? this.textScale,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'baby': baby?.toJson(),
    'exams': [for (final e in exams) e.toJson()],
    'visits': [for (final v in visits) v.toJson()],
    'doctorNote': doctorNote,
    'savedArticles': savedArticles.toList(),
    'textScale': textScale,
  };

  factory Account.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) => [
      for (final item in j[key] as List? ?? const [])
        f(Map<String, dynamic>.from(item as Map)),
    ];
    final baby = j['baby'] as Map?;
    return Account(
      id: j['id'] as String,
      name: j['name'] as String,
      email: j['email'] as String,
      baby: baby == null
          ? null
          : Baby.fromJson(Map<String, dynamic>.from(baby)),
      exams: list('exams', Exam.fromJson),
      visits: list('visits', Visit.fromJson),
      doctorNote: j['doctorNote'] as String? ?? '',
      savedArticles: {
        for (final id in j['savedArticles'] as List? ?? const []) id as String,
      },
      textScale: j['textScale'] as int? ?? 0,
    );
  }
}
