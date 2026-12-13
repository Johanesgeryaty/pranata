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
    unawaited(loadHistory());
  }

  late final ChatRepository _repository;
  late final LetterDatabase _database;
  final List<ChatEntry> _entries = <ChatEntry>[];
  int _sequence = 0;
  JsonMap? _lastDocumentContext;

  List<ChatEntry> get entries => List<ChatEntry>.unmodifiable(_entries);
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

  Future<void> loadHistory() async {
    isLoading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final rows = await _database.loadChatHistory().timeout(
        const Duration(seconds: 15),
      );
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
    } catch (_) {
      loadFailed = true;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> send(String text, {JsonMap? docContext}) async {
    final content = text.trim();
    if (content.isEmpty || isSending) return;
    failure = null;
    _lastDocumentContext = docContext;
    final sessionId = _entries.isEmpty
        ? _newId('session')
        : _entries.last.sessionId;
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
        docContext: _lastDocumentContext,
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

  Future<void> _persist(ChatEntry entry) => _database.saveChatEntry(
    id: entry.id,
    sessionId: entry.sessionId,
    role: entry.role,
    content: entry.content,
    answerJson: entry.answer == null
        ? null
        : jsonEncode(entry.answer!.toJson()),
    createdAt: entry.createdAt,
  );

  String _newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_sequence++}';

  String _answerAsContext(ChatAnswer answer) => <String>[
    answer.empathy,
    ...answer.steps.map((step) => '${step.title}: ${step.body}'),
    ...?answer.referral?.split('\n'),
  ].join('\n');
}
