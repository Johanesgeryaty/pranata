import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/app_failure.dart';
import '../../letters/data/letter_database.dart';
import '../data/chat_repository.dart';
import '../domain/chat_answer.dart';
import '../domain/document_chat_context.dart';
import '../domain/chat_repository.dart';

final Provider<ChatRepository> chatRepositoryProvider =
    Provider<ChatRepository>((ref) {
      if (AppEnvironment.useMock) return const MockChatRepository();
      return SupabaseChatRepository(Supabase.instance.client);
    });

final ChangeNotifierProvider<ChatNotifier> chatNotifierProvider =
    ChangeNotifierProvider<ChatNotifier>((ref) {
      final notifier = ChatNotifier(
        repository: ref.watch(chatRepositoryProvider),
        database: ref.watch(letterDatabaseProvider),
      );
      return notifier;
    });

final class ChatNotifier extends ChangeNotifier {
  ChatNotifier({
    required ChatRepository repository,
    required LetterDatabase database,
  }) {
    _repository = repository;
    _database = database;
  }

  late final ChatRepository _repository;
  late final LetterDatabase _database;
  final List<ChatEntry> _entries = <ChatEntry>[];
  int _sequence = 0;
  String? _activeSessionId;
  String? _activeDocumentId;
  JsonMap? _documentContext;
  JsonMap? _displayDocumentContext;

  List<ChatEntry> get entries => List<ChatEntry>.unmodifiable(_entries);
  String? get activeSessionId => _activeSessionId;
  String? get activeDocumentId => _activeDocumentId;
  JsonMap? get documentContext => _documentContext;
  JsonMap? get displayDocumentContext => _displayDocumentContext;
  bool isLoading = true;
  bool isSending = false;
  bool loadFailed = false;
  AppFailureType? failure;
  String get sessionTitle {
    for (final entry in _entries.reversed) {
      final title = entry.answer?.sessionTitle;
      if (title != null && title.isNotEmpty) return title;
    }
    return '';
  }

