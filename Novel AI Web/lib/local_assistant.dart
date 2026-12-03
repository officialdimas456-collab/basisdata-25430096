class _KnowledgeEntry {
  final List<String> keywords;
  final String topic;
  final String answer;
  final String example;

  const _KnowledgeEntry(this.keywords, this.topic, this.answer, this.example);
}

class LocalAssistant {
  static final _greeting = RegExp(
    r'^(?:h+a+l+o+|h+e+l+o+|h+a+i+|h+i+|h+e+y+|selamat (?:pagi|siang|sore|malam)|pagi|siang|sore|malam|assalamualaikum|assalamu alaikum|slm|yo)(?:\s+(?:kak|semua))?$',
  );
  static final _greetingPrefix = RegExp(
    r'^(?:h+a+l+o+|h+e+l+o+|h+a+i+|h+i+|h+e+y+|selamat (?:pagi|siang|sore|malam)|pagi|siang|sore|malam|assalamualaikum|assalamu alaikum|slm|yo)\s+',
  );

  String? _lastTopic;
  String? _lastExample;
  String? _storyPremise;
  int _storyChapter = 0;

  void clearContext() {
    _lastTopic = null;
    _lastExample = null;
    _storyPremise = null;
    _storyChapter = 0;
  }

  void restoreContext(
    Iterable<String> previousUserMessages, {
    bool novelMode = false,
  }) {
    clearContext();
    for (final message in previousUserMessages) {
      reply(message, novelMode: novelMode);
    }
  }

