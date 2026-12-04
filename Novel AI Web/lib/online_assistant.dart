import 'dart:convert';

import 'package:http/http.dart' as http;

class OnlineChatMessage {
  final String role;
  final String text;

  const OnlineChatMessage({required this.role, required this.text});
}

class OnlineAssistantClient {
  final String endpoint;
  final http.Client _client;
  final bool _ownsClient;

  OnlineAssistantClient({required this.endpoint, http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  Future<String> reply({
    required List<OnlineChatMessage> messages,
    required String mode,
  }) async {
    final uri = Uri.tryParse(endpoint);
    final isLocalHost = uri?.host == 'localhost' || uri?.host == '127.0.0.1';
    if (uri == null ||
        !uri.isAbsolute ||
        (uri.scheme != 'https' && !(uri.scheme == 'http' && isLocalHost))) {
      throw const FormatException(
        'URL layanan online harus HTTPS, kecuali server lokal.',
      );
    }

    final recentMessages = messages.length <= 12
        ? messages
        : messages.sublist(messages.length - 12);
    final response = await _client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode({
            'mode': mode,
            'messages': recentMessages
                .map((message) => {
                      'role': message.role,
                      'text': message.text,
                    })
                .toList(),
          }),
        )
        .timeout(const Duration(seconds: 90));

    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Format balasan layanan online tidak valid.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = payload['error']?.toString();
      throw Exception(
        message == null || message.isEmpty
            ? 'Layanan online mengembalikan HTTP ${response.statusCode}.'
            : message,
      );
    }

    final answer = payload['answer'];
    if (answer is! String || answer.trim().isEmpty) {
      throw const FormatException('Layanan online tidak mengirim jawaban.');
    }

    final sources = payload['sources'];
    if (sources is! List) return answer;

    final sourceLines = <String>[];
    for (final source in sources.whereType<Map>()) {
      final url = source['url']?.toString();
      final title = source['title']?.toString();
      final parsedUrl = url == null ? null : Uri.tryParse(url);
      if (parsedUrl == null ||
          !parsedUrl.isAbsolute ||
          (parsedUrl.scheme != 'https' && parsedUrl.scheme != 'http')) {
        continue;
      }
      sourceLines.add('- ${title?.isNotEmpty == true ? title : url}: $url');
    }
    if (sourceLines.isEmpty) return answer;
    return '$answer\n\nSumber Google:\n${sourceLines.join('\n')}';
  }

  void close() {
    if (_ownsClient) _client.close();
  }
}
