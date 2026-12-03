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
    });

    test('calculates expressions with precedence and parentheses', () {
      final assistant = LocalAssistant();

      expect(assistant.reply('berapa 2 + 3 * 4'), contains('14'));
      expect(assistant.reply('hitung 12 * (4 + 3)'), contains('84'));
    });

    test('does not pretend to know unsupported topics', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Apa kabar cuaca di planet Mars hari ini?'),
        contains('tanpa model AI'),
      );
    });

    test('returns a writing-specific response in novel mode', () {
      final assistant = LocalAssistant();

      expect(
        assistant.reply('Buat karakter antagonis', novelMode: true),
        contains('Konflik:'),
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
