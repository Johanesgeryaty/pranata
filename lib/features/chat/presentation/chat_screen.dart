import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/pranata_app_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/chat_answer.dart';
import 'chat_notifier.dart';
import 'chat_widgets.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({
    super.key,
    this.documentId,
    this.sessionId,
    this.documentContext,
  });

  final String? documentId;
  final String? sessionId;
  final Map<String, dynamic>? documentContext;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scheduleOpenConversation();
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.documentId != widget.documentId ||
        oldWidget.sessionId != widget.sessionId ||
        !identical(oldWidget.documentContext, widget.documentContext)) {
      _scheduleOpenConversation();
    }
  }

  void _scheduleOpenConversation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openConversation();
    });
  }

  void _openConversation() {
    final notifier = ref.read(chatNotifierProvider);
    if (widget.documentId case final documentId?) {
      unawaited(
        notifier.openDocumentConversation(
          documentId: documentId,
          documentContext: widget.documentContext,
        ),
      );
    } else if (widget.sessionId case final sessionId?) {
      unawaited(notifier.openSession(sessionId));
    } else {
      unawaited(notifier.loadHistory());
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String value) {
    if (value.trim().isEmpty) return;
    _input.clear();
    unawaited(ref.read(chatNotifierProvider).send(value));
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _openLetter(ChatLetterOffer offer) {
    final type = offer.type.isEmpty ? 'bipartite_invitation' : offer.type;
    context.go(
      '/letters?type=${Uri.encodeQueryComponent(type)}',
      extra: offer.prefill,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final notifier = ref.watch(chatNotifierProvider);
    ref.listen<ChatNotifier>(chatNotifierProvider, (previous, next) {
      if (previous?.entries.length != next.entries.length ||
          previous?.isSending != next.isSending) {
        _scrollToLatest();
      }
    });
    final entries = notifier.entries;
    final displayDocumentContext = notifier.displayDocumentContext;
    ChatAnswer? latestAnswer;
    for (final entry in entries.reversed) {
      if (entry.answer != null) {
        latestAnswer = entry.answer;
        break;
      }
    }
    final title = notifier.sessionTitle.isEmpty
        ? strings.chatSessionFallback
        : notifier.sessionTitle;

    return Scaffold(
      backgroundColor: PranataColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const PranataAppBar(),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                children: <Widget>[
                  const PersonaHeader(),
                  if (displayDocumentContext case final document?) ...<Widget>[
                    _documentContextCard(document, notifier),
                    if (entries.isEmpty && !notifier.isLoading)
                      _documentQuestionChips(_send),
                  ],
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: PranataColors.safeContainer,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        '${strings.chatToday} • $title',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: PranataColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (notifier.loadFailed && entries.isEmpty)
                    _HistoryFailure(onRetry: notifier.loadHistory),
                  if (notifier.isLoading && entries.isEmpty)
                    _TypingIndicator(text: strings.chatLoadingHistory),
                  if (!notifier.isLoading &&
                      !notifier.loadFailed &&
                      entries.isEmpty)
                    _EmptyChat(onQuestion: _send),
                  for (final entry in entries) ...<Widget>[
                    if (entry.isUser)
                      ChatBubbleUser(
                        text: entry.content,
                        time: TimeOfDay.fromDateTime(entry.createdAt)
                            .format(context),
                      )
                    else
                      ChatBubbleAi(
                        entry: entry,
                        onFeedback: (value) =>
                            unawaited(notifier.setFeedback(entry.id, value)),
                        onLetterOffer: _openLetter,
                        onFollowUp: _send,
                      ),
                    const SizedBox(height: 16),
                  ],
                  if (notifier.isSending)
                    _TypingIndicator(text: strings.chatTyping),
                  if (notifier.failure case final failure?)
                    _ChatFailure(
                      message: _failureMessage(strings, failure),
                      retryLabel: strings.chatRetry,
                      onRetry: () => unawaited(notifier.retryLast()),
                    ),
                ],
              ),
            ),
            ChatInputBar(
              controller: _input,
              isSending: notifier.isSending,
              onSend: () => _send(_input.text),
            ),
            ChatTransparencyNote(
              sources: latestAnswer?.sources ?? const <ChatSource>[],
            ),
          ],
        ),
      ),
    );
  }

  Widget _documentContextCard(
    Map<String, dynamic> document,
    ChatNotifier notifier,
  ) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: PranataColors.surfaceTint2,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.description_outlined,
              color: PranataColors.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    document['title'] is String
                        ? document['title'] as String
                        : AppLocalizations.of(context)
                              .chatDocumentContextFallback,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (document['category'] is String)
                    Text(
                      document['category'] as String,
                      style: const TextStyle(
                        color: PranataColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: AppLocalizations.of(context).chatRemoveDocumentContext,
              onPressed: () async {
                await notifier.detachDocumentContext();
                final id = notifier.activeSessionId;
                if (mounted && id != null) {
                  context.go('/chat?session=${Uri.encodeQueryComponent(id)}');
                }
              },
              icon: const Icon(Icons.close),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _documentCounts(document['counts']),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => unawaited(notifier.startNewDocumentConversation()),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(
              AppLocalizations.of(context).chatNewDocumentConversation,
            ),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          ),
        ),
      ],
    ),
  );

  Widget _documentCounts(Object? rawCounts) {
    final counts = rawCounts is Map<String, dynamic>
        ? rawCounts
        : const <String, dynamic>{};
    Widget item(String emoji, String label, String key, Color color) =>
        Semantics(
          label: '$label: ${counts[key] ?? 0}',
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 5),
              Text('$emoji ${counts[key] ?? 0}'),
            ],
          ),
        );
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: <Widget>[
        item('🔴', 'Merah', 'danger', PranataColors.danger),
        item('🟡', 'Kuning', 'warning', PranataColors.caution),
        item('🔵', 'Biru', 'safe', PranataColors.primary),
      ],
    );
  }

  Widget _documentQuestionChips(ValueChanged<String> onQuestion) {
    final strings = AppLocalizations.of(context);
    final questions = <String>[
      strings.chatDocumentQuestionRisk,
      strings.chatDocumentQuestionAction,
      strings.chatDocumentQuestionExplain,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: questions
            .map(
              (question) => ActionChip(
                label: Text(question),
                onPressed: () => onQuestion(question),
                backgroundColor: PranataColors.safeContainer,
                labelStyle: const TextStyle(
                  color: PranataColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide.none,
              ),
            )
            .toList(growable: false),
      ),
    );
  }

  String _failureMessage(AppLocalizations strings, AppFailureType type) =>
      switch (type) {
        AppFailureType.network => strings.chatFailureNetwork,
        AppFailureType.timeout => strings.chatFailureTimeout,
        AppFailureType.quotaUser => strings.chatFailureQuotaUser,
        AppFailureType.quotaGlobal => strings.chatFailureQuotaGlobal,
        AppFailureType.badOutput => strings.chatFailureBadOutput,
        _ => strings.chatFailureServer,
      };
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat({required this.onQuestion});
  final ValueChanged<String> onQuestion;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final examples = <String>[
      strings.chatExampleOne,
      strings.chatExampleTwo,
      strings.chatExampleThree,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          strings.chatEmptyTitle,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: PranataColors.primary),
        ),
        const SizedBox(height: 6),
        Text(
          strings.chatEmptyDescription,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: PranataColors.textSecondary),
        ),
        const SizedBox(height: 12),
        for (final example in examples)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              onPressed: () => onQuestion(example),
              icon: const Icon(Icons.chat_bubble_outline_rounded),
              label: Text(example, textAlign: TextAlign.left),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                alignment: Alignment.centerLeft,
                foregroundColor: PranataColors.primary,
                backgroundColor: PranataColors.surfaceTint2,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: PranataColors.surface,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: <Widget>[
        const SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _ChatFailure extends StatelessWidget {
  const _ChatFailure({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: PranataColors.dangerContainer,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: <Widget>[
        const Icon(Icons.error_outline_rounded, color: PranataColors.danger),
        const SizedBox(width: 8),
        Expanded(child: Text(message)),
        TextButton(onPressed: onRetry, child: Text(retryLabel)),
      ],
    ),
  );
}

class _HistoryFailure extends StatelessWidget {
  const _HistoryFailure({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return _ChatFailure(
      message: strings.chatHistoryFailure,
      retryLabel: strings.chatRetry,
      onRetry: onRetry,
    );
  }
}
