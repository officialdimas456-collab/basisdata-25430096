import 'dart:async';
import 'dart:convert';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:novel_ai/local_assistant.dart';
import 'package:novel_ai/online_assistant.dart';

const String kGoogleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
const String kOnlineAssistantUrl = String.fromEnvironment('NOVEL_AI_API_URL');

void main() {
  runApp(const NovelAiApp());
}

enum AssistantMode { free, novel }

class ChatMessage {
  final String role; // 'user' atau 'model'
  final String text;

  ChatMessage({required this.role, required this.text});
}

class ChatHistoryItem {
  final String id;
  final String title;
  final bool isTitleCustom;
  final String mode;
  final String messagesJson;
  final String updatedAt;

  ChatHistoryItem({
    required this.id,
    required this.title,
    this.isTitleCustom = false,
    required this.mode,
    required this.messagesJson,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isTitleCustom': isTitleCustom,
        'mode': mode,
        'messages': messagesJson,
        'updatedAt': updatedAt,
      };

  factory ChatHistoryItem.fromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString() ?? 'Percakapan';
    final updatedAt = json['updatedAt']?.toString() ?? '';
    return ChatHistoryItem(
      id: json['id']?.toString() ?? 'legacy-$updatedAt-$title',
      title: title,
      isTitleCustom: json['isTitleCustom'] == true,
      mode: json['mode']?.toString() ?? 'free',
      messagesJson: json['messages']?.toString() ?? '[]',
      updatedAt: updatedAt,
    );
  }
}

class NovelAiApp extends StatelessWidget {
  const NovelAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7C3AED);
    const dark = Color(0xFF111116);

    return MaterialApp(
      title: 'Novel AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.notoSansTextTheme(),
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          primary: purple,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: dark,
          elevation: 0,
        ),
      ),
      home: const NovelAiSplashScreen(),
    );
  }
}

class NovelAiSplashScreen extends StatefulWidget {
  const NovelAiSplashScreen({super.key});

  @override
  State<NovelAiSplashScreen> createState() => _NovelAiSplashScreenState();
}

class _NovelAiSplashScreenState extends State<NovelAiSplashScreen> {
  Timer? _splashTimer;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 2700), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const NovelAiHomePage(),
        AnimatedOpacity(
          opacity: _showSplash ? 1 : 0,
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeOut,
          child: IgnorePointer(
            ignoring: !_showSplash,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        color: const Color(0xB9111016),
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.9,
                      colors: [
                        Color(0x337C3AED),
                        Color(0x5517151F),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(22),
                        decoration: const BoxDecoration(
                          color: Color(0x22FFFFFF),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x887C3AED),
                              blurRadius: 54,
                              spreadRadius: 14,
                            ),
                          ],
                        ),
                        child: const PurpleOpenBookBadge(size: 88),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'Selamat datang di',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'NOVEL AI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NovelAiHomePage extends StatefulWidget {
  const NovelAiHomePage({super.key});

  @override
  State<NovelAiHomePage> createState() => _NovelAiHomePageState();
}