  Future<void> loadHistory({String? sessionId}) async {
    isLoading = true;
    loadFailed = false;
    _activeSessionId = sessionId;
    _activeDocumentId = null;
    _documentContext = null;
    _displayDocumentContext = null;
    notifyListeners();
    try {
      final rows = await _database
          .loadChatHistory(sessionId: sessionId)
          .timeout(const Duration(seconds: 15));
      _replaceEntries(rows);
    } catch (_) {
      loadFailed = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openDocumentConversation({
    required String documentId,
    JsonMap? documentContext,
  }) async {
    isLoading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final existing = await _database.loadLatestDocumentChatSession(
        documentId,
      );
      final sessionId = existing?['id'] as String? ?? _newId('document');
      JsonMap? savedContext;
      if (documentContext != null) {
        savedContext = _storedContext(documentContext);
      } else if (existing?['contextJson'] is String) {
        final decoded = jsonDecode(existing!['contextJson'] as String);
        if (decoded is Map<String, dynamic>) savedContext = decoded;
      }
      if (existing == null || documentContext != null) {
        await _database.saveChatSession(
          id: sessionId,
          documentId: documentId,
          title:
              documentContext?['title'] as String? ??
              existing?['title'] as String? ??
              'Percakapan dokumen',
          contextJson: savedContext == null ? null : jsonEncode(savedContext),
          createdAt: existing?['createdAt'] as DateTime?,
        );
      }
      _activeSessionId = sessionId;
      _activeDocumentId = documentId;
      _setContext(savedContext);
      final rows = await _database.loadChatHistory(sessionId: sessionId);
      _replaceEntries(rows);
    } catch (_) {
      loadFailed = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openSession(String sessionId) async {
    isLoading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final session = await _database.loadChatSession(sessionId);
      _activeSessionId = sessionId;
      _activeDocumentId = session?['documentId'] as String?;
      JsonMap? storedContext;
      if (session?['contextJson'] is String) {
        final decoded = jsonDecode(session!['contextJson'] as String);
        if (decoded is Map<String, dynamic>) storedContext = decoded;
      }
      _setContext(storedContext);
      _replaceEntries(await _database.loadChatHistory(sessionId: sessionId));
    } catch (_) {
      loadFailed = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startNewDocumentConversation() async {
    final documentId = _activeDocumentId;
    final displayContext = _displayDocumentContext;
    if (documentId == null || displayContext == null) return;
    final sessionId = _newId('document');
    final context = _storedContext(displayContext);
    await _database.saveChatSession(
      id: sessionId,
      documentId: documentId,
      title: displayContext['title'] as String? ?? 'Percakapan dokumen',
      contextJson: jsonEncode(context),
    );
    _activeSessionId = sessionId;
    _setContext(context);
    _entries.clear();
    failure = null;
    loadFailed = false;
    notifyListeners();
  }

  Future<void> detachDocumentContext() async {
    final sessionId = _activeSessionId;
    if (sessionId != null) {
      await _database.updateChatSessionContext(sessionId, null);
    }
    _documentContext = null;
    _displayDocumentContext = null;
    _activeDocumentId = null;
    notifyListeners();
  }

  JsonMap _storedContext(JsonMap context) => <String, dynamic>{
    'display': context,
    'docContext': aiDocumentContext(context),
  };

  void _setContext(JsonMap? stored) {
    final display = stored?['display'];
    final doc = stored?['docContext'];
    _displayDocumentContext = display is Map<String, dynamic> ? display : null;
    _documentContext = doc is Map<String, dynamic> ? doc : null;
  }

  void _replaceEntries(List<LocalChatEntry> rows) {
    _entries
      ..clear()
      ..addAll(
        rows.map(
          (row) => ChatEntry.fromRecord(
            id: row.id,
            sessionId: row.sessionId,
            role: row.role,
            content: row.content,
            answerJson: row.answerJson,
            feedback: row.feedback,
            createdAt: row.createdAt,
          ),
        ),
      );
  }

  Future<void> send(String text, {JsonMap? docContext}) async {
    final content = text.trim();
    if (content.isEmpty || isSending) return;
    failure = null;
    if (docContext != null) _documentContext = docContext;
    final sessionId =
        _activeSessionId ??
        (_entries.isEmpty ? _newId('session') : _entries.last.sessionId);
    _activeSessionId = sessionId;
    final user = ChatEntry(
      id: _newId('user'),
      sessionId: sessionId,
      role: 'user',
      content: content,
      createdAt: DateTime.now(),
    );
    _entries.add(user);
    notifyListeners();
    try {
      await _persist(user);
    } catch (_) {
      failure = AppFailureType.server;
      notifyListeners();
      return;
    }
    await _requestAnswer(user);
  }

  Future<void> retryLast() async {
    if (isSending || _entries.isEmpty) return;
    final last = _entries.last;
    if (!last.isUser) return;
    failure = null;
    notifyListeners();
    await _requestAnswer(last);
  }

  Future<void> _requestAnswer(ChatEntry pendingUser) async {
    isSending = true;
    failure = null;
    notifyListeners();
    try {
      final turns = _entries
          .takeWhile((entry) => entry.id != pendingUser.id)
          .followedBy(<ChatEntry>[pendingUser])
          .toList()
          .reversed
          .take(12)
          .toList()
          .reversed
          .map(
            (entry) => ChatTurn(
              role: entry.role,
              text: entry.answer == null
                  ? entry.content
                  : _answerAsContext(entry.answer!),
            ),
          )
          .toList(growable: false);
      final answer = await _repository.send(
        turns,
        docContext: _documentContext,
      );
      final response = ChatEntry(
        id: _newId('ai'),
        sessionId: pendingUser.sessionId,
        role: 'assistant',
        content: answer.empathy,
        answer: answer,
        createdAt: DateTime.now(),
      );
      await _persist(response);
      _entries.add(response);
    } on ChatRepositoryFailure catch (error) {
      failure = error.type;
    } catch (_) {
      failure = AppFailureType.server;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  Future<void> setFeedback(String id, int? value) async {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) return;
    final entry = _entries[index];
    final next = entry.feedback == value
        ? entry.copyWith(clearFeedback: true)
        : entry.copyWith(feedback: value);
    _entries[index] = next;
    notifyListeners();
    try {
      await _database.saveChatFeedback(id, next.feedback);
    } catch (_) {
      // A vote is a local convenience and does not block the conversation.
    }
  }

  Future<void> _persist(ChatEntry entry) async {
    await _database.saveChatEntry(
      id: entry.id,
      sessionId: entry.sessionId,
      role: entry.role,
      content: entry.content,
      answerJson: entry.answer == null
          ? null
          : jsonEncode(entry.answer!.toJson()),
      createdAt: entry.createdAt,
    );
    await _database.touchChatSession(entry.sessionId);
  }

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  String _answerAsContext(ChatAnswer answer) => <String>[
    answer.empathy,
    ...answer.steps.map((step) => '${step.title}: ${step.body}'),
    ...?answer.referral?.split('\n'),
  ].join('\n');
}