  static const _knowledge = [
    _KnowledgeEntry(
      ['primary key', 'kunci utama', 'primary-key'],
      'primary key',
      'Primary key adalah kolom (atau gabungan kolom) yang membedakan setiap baris secara unik. Nilainya tidak boleh duplikat dan biasanya tidak boleh kosong.',
      'Pada tabel Mahasiswa, NIM dapat menjadi primary key karena setiap mahasiswa memiliki NIM berbeda.',
    ),
    _KnowledgeEntry(
      ['foreign key', 'kunci asing', 'foreign-key'],
      'foreign key',
      'Foreign key adalah kolom yang merujuk ke primary key tabel lain. Relasi ini menjaga agar hubungan antardata tetap valid.',
      'Kolom id_pelanggan pada tabel Pesanan dapat merujuk id pada tabel Pelanggan.',
    ),
    _KnowledgeEntry(
      ['normalisasi', 'normalization', 'bentuk normal'],
      'normalisasi basis data',
      'Normalisasi menyusun tabel untuk mengurangi data berulang dan mencegah anomali saat menambah, mengubah, atau menghapus data. Mulailah dengan memastikan setiap kolom menyimpan satu nilai, lalu pisahkan entitas yang berbeda ke tabel terkait.',
      'Data pelanggan sebaiknya disimpan sekali di tabel Pelanggan, lalu dirujuk dari tabel Pesanan menggunakan foreign key.',
    ),
    _KnowledgeEntry(
      ['basis data', 'database', 'dbms'],
      'basis data',
      'Basis data adalah kumpulan data terstruktur yang disimpan dan dikelola agar mudah dicari, diperbarui, dan digunakan. DBMS adalah perangkat lunak untuk mengelola basis data, misalnya PostgreSQL, MySQL, atau SQLite.',
      'Aplikasi toko dapat memakai tabel Produk, Pelanggan, dan Pesanan yang saling berelasi.',
    ),
    _KnowledgeEntry(
      ['flutter', 'widget', 'stateful', 'stateless'],
      'Flutter',
      'Flutter adalah toolkit UI untuk membangun aplikasi dari satu basis kode Dart. Tampilan tersusun dari widget. Gunakan StatelessWidget untuk UI tanpa state lokal yang berubah, dan StatefulWidget ketika UI perlu diperbarui berdasarkan state.',
      'Saat tombol menambah penghitung ditekan, ubah nilai di setState agar widget dirender ulang.',
    ),
    _KnowledgeEntry(
      ['dart', 'bahasa dart'],
      'Dart',
      'Dart adalah bahasa pemrograman yang digunakan Flutter. Dart mendukung null safety, tipe statis, fungsi async/await, serta kompilasi ke native maupun JavaScript.',
      'Gunakan Future untuk hasil yang datang kemudian dan await di dalam fungsi async.',
    ),
    _KnowledgeEntry(
      ['sql', 'select', 'query'],
      'SQL',
      'SQL adalah bahasa untuk membaca dan mengelola data relasional. SELECT membaca data, INSERT menambah baris, UPDATE mengubah data, dan DELETE menghapus data. Gunakan WHERE agar perubahan hanya mengenai baris yang dimaksud.',
      'Contoh: SELECT nama FROM Mahasiswa WHERE nim = 123;',
    ),
    _KnowledgeEntry(
      ['api', 'rest api', 'endpoint'],
      'API',
      'API adalah antarmuka yang memungkinkan dua perangkat lunak bertukar data. API REST biasanya memakai HTTP: GET untuk membaca, POST untuk membuat, PUT/PATCH untuk mengubah, dan DELETE untuk menghapus.',
      'Klien mengirim GET /produk, lalu server membalas data produk dalam JSON.',
    ),
    _KnowledgeEntry(
      ['html', 'css', 'javascript', 'website', 'web'],
      'pengembangan web',
      'HTML menyusun konten halaman, CSS mengatur tampilan, dan JavaScript menambahkan perilaku interaktif. Pisahkan struktur, gaya, dan logika agar proyek lebih mudah dirawat.',
      'Buat elemen <button> di HTML, atur warnanya dengan CSS, lalu tangani kliknya dengan JavaScript.',
    ),
    _KnowledgeEntry(
      ['github pages', 'github page', 'hosting'],
      'GitHub Pages',
      'GitHub Pages meng-host file situs statis seperti HTML, CSS, JavaScript, dan hasil build Flutter Web. Ia tidak menjalankan server rahasia; API key yang dimasukkan ke aplikasi web dapat dilihat pengunjung.',
      'Simpan rahasia di backend seperti Cloudflare Worker, lalu biarkan situs statis memanggil backend tersebut.',
    ),
    _KnowledgeEntry(
      ['debug', 'debugging', 'error', 'bug'],
      'debugging',
      'Debugging adalah proses menemukan penyebab kesalahan, bukan sekadar menghilangkan pesan error. Baca pesan dan stack trace, reproduksi masalah, periksa nilai state di titik gagal, lalu uji perbaikan dengan kasus yang sama.',
      'Jika daftar kosong muncul, periksa respons API, hasil parsing JSON, dan kondisi UI yang memilih tampilan kosong.',
    ),
    _KnowledgeEntry(
      ['algoritma', 'algorithm', 'kompleksitas'],
      'algoritma',
      'Algoritma adalah urutan langkah untuk menyelesaikan masalah. Nilai efisiensinya dapat dianalisis dari waktu dan memori; notasi Big O menggambarkan pertumbuhan biaya saat ukuran input bertambah.',
      'Pencarian linear memeriksa item satu per satu (O(n)); binary search pada data terurut dapat bekerja dalam O(log n).',
    ),
    _KnowledgeEntry(
      ['belajar', 'belajar efektif', 'fokus'],
      'strategi belajar',
      'Belajar lebih efektif dengan tujuan kecil, latihan aktif tanpa melihat catatan, jeda teratur, dan evaluasi kesalahan. Coba kerjakan satu soal sendiri sebelum membaca solusi.',
      'Belajar 25 menit, istirahat 5 menit, lalu tulis tiga hal yang sudah dipahami dan satu pertanyaan yang belum terjawab.',
    ),
    _KnowledgeEntry(
      [
        'kecerdasan buatan',
        'artificial intelligence',
        'machine learning',
        'ai'
      ],
      'kecerdasan buatan',
      'Kecerdasan buatan (AI) adalah bidang yang membuat komputer melakukan tugas yang biasanya membutuhkan kemampuan manusia, seperti mengenali pola atau memahami bahasa. Machine learning adalah salah satu pendekatan AI yang mempelajari pola dari contoh data.',
      'Filter spam belajar mengenali ciri pesan spam dari banyak contoh; ia bukan berarti memahami pesan seperti manusia.',
    ),
    _KnowledgeEntry(
      ['fotosintesis', 'photosynthesis', 'tumbuhan membuat makanan'],
      'fotosintesis',
      'Fotosintesis adalah proses tumbuhan menggunakan energi cahaya untuk mengubah air dan karbon dioksida menjadi gula, sambil melepaskan oksigen. Klorofil membantu menangkap energi cahaya.',
      'Secara sederhana: karbon dioksida + air + cahaya menghasilkan gula dan oksigen.',
    ),
    _KnowledgeEntry(
      [
        'perubahan iklim',
        'pemanasan global',
        'climate change',
        'global warming'
      ],
      'perubahan iklim',
      'Perubahan iklim adalah perubahan pola suhu dan cuaca dalam jangka panjang. Pemanasan global, terutama akibat gas rumah kaca dari aktivitas manusia, merupakan pendorong utama perubahan iklim saat ini.',
      'Mengurangi pemborosan energi dan melindungi ekosistem membantu menekan emisi, walau perlu dilakukan bersama kebijakan dan perubahan skala luas.',
    ),
    _KnowledgeEntry(
      ['internet', 'cara kerja internet', 'world wide web', 'www'],
      'internet',
      'Internet adalah jaringan global yang menghubungkan perangkat menggunakan aturan komunikasi bersama. Web adalah salah satu layanan di internet; browser meminta halaman dari server melalui protokol seperti HTTPS.',
      'Saat membuka situs, DNS membantu menemukan alamat server, lalu browser mengirim permintaan dan menampilkan balasannya.',
    ),
    _KnowledgeEntry(
      ['gravitasi', 'gravity', 'gaya tarik bumi'],
      'gravitasi',
      'Gravitasi adalah interaksi yang menyebabkan benda bermassa saling tarik-menarik. Di dekat Bumi, gravitasi membuat benda jatuh ke arah permukaan dan menjaga Bulan tetap mengorbit Bumi.',
      'Benda yang dijatuhkan mengalami percepatan ke bawah; hambatan udara dapat membuat benda berbeda jatuh dengan kecepatan berbeda.',
    ),
    _KnowledgeEntry(
      ['fakta dan opini', 'perbedaan fakta opini', 'opini'],
      'fakta dan opini',
      'Fakta adalah pernyataan yang dapat diperiksa dengan bukti. Opini adalah penilaian atau pandangan seseorang. Sebuah tulisan bisa memuat keduanya, jadi periksa sumber dan bukti untuk klaim faktual.',
      '“Air membeku pada sekitar 0°C pada tekanan normal” dapat diuji; “musim hujan adalah musim terbaik” adalah opini.',
    ),
    _KnowledgeEntry(
      [
        'password',
        'kata sandi aman',
        'keamanan akun',
        'phishing',
        'jaga akun',
      ],
      'keamanan akun',
      'Gunakan kata sandi panjang dan unik untuk setiap akun, aktifkan verifikasi dua langkah, dan jangan berikan kode verifikasi kepada orang lain. Waspadai tautan atau pesan yang mendesak dan periksa alamat situs sebelum masuk.',
      'Pengelola kata sandi dapat membantu membuat serta menyimpan kata sandi unik tanpa harus menghafal semuanya.',
    ),
    _KnowledgeEntry(
      ['kenapa hujan', 'proses hujan', 'siklus air', 'hujan'],
      'hujan dan siklus air',
      'Hujan terjadi ketika uap air di udara mendingin dan berkumpul menjadi titik-titik air di awan. Saat titik-titik itu cukup berat, air jatuh ke bumi sebagai hujan. Air kemudian mengalir atau meresap, lalu siklusnya berulang.',
      'Panas matahari menguapkan air laut; uap naik, mendingin menjadi awan, lalu dapat turun sebagai hujan.',
    ),
    _KnowledgeEntry(
      ['kenapa langit biru', 'mengapa langit biru', 'langit berwarna biru'],
      'warna langit',
      'Langit tampak biru karena molekul udara menyebarkan cahaya biru dari Matahari lebih kuat daripada sebagian besar warna lain. Saat matahari terbit atau terbenam, cahaya menempuh jalur lebih panjang di atmosfer sehingga langit dapat tampak merah atau jingga.',
      'Warna langit bisa berubah saat matahari terbit, terbenam, atau ketika banyak awan dan partikel di udara.',
    ),
    _KnowledgeEntry(
      ['matahari', 'bintang terdekat bumi'],
      'Matahari',
      'Matahari adalah bintang yang menjadi sumber cahaya dan panas utama bagi Bumi. Gravitasi Matahari juga membantu menjaga planet-planet tetap mengorbitnya.',
      'Bumi membutuhkan sekitar satu tahun untuk menyelesaikan satu orbit mengelilingi Matahari.',
    ),
    _KnowledgeEntry(
      ['planet bumi', 'bumi tempat tinggal', 'planet tempat kita tinggal'],
      'Bumi',
      'Bumi adalah planet tempat kita tinggal. Bumi memiliki air dalam bentuk cair di permukaannya, atmosfer yang mendukung kehidupan, dan satu satelit alami bernama Bulan.',
      'Bumi berputar pada porosnya, menyebabkan pergantian siang dan malam.',
    ),
    _KnowledgeEntry(
      ['oksigen', 'udara untuk bernapas', 'fungsi paru paru'],
      'oksigen dan pernapasan',
      'Oksigen adalah gas yang dibutuhkan banyak makhluk hidup untuk proses memperoleh energi. Manusia mengambil oksigen dari udara melalui paru-paru, lalu darah mengantarkannya ke seluruh tubuh.',
      'Saat mengembuskan napas, tubuh mengeluarkan karbon dioksida sebagai salah satu hasil proses tersebut.',
    ),
    _KnowledgeEntry(
      ['berapa hari dalam seminggu', 'hari dalam seminggu', 'nama hari'],
      'hari dalam seminggu',
      'Dalam satu minggu ada tujuh hari: Senin, Selasa, Rabu, Kamis, Jumat, Sabtu, dan Minggu.',
      'Urutan hari dapat dimulai dari Senin atau Minggu, bergantung pada kebiasaan atau kalender yang digunakan.',
    ),
    _KnowledgeEntry(
      ['mata uang indonesia', 'uang indonesia', 'rupiah'],
      'mata uang Indonesia',
      'Mata uang resmi Indonesia adalah rupiah, dengan kode mata uang IDR dan simbol Rp.',
      'Contoh penulisan harga: Rp10.000.',
    ),
    _KnowledgeEntry(
      ['indonesia merdeka', 'hari kemerdekaan indonesia', '17 agustus 1945'],
      'hari kemerdekaan Indonesia',
      'Indonesia memproklamasikan kemerdekaan pada 17 Agustus 1945.',
      'Tanggal 17 Agustus diperingati setiap tahun sebagai Hari Kemerdekaan Indonesia.',
    ),
    _KnowledgeEntry(
      ['apa itu komputer', 'komputer adalah', 'fungsi komputer'],
      'komputer',
      'Komputer adalah perangkat elektronik yang menerima, mengolah, menyimpan, dan menampilkan data berdasarkan instruksi.',
      'Aplikasi pengolah kata menerima ketikan, mengolahnya menjadi dokumen, lalu menyimpan atau menampilkannya.',
    ),
    _KnowledgeEntry(
      ['apa itu demokrasi', 'demokrasi adalah', 'arti demokrasi'],
      'demokrasi',
      'Demokrasi adalah cara mengatur pemerintahan yang memberi warga kesempatan berpartisipasi, misalnya dengan memilih wakil atau pemimpin dan menyampaikan pendapat sesuai hukum.',
      'Pemilihan umum adalah salah satu cara warga memilih wakilnya.',
    ),
    _KnowledgeEntry(
      ['kenapa perlu tidur', 'manfaat tidur', 'fungsi tidur', 'tidur penting'],
      'manfaat tidur',
      'Tidur memberi tubuh dan otak waktu untuk beristirahat dan memulihkan diri. Kebutuhan tidur berbeda menurut usia dan kondisi setiap orang.',
      'Menjaga jadwal tidur yang teratur dan mengurangi layar sebelum tidur dapat membantu sebagian orang membangun kebiasaan tidur yang baik.',
    ),
    _KnowledgeEntry(
      ['daur ulang', 'cara mendaur ulang', 'sampah plastik'],
      'daur ulang',
      'Daur ulang mengolah bahan bekas menjadi bahan atau barang yang dapat digunakan kembali. Pisahkan sampah sesuai aturan setempat karena tidak semua bahan dapat didaur ulang di setiap daerah.',
      'Botol plastik yang bersih dan dipilah dapat diserahkan ke fasilitas daur ulang yang menerimanya.',
    ),
  ];