class _NovelAiHomePageState extends State<NovelAiHomePage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final LocalAssistant _localAssistant = LocalAssistant();
  final OnlineAssistantClient _onlineAssistant =
      OnlineAssistantClient(endpoint: kOnlineAssistantUrl);
  final List<ChatMessage> _messages = [];

  AssistantMode _mode = AssistantMode.free;
  bool _isLoading = false;
  bool _isSigningIn = false;
  bool _isGuestMode = true;
  bool _darkMode = false;
  bool _compactMode = false;
  bool _smoothAnimation = true;
  final List<ChatHistoryItem> _chatHistory = [];
  String _currentChatId = DateTime.now().microsecondsSinceEpoch.toString();
  String? _accountEmail;
  String? _accountName;
  String? _accountPhotoUrl;
  SharedPreferences? _preferences;

  @override
  void initState() {
    super.initState();
    _initializeGoogleSignIn();
  }

  Future<void> _initializeGoogleSignIn() async {
    _preferences = await SharedPreferences.getInstance();
    _isDarkMode();
    await _loadChatHistory();
    await _loadAccountChat();
    await GoogleSignIn.instance.initialize(
      clientId: kGoogleClientId.isEmpty ? null : kGoogleClientId,
    );
  }

  void _isDarkMode() {
    final savedDark = _preferences?.getBool(_settingsKey('dark')) ?? false;
    final savedCompact =
        _preferences?.getBool(_settingsKey('compact')) ?? false;
    final savedSmooth = _preferences?.getBool(_settingsKey('smooth')) ?? true;
    if (mounted) {
      setState(() {
        _darkMode = savedDark;
        _compactMode = savedCompact;
        _smoothAnimation = savedSmooth;
      });
    } else {
      _darkMode = savedDark;
      _compactMode = savedCompact;
      _smoothAnimation = savedSmooth;
    }
  }

  String _settingsKey(String name) =>
      'novel_ai:${_accountEmail ?? 'guest'}:settings:$name';

  String _historyKey() => 'novel_ai:${_accountEmail ?? 'guest'}:history';

  Future<void> _loadChatHistory() async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    final saved = prefs.getString(_historyKey());
    if (saved == null) return;
    try {
      final decoded = jsonDecode(saved);
      if (decoded is! List) return;
      setState(() {
        final seenLegacyChats = <String>{};
        _chatHistory
          ..clear()
          ..addAll(decoded.whereType<Map>().map((item) {
            return ChatHistoryItem.fromJson(Map<String, dynamic>.from(item));
          }).where((item) {
            if (!item.id.startsWith('legacy-')) return true;
            return seenLegacyChats.add('${item.mode}:${item.title}');
          }));
      });
    } catch (_) {}
  }

  String _storageKey(String suffix) =>
      'novel_ai:${_accountEmail ?? 'guest'}:$suffix';

  Future<void> _loadAccountChat() async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    _currentChatId = prefs.getString(_storageKey('activeChatId')) ??
        DateTime.now().microsecondsSinceEpoch.toString();
    final savedMode = prefs.getString(_storageKey('mode'));
    if (savedMode != null) {
      _mode = savedMode == 'novel' ? AssistantMode.novel : AssistantMode.free;
    }
    final saved = prefs.getString(_storageKey('messages'));
    if (saved == null) {
      _localAssistant.clearContext();
      if (mounted) setState(() => _messages.clear());
      return;
    }
    try {
      final decoded = jsonDecode(saved);
      if (decoded is! List) return;
      setState(() {
        _messages
          ..clear()
          ..addAll(
            decoded
                .whereType<Map>()
                .map(
                  (item) => ChatMessage(
                    role: item['role']?.toString() ?? 'model',
                    text: item['text']?.toString() ?? '',
                  ),
                )
                .where((item) => item.text.isNotEmpty),
          );
      });
      _localAssistant.restoreContext(
        _messages
            .where((message) => message.role == 'user')
            .map((message) => message.text),
        novelMode: _mode == AssistantMode.novel,
      );
    } catch (_) {}
  }

  Future<void> _saveAccountChat() async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    final messagesJson = jsonEncode(
      _messages
          .map((message) => {'role': message.role, 'text': message.text})
          .toList(),
    );
    await prefs.setString(
      _storageKey('messages'),
      messagesJson,
    );
    await prefs.setString(_storageKey('activeChatId'), _currentChatId);
    await prefs.setString(_storageKey('mode'), _mode.name);
    if (_messages.isNotEmpty) {
      final firstUser = _messages.firstWhere(
        (message) => message.role == 'user',
        orElse: () => _messages.first,
      );
      final title = firstUser.text.length > 34
          ? '${firstUser.text.substring(0, 34)}...'
          : firstUser.text;
      final existingIndex = _chatHistory.indexWhere(
        (item) => item.id == _currentChatId,
      );
      final previous = existingIndex >= 0 ? _chatHistory[existingIndex] : null;
      final historyItem = ChatHistoryItem(
        id: _currentChatId,
        title: previous?.isTitleCustom == true ? previous!.title : title,
        isTitleCustom: previous?.isTitleCustom ?? false,
        mode: _mode.name,
        messagesJson: messagesJson,
        updatedAt: DateTime.now().toIso8601String(),
      );
      if (existingIndex >= 0) {
        _chatHistory.removeAt(existingIndex);
      }
      _chatHistory.insert(0, historyItem);
      if (_chatHistory.length > 30) {
        _chatHistory.removeRange(30, _chatHistory.length);
      }
      await prefs.setString(
        _historyKey(),
        jsonEncode(_chatHistory.map((item) => item.toJson()).toList()),
      );
      if (mounted) setState(() {});
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isSigningIn) return;
    setState(() => _isSigningIn = true);
    try {
      if (kGoogleClientId.isEmpty) {
        throw Exception(
          'GOOGLE_CLIENT_ID belum dikonfigurasi. Jalankan dengan '
          '--dart-define=GOOGLE_CLIENT_ID=<Client-ID-Web>.',
        );
      }
      final account = await GoogleSignIn.instance.authenticate();
      if (!mounted) return;
      setState(() {
        _accountEmail = account.email;
        _accountName = account.displayName;
        _accountPhotoUrl = account.photoUrl;
        _isGuestMode = false;
        _messages.clear();
      });
      _localAssistant.clearContext();
      await _loadAccountChat();
      await _loadChatHistory();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<void> _signOut() async {
    await GoogleSignIn.instance.signOut();
    if (!mounted) return;
    setState(() {
      _accountEmail = null;
      _accountName = null;
      _accountPhotoUrl = null;
      _isGuestMode = true;
      _messages.clear();
      _mode = AssistantMode.free;
    });
    _localAssistant.clearContext();
    await _loadAccountChat();
    await _loadChatHistory();
  }

  Future<void> _resetChat() async {
    if (_messages.isNotEmpty) await _saveAccountChat();
    _currentChatId = DateTime.now().microsecondsSinceEpoch.toString();
    _localAssistant.clearContext();
    setState(() {
      _messages.clear();
    });
    await _saveAccountChat();
  }

  Future<void> _switchMode(AssistantMode newMode) async {
    if (_mode == newMode) {
      _closeDrawerIfNeeded();
      return;
    }
    _closeDrawerIfNeeded();
    await _saveAccountChat();
    _currentChatId = DateTime.now().microsecondsSinceEpoch.toString();
    _localAssistant.clearContext();
    setState(() {
      _mode = newMode;
      _messages.clear();
    });
    await _saveAccountChat();
  }

  void _useQuickPrompt(String prompt) {
    _closeDrawerIfNeeded();
    _inputController.text = prompt;
    _inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: _inputController.text.length),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(ChatMessage(role: 'user', text: text));
      _isLoading = true;
    });
    _inputController.clear();
    _scrollToBottom();

    try {
      await _saveAccountChat();
      await Future<void>.delayed(
        Duration(milliseconds: _smoothAnimation ? 280 : 0),
      );
      if (!mounted) return;
      final reply = kOnlineAssistantUrl.isNotEmpty
          ? await _onlineAssistant.reply(
              messages: _messages
                  .map(
                    (message) => OnlineChatMessage(
                      role: message.role,
                      text: message.text,
                    ),
                  )
                  .toList(),
              mode: _mode.name,
            )
          : _localAssistant.reply(
              text,
              novelMode: _mode == AssistantMode.novel,
            );
      if (!mounted) return;
      setState(() {
        _messages.add(ChatMessage(role: 'model', text: reply));
      });
      await _saveAccountChat();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memproses obrolan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _scrollToBottom();
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _onlineAssistant.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF7C3AED);
    final dark = _darkMode ? const Color(0xFFF5F3FA) : const Color(0xFF111116);
    final softBg =
        _darkMode ? const Color(0xFF24222D) : const Color(0xFFF5F4F9);
    final line = _darkMode ? const Color(0xFF3A3747) : const Color(0xFFE7E5F0);
    final scaffoldBg = _darkMode ? const Color(0xFF17151F) : Colors.white;
    final isWideLayout = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      backgroundColor: scaffoldBg,
      drawer: isWideLayout ? null : _buildModernDrawer(),
      appBar: AppBar(
        backgroundColor: scaffoldBg,
        shape: Border(bottom: BorderSide(color: line)),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PurpleOpenBookBadge(size: 28),
            const SizedBox(width: 8),
            Text(
              'Novel AI',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: kOnlineAssistantUrl.isNotEmpty
                    ? const Color(0xFFE7F5EB)
                    : const Color(0xFFEDE5FA),
                borderRadius: const BorderRadius.all(Radius.circular(20)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  kOnlineAssistantUrl.isNotEmpty ? 'ONLINE' : 'OFFLINE',
                  style: TextStyle(
                    color: kOnlineAssistantUrl.isNotEmpty
                        ? const Color(0xFF237A3B)
                        : const Color(0xFF673AB7),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (_accountPhotoUrl != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(_accountPhotoUrl!),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: PopupMenuButton<String>(
              tooltip:
                  _accountName ?? (_isGuestMode ? 'Mode Tamu' : _accountEmail),
              onSelected: (value) {
                if (value == 'new') _resetChat();
                if (value == 'logout') _signOut();
                if (value == 'login') _signInWithGoogle();
                if (value == 'settings') _openSettings();
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'new',
                  child: Text('Obrolan Baru'),
                ),
                if (_isGuestMode)
                  const PopupMenuItem(
                    value: 'login',
                    child: Text('Masuk dengan Google'),
                  ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'settings',
                  child: Text('Pengaturan'),
                ),
                if (!_isGuestMode)
                  const PopupMenuItem(
                    value: 'logout',
                    child: Text('Keluar akun'),
                  ),
              ],
              child: Chip(
                avatar: const Icon(Icons.menu_rounded, size: 16),
                label: Text(
                  (_accountName?.split(' ').first ??
                      (_isGuestMode ? 'Tamu' : 'Akun')),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                backgroundColor: const Color(0xFFF5F4F9),
                side: const BorderSide(color: Color(0xFFE7E5F0)),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          if (isWideLayout)
            SizedBox(
              width: 280,
              child: _buildModernDrawer(persistent: true),
            ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: _messages.isEmpty
                          ? _buildEmptyGreeting()
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                12,
                              ),
                              itemCount:
                                  _messages.length + (_isLoading ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == _messages.length) {
                                  return const Padding(
                                    padding: EdgeInsets.only(
                                      top: 6,
                                      bottom: 8,
                                    ),
                                    child: OpenBookLoading(),
                                  );
                                }
                                final msg = _messages[index];
                                final isUser = msg.role == 'user';
                                return Align(
                                  alignment: isUser
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Container(
                                    constraints: BoxConstraints(
                                      maxWidth: isWideLayout
                                          ? 720
                                          : MediaQuery.sizeOf(context).width *
                                              0.82,
                                    ),
                                    margin: EdgeInsets.only(
                                      bottom: _compactMode ? 6 : 12,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isUser ? dark : softBg,
                                      border: isUser
                                          ? null
                                          : Border.all(color: line),
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(18),
                                        topRight: const Radius.circular(18),
                                        bottomLeft: Radius.circular(
                                          isUser ? 18 : 4,
                                        ),
                                        bottomRight: Radius.circular(
                                          isUser ? 4 : 18,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      msg.text,
                                      style: TextStyle(
                                        color: isUser ? Colors.white : dark,
                                        fontSize: 14.5,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.only(
                                left: 16,
                                right: 6,
                                top: 4,
                                bottom: 4,
                              ),
                              decoration: BoxDecoration(
                                color: softBg,
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: line),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _inputController,
                                      textInputAction: TextInputAction.send,
                                      onSubmitted: (_) => _sendMessage(),
                                      decoration: InputDecoration(
                                        hintText: _mode == AssistantMode.free
                                            ? 'Ayo cari inspirasi...'
                                            : 'Mulai tulis novelmu...',
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                  IconButton.filled(
                                    onPressed: _isLoading ? null : _sendMessage,
                                    style: IconButton.styleFrom(
                                      backgroundColor: purple,
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_upward_rounded,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildPromptSuggestions(line, softBg),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyGreeting() {
    final isFree = _mode == AssistantMode.free;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFree ? 'Obrolan Bebas.' : 'Halo, Penulis.',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111116),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isFree
                ? 'Ayo temukan inspirasi baru, ceritakan ide yang kamu pikirkan, atau mulai obrolan santai.'
                : 'Mulai tulis ide cerita, ciptakan karakter, susun alur, dan kembangkan novelmu bersama Novel AI.',
            style: const TextStyle(
              fontSize: 14.5,
              color: Color(0xFF5E5C6E),
              height: 1.5,
            ),
          ),
          if (kOnlineAssistantUrl.isEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Mode online belum tersambung. Deploy Cloudflare Worker untuk mengaktifkan Google Search.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF777286),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPromptSuggestions(Color line, Color softBg) {
    final prompts = _mode == AssistantMode.free
        ? const [
            ('Ayo cari inspirasi', 'Ayo bantu aku menemukan inspirasi baru.'),
            ('Obrolan ringan', 'Ajak aku ngobrol ringan tentang hal menarik.'),
            (
              'Sudut pandang baru',
              'Bantu aku melihat ide ini dari sudut pandang baru.'
            ),
          ]
        : const [
            ('Mulai ide cerita', 'Bantu aku mulai menulis ide cerita.'),
            ('Ciptakan karakter', 'Bantu aku menciptakan karakter yang unik.'),
            ('Susun alur novel', 'Bantu aku menyusun alur untuk novelku.'),
            ('Buat adegan pembuka', 'Bantu aku menulis adegan pembuka novel.'),
          ];

    return Wrap(
      spacing: 6,
      runSpacing: 0,
      children: prompts.map((prompt) {
        return ActionChip(
          label: Text(prompt.$1),
          onPressed: () => _useQuickPrompt(prompt.$2),
          backgroundColor: softBg,
          side: BorderSide(color: line),
          labelStyle: const TextStyle(fontSize: 11.5),
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }

  void _closeDrawerIfNeeded() {
    if (MediaQuery.sizeOf(context).width < 900) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openHistory() async {
    _closeDrawerIfNeeded();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              constraints: const BoxConstraints(maxHeight: 620),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD9D6E5),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Riwayat Chat',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: _chatHistory.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(32),
                              child: Text(
                                'Belum ada percakapan.',
                                style: TextStyle(color: Color(0xFF777286)),
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                              itemCount: _chatHistory.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 6),
                              itemBuilder: (context, index) {
                                final item = _chatHistory[index];
                                return ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  tileColor: const Color(0xFFF7F5FB),
                                  leading: Icon(
                                    item.mode == 'novel'
                                        ? Icons.auto_stories_rounded
                                        : Icons.chat_bubble_outline_rounded,
                                    color: const Color(0xFF7C3AED),
                                  ),
                                  title: Text(
                                    item.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    '${item.mode == 'novel' ? 'Mode Novel' : 'Obrolan Bebas'}'
                                    '  •  ${_historyDate(item.updatedAt)}'
                                    '  •  ${_historyMessageCount(item.messagesJson)} pesan',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onTap: () {
                                    Navigator.pop(sheetContext);
                                    _restoreHistoryItem(item);
                                  },
                                  trailing: PopupMenuButton<String>(
                                    tooltip: 'Aksi riwayat',
                                    onSelected: (action) async {
                                      if (action == 'rename') {
                                        try {
                                          final renamed =
                                              await _renameHistoryItem(item);
                                          if (renamed == true && mounted) {
                                            setSheetState(() {});
                                          }
                                        } catch (error) {
                                          _showHistoryError(error);
                                        }
                                      } else if (action == 'delete') {
                                        try {
                                          await _deleteHistoryItem(item);
                                          if (mounted) {
                                            setSheetState(() {});
                                          }
                                        } catch (error) {
                                          _showHistoryError(error);
                                        }
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'rename',
                                        child: Text('Ganti judul'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Hapus riwayat'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _historyDate(String value) {
    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return 'Tanggal tidak diketahui';
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  int _historyMessageCount(String value) {
    try {
      final decoded = jsonDecode(value);
      return decoded is List ? decoded.length : 0;
    } on FormatException {
      return 0;
    }
  }

  void _showHistoryError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal memperbarui riwayat: $error')),
    );
  }

  Future<bool?> _renameHistoryItem(ChatHistoryItem item) async {
    final controller = TextEditingController(text: item.title);
    try {
      final title = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ganti judul riwayat'),
          content: TextField(
            controller: controller,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Masukkan judul baru',
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(dialogContext, value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      );
      if (title == null || title.isEmpty) return false;

      final index = _chatHistory.indexWhere((entry) => entry.id == item.id);
      if (index < 0) return false;
      _chatHistory[index] = ChatHistoryItem(
        id: item.id,
        title: title,
        isTitleCustom: true,
        mode: item.mode,
        messagesJson: item.messagesJson,
        updatedAt: item.updatedAt,
      );
      final prefs = _preferences ?? await SharedPreferences.getInstance();
      await prefs.setString(
        _historyKey(),
        jsonEncode(_chatHistory.map((entry) => entry.toJson()).toList()),
      );
      if (mounted) setState(() {});
      return true;
    } finally {
      controller.dispose();
    }
  }

  Future<void> _deleteHistoryItem(ChatHistoryItem item) async {
    _chatHistory.removeWhere((entry) => entry.id == item.id);
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    if (item.id == _currentChatId) {
      _currentChatId = DateTime.now().microsecondsSinceEpoch.toString();
      _messages.clear();
      _localAssistant.clearContext();
      await prefs.remove(_storageKey('messages'));
      await prefs.setString(_storageKey('activeChatId'), _currentChatId);
      if (mounted) setState(() {});
    }
    await prefs.setString(
      _historyKey(),
      jsonEncode(_chatHistory.map((entry) => entry.toJson()).toList()),
    );
  }

  Future<void> _restoreHistoryItem(ChatHistoryItem item) async {
    try {
      final decoded = jsonDecode(item.messagesJson);
      if (decoded is! List) {
        throw const FormatException(
            'Riwayat chat tidak memiliki format valid.');
      }
      setState(() {
        _currentChatId = item.id;
        _mode = item.mode == 'novel' ? AssistantMode.novel : AssistantMode.free;
        _messages
          ..clear()
          ..addAll(
            decoded
                .whereType<Map>()
                .map(
                  (message) => ChatMessage(
                    role: message['role']?.toString() ?? 'model',
                    text: message['text']?.toString() ?? '',
                  ),
                )
                .where((message) => message.text.isNotEmpty),
          );
      });
      _localAssistant.restoreContext(
        _messages
            .where((message) => message.role == 'user')
            .map((message) => message.text),
        novelMode: _mode == AssistantMode.novel,
      );
      await _saveAccountChat();
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Riwayat tidak bisa dibuka: ${error.message}')),
      );
    }
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D6E5),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Pengaturan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: _smoothAnimation,
                      onChanged: (value) async {
                        setSheetState(() => _smoothAnimation = value);
                        await (_preferences ??
                                await SharedPreferences.getInstance())
                            .setBool(_settingsKey('smooth'), value);
                        if (mounted) setState(() {});
                      },
                      title: const Text('Animasi Halus'),
                      subtitle: const Text('Transisi dan loading buku'),
                    ),
                    SwitchListTile(
                      value: _compactMode,
                      onChanged: (value) async {
                        setSheetState(() => _compactMode = value);
                        await (_preferences ??
                                await SharedPreferences.getInstance())
                            .setBool(_settingsKey('compact'), value);
                        if (mounted) setState(() {});
                      },
                      title: const Text('Tampilan Ringkas'),
                      subtitle: const Text('Kurangi jarak pesan'),
                    ),
                    SwitchListTile(
                      value: _darkMode,
                      onChanged: (value) async {
                        setSheetState(() => _darkMode = value);
                        await (_preferences ??
                                await SharedPreferences.getInstance())
                            .setBool(_settingsKey('dark'), value);
                        if (mounted) setState(() {});
                      },
                      title: const Text('Mode Gelap'),
                      subtitle: const Text('Tema kontras rendah'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildModernDrawer({bool persistent = false}) {
    const drawerBg = Color(0xFF0D0D12);
    const purpleBright = Color(0xFFA855F7);

    return Drawer(
      width: persistent ? 280 : null,
      backgroundColor: drawerBg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Row(
                    children: [
                      PurpleOpenBookBadge(size: 30),
                      SizedBox(width: 10),
                      Text(
                        'Novel AI',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'MENU UTAMA',
                    style: TextStyle(
                      color: purpleBright,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    _closeDrawerIfNeeded();
                    _resetChat();
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: purpleBright.withValues(alpha: 0.5),
                    ),
                    backgroundColor: const Color(
                      0xFF7C3AED,
                    ).withValues(alpha: 0.2),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Obrolan Baru'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openHistory,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF413E50)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      icon: const Icon(Icons.history_rounded, size: 18),
                      label: const Text('Riwayat'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openSettings,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF413E50)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      icon: const Icon(Icons.tune_rounded, size: 18),
                      label: const Text('Pengaturan'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'MODE ASISTEN',
                style: TextStyle(
                  color: Color(0xFF9E9BB0),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              _DrawerModeTile(
                title: 'Obrolan Bebas (Semua Pertanyaan)',
                selected: _mode == AssistantMode.free,
                onTap: () => _switchMode(AssistantMode.free),
              ),
              const SizedBox(height: 6),
              _DrawerModeTile(
                title: 'Mode Novel & Cerita',
                selected: _mode == AssistantMode.novel,
                onTap: () => _switchMode(AssistantMode.novel),
              ),
              const SizedBox(height: 20),
              const Text(
                'MULAI DARI SINI',
                style: TextStyle(
                  color: Color(0xFF9E9BB0),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              _DrawerPromptItem(
                label: _mode == AssistantMode.free
                    ? 'Ayo cari inspirasi baru'
                    : 'Mulai tulis ide cerita',
                onTap: () => _useQuickPrompt(
                  _mode == AssistantMode.free
                      ? 'Ayo bantu aku menemukan inspirasi baru.'
                      : 'Bantu aku mulai menulis ide cerita.',
                ),
              ),
              _DrawerPromptItem(
                label: _mode == AssistantMode.free
                    ? 'Ajak aku ngobrol ringan'
                    : 'Ciptakan karakter yang unik',
                onTap: () => _useQuickPrompt(
                  _mode == AssistantMode.free
                      ? 'Ajak aku ngobrol ringan tentang hal menarik.'
                      : 'Bantu aku menciptakan karakter yang unik.',
                ),
              ),
              _DrawerPromptItem(
                label: _mode == AssistantMode.free
                    ? 'Temukan sudut pandang baru'
                    : 'Susun alur novelmu',
                onTap: () => _useQuickPrompt(
                  _mode == AssistantMode.free
                      ? 'Bantu aku melihat ide ini dari sudut pandang baru.'
                      : 'Bantu aku menyusun alur untuk novelku.',
                ),
              ),
              _DrawerPromptItem(
                label: _mode == AssistantMode.free
                    ? 'Ceritakan hal yang menginspirasi'
                    : 'Bayangkan adegan pembuka',
                onTap: () => _useQuickPrompt(
                  _mode == AssistantMode.free
                      ? 'Ceritakan hal menarik yang bisa menginspirasiku.'
                      : 'Bantu aku menulis adegan pembuka novel.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerModeTile extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DrawerModeTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const purpleBright = Color(0xFFA855F7);
    return ListTile(
      dense: true,
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: selected
            ? BorderSide(color: purpleBright.withValues(alpha: 0.7))
            : BorderSide.none,
      ),
      tileColor: selected ? purpleBright.withValues(alpha: 0.22) : null,
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}

class _DrawerPromptItem extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DrawerPromptItem({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(
        label,
        style: const TextStyle(color: Color(0xFFE6E4F0), fontSize: 13),
      ),
    );
  }
}

class OpenBookLoading extends StatefulWidget {
  const OpenBookLoading({super.key});

  @override
  State<OpenBookLoading> createState() => _OpenBookLoadingState();
}

class _OpenBookLoadingState extends State<OpenBookLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final phase = (_controller.value * 3).floor();
        final progress = (_controller.value * 3) - phase;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 4),
            SizedBox(
              width: 76,
              height: 38,
              child: CustomPaint(
                painter: _AnimatedBookPainter(
                  progress: progress,
                  phase: phase,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Novel AI sedang menyusun jawaban...',
              style: TextStyle(
                color: Color(0xFF7C3AED),
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AnimatedBookPainter extends CustomPainter {
  final double progress;
  final int phase;

  _AnimatedBookPainter({required this.progress, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final cover = Paint()
      ..color = const Color(0xFF7C3AED)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final page = Paint()
      ..color = const Color(0xFFF2EAFE)
      ..style = PaintingStyle.fill;

    final center = Offset(size.width * 0.5, size.height * 0.5);
    canvas.drawRect(
      Rect.fromCenter(
          center: center, width: size.width - 8, height: size.height - 8),
      page,
    );

    final left = Path()
      ..moveTo(center.dx, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.25, size.height * 0.68,
          size.width * 0.06, size.height * 0.78)
      ..lineTo(size.width * 0.06, size.height * 0.18)
      ..quadraticBezierTo(
          size.width * 0.26, size.height * 0.08, center.dx, size.height * 0.26);
    final right = Path()
      ..moveTo(center.dx, size.height * 0.82)
      ..quadraticBezierTo(size.width * 0.75, size.height * 0.68,
          size.width * 0.94, size.height * 0.78)
      ..lineTo(size.width * 0.94, size.height * 0.18)
      ..quadraticBezierTo(
          size.width * 0.74, size.height * 0.08, center.dx, size.height * 0.26);
    canvas.drawPath(left, cover);
    canvas.drawPath(right, cover);

    final sweep = (progress * 10).clamp(0.0, 10.0);
    for (var i = 0; i < 3; i++) {
      final opacity = i == phase ? 1 - progress : 0.28;
      final line = Paint()
        ..color =
            const Color(0xFFA855F7).withValues(alpha: opacity.clamp(0.18, 1.0))
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round;
      final y = size.height * (0.38 + i * 0.13);
      canvas.drawLine(
        Offset(center.dx - sweep, y),
        Offset(center.dx - 4 - i * 3, y),
        line,
      );
      canvas.drawLine(
        Offset(center.dx + 4 + i * 3, y),
        Offset(center.dx + sweep, y),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedBookPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.phase != phase;
}

/// Logo buku terbuka berwarna ungu
class PurpleOpenBookBadge extends StatelessWidget {
  final double size;

  const PurpleOpenBookBadge({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF3E8FF),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.all(size * 0.18),
      child: CustomPaint(
        painter: _OpenBookPainter(color: const Color(0xFF7C3AED)),
      ),
    );
  }
}

class _OpenBookPainter extends CustomPainter {
  final Color color;

  _OpenBookPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final midX = w * 0.5;

    // Halaman kiri
    final leftPath = Path()
      ..moveTo(midX, h * 0.28)
      ..quadraticBezierTo(midX * 0.55, h * 0.14, w * 0.08, h * 0.2)
      ..lineTo(w * 0.08, h * 0.82)
      ..quadraticBezierTo(midX * 0.55, h * 0.76, midX, h * 0.88);

    // Halaman kanan
    final rightPath = Path()
      ..moveTo(midX, h * 0.28)
      ..quadraticBezierTo(w * 0.78, h * 0.14, w * 0.92, h * 0.2)
      ..lineTo(w * 0.92, h * 0.82)
      ..quadraticBezierTo(w * 0.78, h * 0.76, midX, h * 0.88);

    canvas.drawPath(leftPath, paint);
    canvas.drawPath(rightPath, paint);
  }

  @override
  bool shouldRepaint(covariant _OpenBookPainter oldDelegate) =>
      oldDelegate.color != color;
}
