import 'package:flutter_test/flutter_test.dart';
import 'package:novel_ai/local_assistant.dart';

void main() {
  group('LocalAssistant', () {
    test('answers common knowledge questions', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Apa itu primary key?'),
        contains('membedakan setiap baris secara unik'),
      );
      expect(
        assistant.reply('Flutter itu apa?'),
        contains('toolkit UI'),
      );
    });

    test('answers broader everyday and science questions', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Apa itu machine learning?'),
        contains('mempelajari pola dari contoh data'),
      );
      expect(
        assistant.reply('Jelaskan fotosintesis'),
        contains('mengubah air dan karbon dioksida'),
      );
      expect(
        assistant.reply('Bagaimana cara menjaga password tetap aman?'),
        contains('kata sandi panjang dan unik'),
      );
      expect(
        assistant.reply('Kenapa langit berwarna biru?'),
        contains('menyebarkan cahaya biru'),
      );
      expect(
        assistant.reply('Berapa hari dalam seminggu?'),
        contains('ada tujuh hari'),
      );
      expect(
        assistant.reply('Kapan Indonesia merdeka?'),
        contains('17 Agustus 1945'),
      );
    });

    test('handles common greetings and asks about its capabilities', () {
      final assistant = LocalAssistant();

      expect(assistant.reply('haloo'), contains('Halo!'));
      expect(
        assistant.reply('haloo, apa yang kamu ketahui?'),
        contains('pengetahuan umum'),
      );
      expect(assistant.reply('apa kabar?'), contains('terima kasih'));
      expect(assistant.reply('makasih'), contains('Sama-sama'));
    });

    test('uses the supplied local conversation vocabulary', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('selamat pagi'),
        contains('energi dan ide-ide segar'),
      );
      expect(
        assistant.reply('ide novel'),
        contains('penjaga toko buku tua'),
      );
      expect(
        assistant.reply('versi aplikasi'),
        contains('versi 1.0.0'),
      );
    });

    test('uses randomized topic replies with a matching emoji', () {
      final engine = NovelAiLocalEngine();
      final answer = engine.answerQuestion('Bagaimana mengatur proyek?');

      expect(
        answer,
        anyOf(
          contains('Pecah target besar'),
          contains('Uji satu bagian fitur'),
          contains('Catat hal yang berhasil'),
        ),
      );
      expect(answer, anyOf(contains('🎯'), contains('📝'), contains('✅')));
      expect(engine.answerIfMatched('zorbantuk'), isNull);
    });

    test('uses the local engine for supported unmatched topics', () {
      final assistant = LocalAssistant();
      final answer = assistant.reply('Bagaimana mengatur proyek baru?');

      expect(
        answer,
        anyOf(
          contains('Pecah target besar'),
          contains('Uji satu bagian fitur'),
          contains('Catat hal yang berhasil'),
        ),
      );
    });

    test('answers basic questions in novel mode too', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Apa itu komputer?', novelMode: true),
        contains('perangkat elektronik'),
      );
      expect(
        assistant.reply('Apa maksud kata zorbantuk?', novelMode: true),
        contains('Maaf, saya tidak memahami maksud Anda'),
      );
    });

    test('calculates expressions with precedence and parentheses', () {
      final assistant = LocalAssistant();

      expect(assistant.reply('berapa 2 + 3 * 4'), contains('14'));
      expect(assistant.reply('hitung 12 * (4 + 3)'), contains('84'));
    });

    test('does not pretend to know unsupported topics', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Apa maksud kata zorbantuk?'),
        contains('Maaf, saya tidak memahami maksud Anda'),
      );
    });

    test('returns a writing-specific response in novel mode', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Buat karakter antagonis', novelMode: true),
        contains('Konflik:'),
      );
    });

    test('uses the v3 story engine and keeps its story context', () {
      final assistant = LocalAssistant();

      final opening = assistant.reply(
        'Buatkan cerita misteri tokoh utama Rika di Stasiun Tua tentang surat rahasia',
        novelMode: true,
      );
      expect(opening, contains('Bab 1'));
      expect(opening, contains('Rika'));
      expect(opening, contains('Stasiun Tua'));
      expect(opening, contains('surat rahasia'));

      final nextChapter = assistant.reply('lanjutkan', novelMode: true);
      expect(nextChapter, contains('Bab 2'));
      expect(nextChapter, contains('tokoh utama'));

      final dialogue = assistant.reply('buat dialog', novelMode: true);
      expect(dialogue, contains('Adegan Dialog'));
      expect(dialogue, contains('Rika'));

      expect(
        assistant.reply('status cerita', novelMode: true),
        contains('Tokoh Utama: Rika'),
      );

      assistant.reply('reset cerita', novelMode: true);
      expect(
        assistant.reply('status cerita', novelMode: true),
        contains('Tokoh Utama: Arlon'),
      );
    });

    test('continues a story using the same premise', () {
      final assistant = LocalAssistant();

      final opening = assistant.reply(
        'Buatkan cerita tentang kota yang kehilangan bayangannya',
        novelMode: true,
      );
      final nextChapter = assistant.reply('lanjut', novelMode: true);

      expect(opening, contains('kota yang kehilangan bayangannya'));
      expect(opening, contains('Bab 1'));
      expect(nextChapter, contains('Bab 2'));
      expect(nextChapter, contains('tokoh utama'));
    });

    test('restores story context and clears it for a new conversation', () {
      final assistant = LocalAssistant();
      const prompt = 'Buat cerita tentang pulau terapung';

      assistant.restoreContext([prompt], novelMode: true);
      expect(
        assistant.reply('lanjutkan', novelMode: true),
        contains('Bab 2'),
      );

      assistant.clearContext();
      expect(
        assistant.reply('lanjutkan', novelMode: true),
        contains('Belum ada cerita yang sedang berjalan'),
      );
    });
  });
}
