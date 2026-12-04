import 'dart:math';

const String kNovelAiVersion = '3.0.0';

class StoryState {
  String genre;
  String protagonist;
  String companion;
  String antagonist;
  String setting;
  String conflict;
  int chapterCount;
  final List<String> generatedChapters;

  StoryState({
    this.genre = 'fantasi',
    this.protagonist = 'Arlon',
    this.companion = 'Aruna',
    this.antagonist = 'Vormarax',
    this.setting = 'Kota Stellaris',
    this.conflict =
        'segel kristal kuno mulai retak dan mengancam keseimbangan dunia',
    this.chapterCount = 0,
    List<String>? generatedChapters,
  }) : generatedChapters = generatedChapters ?? [];

  void reset() {
    genre = 'fantasi';
    protagonist = 'Arlon';
    companion = 'Aruna';
    antagonist = 'Vormarax';
    setting = 'Kota Stellaris';
    conflict =
        'segel kristal kuno mulai retak dan mengancam keseimbangan dunia';
    chapterCount = 0;
    generatedChapters.clear();
  }
}

class NovelAiEngineV3 {
  final Random _random = Random();
  final StoryState state = StoryState();

  void reset() => state.reset();

  bool canHandle(String rawInput) {
    final lower = rawInput.toLowerCase();
    return _hasAny(lower, [
      'reset cerita',
      'cerita baru',
      'hapus alur',
      'mulai ulang cerita',
      'status cerita',
      'info cerita',
      'data tokoh',
      'ringkasan dunia',
      'lanjut',
      'bab berikut',
      'terusin',
      'sambung',
      'dialog',
      'percakapan',
      'ngobrol antar tokoh',
      'twist',
      'kejutan',
      'konflik baru',
      'premis',
      'sinopsis',
      'ringkasan',
      'buatkan cerita',
      'bikin cerita',
      'tulis cerita',
      'buat cerita',
      'bab 1',
      'cerita tentang',
      'ide cerita',
      'novel tentang',
      'novel genre',
      'kisah',
    ]);
  }

  String generateResponse(String rawInput) {
    final input = rawInput.trim();
    if (input.isEmpty) {
      return 'Tuliskan ide cerita yang kamu mau, misalnya: "Buatkan bab 1 fantasi tokoh Arlon di Kota Kristal". 📖';
    }

    final lower = input.toLowerCase();
    if (_hasAny(lower, [
      'reset cerita',
      'cerita baru',
      'hapus alur',
      'mulai ulang cerita',
    ])) {
      state.reset();
      return 'Memori dunia cerita sudah direset. Sebutkan genre, tokoh, atau latar baru yang ingin kamu bangun! 🔄📖';
    }

    final startsNewStory = _hasAny(lower, [
      'buatkan cerita',
      'bikin cerita',
      'tulis cerita',
      'buat cerita',
      'bab 1',
      'cerita tentang',
      'ide cerita',
      'novel tentang',
      'novel genre',
      'kisah',
    ]);
    if (startsNewStory) state.reset();

    _extractStoryParameters(input, lower);

    if (_hasAny(lower, [
      'status cerita',
      'info cerita',
      'data tokoh',
      'ringkasan dunia',
    ])) {
      return _buildStoryStatus();
    }

    if (_hasAny(lower, [
      'lanjut',
      'bab berikut',
      'terusin',
      'sambung',
    ])) {
      return _composeNextChapter();
    }

    if (_hasAny(lower, ['dialog', 'percakapan', 'ngobrol antar tokoh'])) {
      return _composeDialogueScene();
    }

    if (_hasAny(lower, ['twist', 'kejutan', 'konflik baru'])) {
      return _composePlotTwist();
    }

    if (_hasAny(lower, ['premis', 'sinopsis', 'ringkasan'])) {
      return _composePremise();
    }

    if (startsNewStory) return _composeFullOpeningChapter();

    state.conflict = input;
    return _composeFullOpeningChapter();
  }