  String reply(String input, {bool novelMode = false}) {
    var text = _normalize(input);
    if (text.isEmpty) return 'Tulis pertanyaan atau topik yang ingin dibahas.';

    if (_greeting.hasMatch(text)) {
      return 'Halo! Apa yang ingin kamu tanyakan? Aku bisa membantu pertanyaan dasar, pengetahuan umum, hitungan sederhana, dan ide cerita.';
    }
    text = text.replaceFirst(_greetingPrefix, '').trim();
    if (text.isEmpty) {
      return 'Halo! Apa yang ingin kamu tanyakan?';
    }

    if (RegExp(
      r'(apa yang kamu ketahui|apa saja yang kamu tahu|kamu tahu apa|kamu bisa apa|apa yang bisa kamu lakukan|bisa bantu apa|apa saja kemampuanmu|kemampuan kamu|what can you do)',
    ).hasMatch(text)) {
      return 'Aku bisa menjawab sejumlah pertanyaan dasar dan pengetahuan umum, menjelaskan istilah, membantu hitungan sederhana, memberi saran belajar, serta membantu menyusun karakter dan cerita. Aku bekerja offline, jadi pengetahuanku terbatas. Kalau aku belum memahami pertanyaanmu, aku akan minta penjelasan dengan sopan.';
    }

    if (RegExp(r'^(apa kabar|apa kabar kamu|kabar kamu|how are you)$')
        .hasMatch(text)) {
      return 'Baik, terima kasih sudah bertanya! Ada yang ingin kamu obrolkan?';
    }

    if (RegExp(r'^(terima kasih|makasih|makasih ya|thanks|thank you)$')
        .hasMatch(text)) {
      return 'Sama-sama! Senang bisa membantu.';
    }

    if (RegExp(r'^(selamat tinggal|sampai jumpa|dadah|bye)$').hasMatch(text)) {
      return 'Sampai jumpa! Silakan kembali kapan saja kalau ingin bertanya.';
    }

    if (RegExp(r'(siapa kamu|kamu siapa|tentang kamu|kamu ai apa)')
        .hasMatch(text)) {
      return 'Aku Novel AI, asisten offline yang menjawab berdasarkan pengetahuan bawaan aplikasi. Aku bukan model generatif besar dan tidak bisa mencari informasi terbaru di internet, tetapi aku akan berusaha menjawab dengan jelas dan mengakui kalau belum tahu.';
    }

    if (RegExp(r'(jam berapa|tanggal berapa|hari apa|waktu sekarang)')
        .hasMatch(text)) {
      return _currentDateTime();
    }

    final calculation = _calculate(input);
    if (calculation != null) return calculation;

    if (novelMode) {
      final novelReply = _novelReply(input, text);
      if (novelReply != null) return novelReply;
    }

    if (RegExp(r'(lanjut|lebih detail|contohnya|contoh lain|jelaskan lagi)')
            .hasMatch(text) &&
        _lastTopic != null) {
      return 'Tentang $_lastTopic: ${_lastExample ?? 'pecah masalah menjadi bagian kecil, lalu periksa setiap bagian dengan contoh konkret.'}';
    }

    _KnowledgeEntry? bestMatch;
    var bestScore = 0;
    for (final entry in _knowledge) {
      var score = 0;
      for (final keyword in entry.keywords) {
        final matches = _matchesKeyword(text, keyword);
        if (matches) {
          score += keyword.contains(' ') ? 3 : 1;
        }
      }
      if (score > bestScore) {
        bestScore = score;
        bestMatch = entry;
      }
    }

    if (bestMatch != null) {
      _lastTopic = bestMatch.topic;
      _lastExample = bestMatch.example;
      return '${bestMatch.answer}\n\nContoh: ${bestMatch.example}';
    }

    return 'Maaf, saya tidak memahami maksud Anda. Bisa jelaskan dengan kata lain atau beri sedikit konteks? Saya bekerja offline dan tidak ingin mengarang jawaban.';
  }

