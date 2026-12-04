import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:novel_ai/online_assistant.dart';

void main() {
  test('sends the conversation and includes grounded source links', () async {
    late Map<String, dynamic> requestBody;
    final client = MockClient((request) async {
      expect(request.url, Uri.parse('https://example.test/chat'));
      requestBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(
        jsonEncode({
          'answer': 'Ini jawaban online.',
          'sources': [
            {'title': 'Sumber contoh', 'url': 'https://example.test/source'},
          ],
        }),
        200,
      );
    });
    final assistant = OnlineAssistantClient(
      endpoint: 'https://example.test/chat',
      client: client,
    );

    final answer = await assistant.reply(
      mode: 'novel',
      messages: const [
        OnlineChatMessage(role: 'user', text: 'Bantu ide cerita'),
      ],
    );

    expect(requestBody['mode'], 'novel');
    expect(requestBody['messages'], [
      {'role': 'user', 'text': 'Bantu ide cerita'},
    ]);
    expect(answer, contains('Ini jawaban online.'));
    expect(answer, contains('Sumber Google:'));
    expect(answer, contains('https://example.test/source'));
  });

  test('limits online context to the most recent twelve messages', () async {
    late Map<String, dynamic> requestBody;
    final client = MockClient((request) async {
      requestBody = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({'answer': 'Siap.', 'sources': []}), 200);
    });
    final assistant = OnlineAssistantClient(
      endpoint: 'https://example.test/chat',
      client: client,
    );
    final messages = List.generate(
      13,
      (index) => OnlineChatMessage(role: 'user', text: 'Pesan $index'),
    );

    await assistant.reply(mode: 'free', messages: messages);

    final sentMessages = requestBody['messages'] as List;
    expect(sentMessages, hasLength(12));
    expect(sentMessages.first['text'], 'Pesan 1');
    expect(sentMessages.last['text'], 'Pesan 12');
  });
}