  void _extractStoryParameters(String original, String lower) {
    if (lower.contains('misteri') || lower.contains('detektif')) {
      state.genre = 'misteri';
    } else if (lower.contains('romansa') || lower.contains('cinta')) {
      state.genre = 'romansa';
    } else if (lower.contains('horor') ||
        lower.contains('seram') ||
        lower.contains('thriller')) {
      state.genre = 'horor';
    } else if (lower.contains('sci-fi') ||
        lower.contains('masa depan') ||
        lower.contains('robot')) {
      state.genre = 'sci-fi';
    } else if (lower.contains('fantasi') ||
        lower.contains('sihir') ||
        lower.contains('kristal')) {
      state.genre = 'fantasi';
    }

    final heroMatch = RegExp(
      r'\b(?:tokoh utama|tokoh|karakter|bernama|namanya)\s+([A-Za-z]{3,})',
      caseSensitive: false,
    ).firstMatch(original);
    if (heroMatch != null) {
      final name = heroMatch.group(1)!;
      if (!_isStopWord(name.toLowerCase())) {
        state.protagonist = _capitalize(name);
      }
    }

    final companionMatch = RegExp(
      r'\b(?:bersama|dengan|ditemani)\s+([A-Za-z]{3,})',
      caseSensitive: false,
    ).firstMatch(original);
    if (companionMatch != null) {
      final name = companionMatch.group(1)!;
      if (!_isStopWord(name.toLowerCase())) {
        state.companion = _capitalize(name);
      }
    }

    final antagonistMatch = RegExp(
      r'\b(?:antagonis|penjahat|villain)\s+(?:bernama\s+)?([A-Za-z]{3,})',
      caseSensitive: false,
    ).firstMatch(original);
    if (antagonistMatch != null) {
      final name = antagonistMatch.group(1)!;
      if (!_isStopWord(name.toLowerCase())) {
        state.antagonist = _capitalize(name);
      }
    }

    final settingMatch = RegExp(
      r'\b(?:di|latar|berlatar|tempat)\s+([A-Za-z0-9\s]{3,28}?)(?=\s+(?:tentang|dengan|yang|dan|melawan|saat)|$|[.,!?])',
      caseSensitive: false,
    ).firstMatch(original);
    if (settingMatch != null) {
      final place = settingMatch.group(1)!.trim();
      if (place.length >= 3 && !_isStopWord(place.toLowerCase())) {
        state.setting = _titleCase(place);
      }
    }

    final themeMatch = RegExp(
      r'\b(?:tentang|mengenai|konflik)\s+(.+?)(?=$|[.!?])',
      caseSensitive: false,
    ).firstMatch(original);
    if (themeMatch != null) {
      final conflict = themeMatch.group(1)!.trim();
      if (conflict.length >= 4) state.conflict = conflict;
    }
  }

  String _composeFullOpeningChapter() {
    state.chapterCount = 1;
    final atmosphere = _pickAtmosphere(state.genre);
    final incident = _pickIncitingIncident(state.genre);
    final chapter = '''
📖 Bab 1 — Awal di ${state.setting}
Genre: ${_capitalize(state.genre)} | Tokoh: ${state.protagonist} & ${state.companion}

$atmosphere ${state.protagonist} berdiri menatap sudut ${state.setting} yang malam itu terasa berbeda dari biasanya. Di tangannya tergenggam catatan lama yang berkaitan dengan ${state.conflict}.

"${state.protagonist}, kalau kita melangkah lebih jauh malam ini, tidak ada jalan kembali," ujar ${state.companion} sambil memeriksa keadaan sekitar.

${state.protagonist} menarik napas panjang. $incident Tanpa ragu, keduanya menyusuri lorong utama ${state.setting}, menyadari bahwa bayangan ${state.antagonist} sudah lebih dulu bergerak di balik layar.

— Ketik "lanjutkan" untuk menyambung ke Bab 2, atau ketik "dialog" untuk memperdalam percakapan tokoh. ✍️''';

    state.generatedChapters
      ..clear()
      ..add(chapter);
    return chapter;
  }

  String _composeNextChapter() {
    if (state.chapterCount == 0) return _composeFullOpeningChapter();

    state.chapterCount++;
    final chapterNumber = state.chapterCount;
    final developments = [
      'Jejak yang mereka temukan di ${state.setting} ternyata mengarah ke ruang arsip tersembunyi yang dijaga pengikut ${state.antagonist}.',
      'Saat situasi semakin terdesak, ${state.companion} menemukan petunjuk bahwa ${state.conflict} bukan kebetulan, melainkan bagian dari rencana lama.',
      'Ketegangan memuncak ketika pintu keluar utama ${state.setting} tertutup rapat, memaksa ${state.protagonist} mengambil keputusan berisiko.',
    ];
    final cliffhangers = [
      'Di balik dinding yang terbuka, sebuah cahaya menampilkan simbol yang sama persis dengan milik ${state.protagonist}.',
      'Sebelum mereka sempat mengamankan bukti itu, langkah berat terdengar dari balik bayangan.',
      'Pesan terakhir di atas meja hanya berisi tiga kata: "Jangan percaya siapa pun."',
    ];
    final development = developments[_random.nextInt(developments.length)];
    final cliffhanger = cliffhangers[_random.nextInt(cliffhangers.length)];
    final chapter = '''
📖 Bab $chapterNumber — Jejak di Balik ${state.setting}

Petunjuk itu membawa tokoh utama ${state.protagonist} dan ${state.companion} ke suasana sunyi di ${state.setting}. $development

"Kita harus tetap fokus pada tujuan soal ${state.conflict}," tegas ${state.protagonist}.

$cliffhanger

— Ketik "lanjutkan" untuk Bab ${chapterNumber + 1}, atau "plot twist" untuk kejutan alur. ✍️''';

    state.generatedChapters.add(chapter);
    return chapter;
  }