  bool _matchesKeyword(String text, String keyword) {
    if (keyword.contains(' ')) return text.contains(keyword);
    return RegExp('\\b${RegExp.escape(keyword)}\\b').hasMatch(text);
  }

  String? _novelReply(String input, String text) {
    final prompt = input.trim();
    if (RegExp(r'\b(lanjut|teruskan|lanjutkan|bab berikutnya)\b')
        .hasMatch(text)) {
      if (_storyPremise != null) return _continueStory();
      return 'Belum ada cerita yang sedang berjalan. Minta aku membuat cerita '
          'dengan premis yang kamu inginkan terlebih dahulu.';
    }
    if (RegExp(
            r'\b(buat(?:kan)?|tulis(?:kan)?|mulai)\s+(?:sebuah\s+)?(?:cerita|novel|kisah|dongeng)\b')
        .hasMatch(text)) {
      return _startStory(prompt);
    }
    if (RegExp(
      r'(buat karakter|buat tokoh|karakter|tokoh utama|protagonis|antagonis)',
    ).hasMatch(text)) {
      return 'Ide karakter dari "$prompt":\n\n'
          '**Nama:** Nara\n'
          '**Tujuan:** Membuktikan bahwa arsip kota menyembunyikan sejarah keluarganya.\n'
          '**Kekuatan:** Teliti membaca pola dan berani mengakui kesalahan.\n'
          '**Kelemahan:** Sulit mempercayai orang lain.\n'
          '**Konflik:** Semakin dekat pada kebenaran, semakin besar risiko yang ditanggung sahabatnya.\n\n'
          'Agar karakternya terasa hidup, beri ia pilihan sulit yang menguji kelemahannya.';
    }
    if (RegExp(
      r'(konflik(?: cerita)?|alur(?: cerita)?|plot|twist(?: cerita)?|masalah cerita)',
    ).hasMatch(text)) {
      return 'Kerangka konflik untuk "$prompt":\n\n'
          '1. **Pemicu:** Tokoh menemukan sesuatu yang bertentangan dengan keyakinannya.\n'
          '2. **Tekanan:** Setiap upaya memperbaiki keadaan menimbulkan konsekuensi baru.\n'
          '3. **Pilihan:** Tokoh harus memilih antara tujuan pribadi dan keselamatan orang lain.\n'
          '4. **Akibat:** Pilihan itu mengubah hubungan serta arah cerita.\n\n'
          'Buat petunjuk awal sebelum mengungkap twist agar pembaca merasa kejutan itu masuk akal.';
    }
    if (RegExp(r'(premis|sinopsis|ide cerita|tema cerita|judul novel)')
        .hasMatch(text)) {
      return 'Untuk mengembangkan "$prompt", tentukan tiga hal berikut:\n\n'
          '1. **Tokoh:** Apa yang paling ia inginkan dan apa yang ia takutkan?\n'
          '2. **Hambatan:** Siapa atau apa yang membuat tujuannya sulit dicapai?\n'
          '3. **Perubahan:** Keputusan apa yang memaksanya berubah?\n\n'
          'Balas dengan genre, latar, atau jenis tokoh yang kamu inginkan; aku akan bantu susun premis.';
    }
    return null;
  }

  String _startStory(String prompt) {
    final premise = prompt
        .replaceFirst(
          RegExp(
            r'^(?:buat(?:kan)?|tulis(?:kan)?|mulai)\s+(?:sebuah\s+)?(?:cerita|novel|kisah|dongeng)\s*(?:tentang|berjudul|dengan ide)?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
    _storyPremise =
        premise.isEmpty ? 'sebuah rahasia yang mengubah hidup' : premise;
    _storyChapter = 1;
    return '**Bab 1 — Pertanda**\n\n'
        'Tokoh utama mengira hari itu akan berjalan seperti biasa, sampai '
        '${_storyPremise!} menghadirkan sesuatu yang tak bisa ia abaikan. '
        'Sebuah petunjuk kecil muncul di tempat yang paling tidak ia duga. '
        'Ia belum tahu siapa yang meninggalkannya, tetapi satu hal terasa '
        'jelas: jika ia berpura-pura tidak melihatnya, seseorang bisa '
        'menanggung akibatnya.\n\n'
        'Malam itu, ia menyimpan petunjuk tersebut dan memutuskan mencari '
        'jawaban sendiri. **Balas “lanjut” untuk meneruskan cerita**, atau '
        'beri tahu genre, nama tokoh, dan latar yang kamu inginkan.';
  }

  String _continueStory() {
    if (_storyChapter >= 4) {
      _storyChapter = 0;
      final finishedPremise = _storyPremise;
      _storyPremise = null;
      return '**Epilog**\n\n'
          'Setelah semua yang terjadi karena $finishedPremise, tokoh utama '
          'akhirnya memahami bahwa keberanian bukan berarti tidak takut, '
          'melainkan tetap memilih melakukan hal yang benar. Ia menutup '
          'lembar terakhir dengan tenang; kali ini, masa depan bukan lagi '
          'sesuatu yang harus ia hindari.\n\n'
          'Cerita ini selesai. Kamu bisa meminta akhir alternatif atau '
          'memulai cerita baru dengan premis yang berbeda.';
    }

    _storyChapter++;
    switch (_storyChapter) {
      case 2:
        return '**Bab 2 — Jejak yang Tertinggal**\n\n'
            'Petunjuk itu membawa tokoh utama kepada seseorang yang mengenali '
            'tanda di dalamnya. Orang tersebut bersedia membantu, tetapi '
            'meminta satu hal sebagai gantinya: jangan libatkan siapa pun '
            'lagi. Sebelum ia sempat bertanya alasannya, suara langkah '
            'terdengar dari balik pintu. Mereka ternyata tidak sendirian.\n\n'
            'Tokoh utama kini harus memilih: mengejar jawaban atau '
            'menyelamatkan orang yang baru saja membantunya.';
      case 3:
        return '**Bab 3 — Harga Sebuah Jawaban**\n\n'
            'Di balik pintu tidak ada musuh, melainkan seseorang yang selama '
            'ini ia percaya. Orang itu mengaku telah menyembunyikan sebagian '
            'kebenaran tentang $_storyPremise. '
            'Pengakuan tersebut mengubah arti petunjuk yang mereka temukan. '
            'Tokoh utama marah, tetapi ia juga sadar bahwa waktu mereka '
            'hampir habis: keputusan berikutnya akan menentukan siapa yang '
            'bisa mereka selamatkan.';
      case 4:
        return '**Bab 4 — Pilihan Terakhir**\n\n'
            'Tokoh utama akhirnya melihat jalan keluar, tetapi rencana itu '
            'menuntut kepercayaan yang belum pernah berani ia berikan. Ia '
            'menyampaikan seluruh kebenaran kepada sekutunya, lalu '
            'menyerahkan petunjuk itu untuk mengambil risiko bersama. '
            'Ketika rencana mulai gagal, mereka mengubah langkah dan '
            'menggunakan kelemahan lawan sebagai kesempatan. Saat fajar '
            'tiba, rahasia itu tak lagi bisa dikubur.';
      default:
        return 'Cerita belum dimulai. Minta aku membuat cerita dengan '
            'premis yang kamu inginkan.';
    }
  }

  String _currentDateTime() {
    final now = DateTime.now().toLocal();
    const weekdays = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return 'Sekarang ${weekdays[now.weekday - 1]}, ${now.day} '
        '${months[now.month - 1]} ${now.year}, pukul '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}.';
  }

  String? _calculate(String input) {
    final source = input
        .toLowerCase()
        .replaceAll('sama dengan', '')
        .replaceAll('ditambah', '+')
        .replaceAll('tambah', '+')
        .replaceAll('dikurangi', '-')
        .replaceAll('kurang', '-')
        .replaceAll('dikali', '*')
        .replaceAll('kali', '*')
        .replaceAll('dibagi', '/')
        .replaceAll('bagi', '/')
        .replaceAll('x', '*')
        .replaceAll(':', '/')
        .replaceAll(RegExp(r'\b(berapa|hasil|hitung|dari|adalah)\b'), '')
        .replaceAll('=', '')
        .replaceAll(',', '.')
        .trim();

    if (!RegExp(r'\d').hasMatch(source) ||
        !RegExp(r'[+\-*/]').hasMatch(source) ||
        !RegExp(r'^[0-9+\-*/().\s]+$').hasMatch(source)) {
      return null;
    }

    try {
      final result = _ArithmeticParser(source).parse();
      if (!result.isFinite) return null;
      final formatted = result == result.roundToDouble()
          ? result.toInt().toString()
          : result.toString();
      return 'Hasilnya **$formatted**.';
    } on FormatException {
      return 'Ekspresi hitungnya belum valid. Coba format seperti 12 * (4 + 3).';
    }
  }

  String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

class _ArithmeticParser {
  final String source;
  int _position = 0;

  _ArithmeticParser(this.source);

  double parse() {
    final result = _parseExpression();
    _skipSpaces();
    if (_position != source.length) {
      throw const FormatException('Unexpected characters in expression.');
    }
    return result;
  }

  double _parseExpression() {
    var value = _parseTerm();
    while (true) {
      _skipSpaces();
      if (_take('+')) {
        value += _parseTerm();
      } else if (_take('-')) {
        value -= _parseTerm();
      } else {
        return value;
      }
    }
  }

  double _parseTerm() {
    var value = _parseFactor();
    while (true) {
      _skipSpaces();
      if (_take('*')) {
        value *= _parseFactor();
      } else if (_take('/')) {
        final divisor = _parseFactor();
        if (divisor == 0) {
          throw const FormatException('Cannot divide by zero.');
        }
        value /= divisor;
      } else {
        return value;
      }
    }
  }

  double _parseFactor() {
    _skipSpaces();
    if (_take('+')) return _parseFactor();
    if (_take('-')) return -_parseFactor();
    if (_take('(')) {
      final value = _parseExpression();
      _skipSpaces();
      if (!_take(')')) {
        throw const FormatException('Missing closing parenthesis.');
      }
      return value;
    }

    final start = _position;
    var decimalPoints = 0;
    while (_position < source.length) {
      final char = source[_position];
      if (char == '.') {
        decimalPoints++;
        if (decimalPoints > 1) break;
        _position++;
      } else if (char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57) {
        _position++;
      } else {
        break;
      }
    }
    if (_position == start) {
      throw const FormatException('Number expected.');
    }
    final number = double.tryParse(source.substring(start, _position));
    if (number == null) throw const FormatException('Invalid number.');
    return number;
  }

  bool _take(String value) {
    if (_position >= source.length || source[_position] != value) return false;
    _position++;
    return true;
  }

  void _skipSpaces() {
    while (_position < source.length && source[_position].trim().isEmpty) {
      _position++;
    }
  }
}