  String _composeDialogueScene() => '''
💬 Adegan Dialog — ${state.setting}

${state.companion}: "Kamu yakin informasi soal ${state.conflict} ini bisa dipercaya? Bagaimana kalau ini jebakan dari ${state.antagonist}?"

${state.protagonist}: (Menatap peta dengan tenang) "Justru karena terlihat seperti jebakan, dia tidak akan menyangka kita datang lebih cepat."

${state.companion}: "Baik. Aku mengawasi jalur utara ${state.setting}. Begitu ada tanda bahaya, langsung beri isyarat."

${state.protagonist}: "Sepakat. Jangan bergerak sendirian." ✍️''';

  String _composePlotTwist() {
    final twists = [
      '🔀 Plot Twist: Sosok yang mengirim petunjuk anonim untuk membantu ${state.protagonist} ternyata orang terdekat ${state.antagonist} yang diam-diam membelot.',
      '🔀 Plot Twist: Masalah mengenai ${state.conflict} sengaja dipicu untuk menguji apakah ${state.protagonist} layak memegang rahasia ${state.setting}.',
      '🔀 Plot Twist: ${state.companion} menyadari bahwa halaman terakhir catatan yang mereka kejar ditulis dengan tangan ${state.protagonist} sendiri.',
    ];
    return twists[_random.nextInt(twists.length)];
  }

  String _composePremise() => '''
📜 Premis Novel (${_capitalize(state.genre)})

• Latar Utama: ${state.setting}
• Protagonis: ${state.protagonist} (didampingi ${state.companion})
• Antagonis: ${state.antagonist}
• Sinopsis Singkat: Di ${state.setting}, kehidupan ${state.protagonist} berubah ketika ${state.conflict}. Bersama ${state.companion}, ia harus berpacu dengan waktu sebelum ${state.antagonist} memanfaatkan situasi.

Ketik "buatkan bab 1" untuk menulis pembuka ceritanya! 📖''';

  String _buildStoryStatus() => '''
🗂️ Data Dunia Cerita Aktif (v$kNovelAiVersion)
• Genre: ${_capitalize(state.genre)}
• Tokoh Utama: ${state.protagonist}
• Pendamping: ${state.companion}
• Antagonis: ${state.antagonist}
• Latar: ${state.setting}
• Konflik: ${state.conflict}
• Jumlah Bab Terbuat: ${state.chapterCount} bab 📌''';

  String _pickAtmosphere(String genre) {
    switch (genre) {
      case 'misteri':
        return 'Kabut tipis menyelimuti lampu jalan yang meredup, menyisakan tanda tanya di setiap sudut.';
      case 'romansa':
        return 'Langit senja memantulkan warna keemasan di jendela, membawa suasana hangat sekaligus canggung.';
      case 'horor':
        return 'Angin dingin berembus melewati lorong sunyi, sementara detak jam terdengar seperti hitung mundur.';
      case 'sci-fi':
        return 'Cahaya panel hologram berpendar biru di sepanjang menara kota.';
      default:
        return 'Cahaya kristal ungu berpendar lembut di langit malam, memancarkan energi kuno.';
    }
  }

  String _pickIncitingIncident(String genre) {
    switch (genre) {
      case 'misteri':
        return 'Sebuah amplop tanpa nama ditemukan di lokasi kejadian, berisi kode yang hanya mereka berdua pahami.';
      case 'romansa':
        return 'Sebuah janji lama yang sempat tertunda kembali mempertemukan mereka di tempat yang sama.';
      case 'horor':
        return 'Pintu ruangan yang seharusnya terkunci tiba-tiba terbuka sedikit dengan sendirinya.';
      case 'sci-fi':
        return 'Sinyal darurat dari sektor terlarang masuk ke perangkat komunikasi mereka bersamaan.';
      default:
        return 'Sebuah segel cahaya mendadak aktif dan menunjukkan arah menuju kekuatan yang tersembunyi.';
    }
  }

  bool _hasAny(String text, List<String> patterns) =>
      patterns.any(text.contains);

  bool _isStopWord(String word) {
    const stopWords = {
      'dan',
      'yang',
      'atau',
      'untuk',
      'dari',
      'pada',
      'ini',
      'itu',
      'cerita',
      'novel',
      'fantasi',
      'misteri',
      'romansa',
      'horor',
      'bab',
      'utama',
      'tokoh',
      'karakter',
      'antagonis',
      'penjahat',
      'villain',
      'bersama',
      'dengan',
      'tentang',
      'konflik',
    };
    return stopWords.contains(word);
  }

  String _capitalize(String value) =>
      value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

  String _titleCase(String value) => value
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map(_capitalize)
      .join(' ');
}
