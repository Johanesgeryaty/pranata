import 'package:material_ui/material_ui.dart';

import '../../../core/theme/colors.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/chat_answer.dart';

class PersonaHeader extends StatelessWidget {
  const PersonaHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PranataColors.surfaceTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  const CircleAvatar(
                    radius: 21,
                    backgroundColor: PranataColors.primary,
                    foregroundColor: PranataColors.onPrimary,
                    child: Icon(Icons.support_agent_rounded, size: 24),
                  ),
                  Positioned(
                    right: -2,
                    bottom: -1,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: PranataColors.accentYellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: PranataColors.surfaceTint),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      strings.chatPersonaName,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: PranataColors.primary),
                    ),
                    Text(
                      '• ${strings.chatPersonaStatus}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: PranataColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: PranataColors.surfaceTint2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.verified_user_outlined,
                  color: PranataColors.primary,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.chatPersonaDescription,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: PranataColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChatBubbleUser extends StatelessWidget {
  const ChatBubbleUser({required this.text, required this.time, super.key});
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          '${strings.chatQuestionLabel}  ◉',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: PranataColors.textSecondary),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.84,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: const BoxDecoration(
                color: PranataColors.userBubble,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(4),
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: PranataColors.textPrimary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$time • ${strings.chatReadStatus}  ✓✓',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: PranataColors.textSecondary),
        ),
      ],
    );
  }
}

class NumberedStep extends StatelessWidget {
  const NumberedStep({required this.number, required this.step, super.key});
  final int number;
  final ChatStep step;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        CircleAvatar(
          radius: 16,
          backgroundColor: PranataColors.iconBlueSoft,
          foregroundColor: PranataColors.primary,
          child: Text(
            '$number',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                step.title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: PranataColors.primary),
              ),
              const SizedBox(height: 3),
              Text(
                step.body,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: PranataColors.textSecondary),
              ),
              if (step.legalBasis?.isNotEmpty ?? false) ...<Widget>[
                const SizedBox(height: 5),
                Text(
                  step.legalBasis!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: PranataColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class ChatBubbleAi extends StatelessWidget {
  const ChatBubbleAi({
    required this.entry,
    required this.onFeedback,
    required this.onLetterOffer,
    required this.onFollowUp,
    super.key,
  });
  final ChatEntry entry;
  final ValueChanged<int> onFeedback;
  final ValueChanged<ChatLetterOffer> onLetterOffer;
  final ValueChanged<String> onFollowUp;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final answer = entry.answer;
    if (answer == null) {
      return Text(entry.content, style: Theme.of(context).textTheme.bodyLarge);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.smart_toy_outlined,
              color: PranataColors.primary,
              size: 19,
            ),
            const SizedBox(width: 6),
            Text(
              strings.chatAnswerLabel,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: PranataColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PranataColors.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PranataColors.surfaceTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Icon(
                      Icons.sentiment_satisfied_alt_rounded,
                      color: PranataColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        answer.empathy,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: PranataColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              if (answer.outOfScope) ...<Widget>[
                const SizedBox(height: 12),
                Text(
                  strings.chatOutOfScope,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: PranataColors.textSecondary),
                ),
                if (answer.referral?.isNotEmpty ?? false) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    answer.referral!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ] else ...<Widget>[
                if (answer.confidence == 'low') ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: PranataColors.cautionContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: PranataColors.caution,
                        ),
                        const SizedBox(width: 7),
                        Expanded(child: Text(strings.chatLowConfidence)),
                      ],
                    ),
                  ),
                ],
                if (answer.clarifyingQuestions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  for (final question in answer.clarifyingQuestions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '• $question',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                ],
                const SizedBox(height: 14),
                for (var index = 0; index < answer.steps.length; index++)
                  NumberedStep(number: index + 1, step: answer.steps[index]),
                if (answer.letterOffer case final offer?) ...<Widget>[
                  LetterOfferBox(
                    offer: offer,
                    onPressed: () => onLetterOffer(offer),
                  ),
                  const SizedBox(height: 12),
                ],
                FollowUpChips(
                  questions: answer.followUps,
                  onSelected: onFollowUp,
                ),
              ],
              const SizedBox(height: 6),
              FeedbackRow(value: entry.feedback, onChanged: onFeedback),
              const SizedBox(height: 2),
              Text(
                strings.legalDisclaimerShort,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: PranataColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${TimeOfDay.fromDateTime(entry.createdAt).format(context)} • ${strings.chatCalculatedStatus}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: PranataColors.textSecondary),
        ),
      ],
    );
  }
}

class LetterOfferBox extends StatelessWidget {
  const LetterOfferBox({
    required this.offer,
    required this.onPressed,
    super.key,
  });
  final ChatLetterOffer offer;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PranataColors.accentYellow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.lightbulb_outline_rounded,
                color: PranataColors.noteAccent,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  strings.chatOfferHeading,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(color: PranataColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            strings.chatOfferDescription,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: PranataColors.textPrimary),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.edit_document),
              label: Text(
                offer.label.isEmpty ? strings.chatOfferHeading : offer.label,
              ),
              style: FilledButton.styleFrom(
                backgroundColor: PranataColors.primary,
                foregroundColor: PranataColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeedbackRow extends StatelessWidget {
  const FeedbackRow({required this.value, required this.onChanged, super.key});
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            strings.chatFeedbackQuestion,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: PranataColors.textSecondary),
          ),
        ),
        IconButton(
          tooltip: strings.chatFeedbackHelpful,
          onPressed: () => onChanged(1),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor: value == 1
                ? PranataColors.iconBlueSoft
                : PranataColors.surfaceTint2,
            foregroundColor: PranataColors.primary,
          ),
          icon: const Icon(Icons.thumb_up_alt_outlined, size: 18),
        ),
        const SizedBox(width: 6),
        IconButton(
          tooltip: strings.chatFeedbackNotHelpful,
          onPressed: () => onChanged(-1),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor: value == -1
                ? PranataColors.iconBlueSoft
                : PranataColors.surfaceTint2,
            foregroundColor: PranataColors.primary,
          ),
          icon: const Icon(Icons.thumb_down_alt_outlined, size: 18),
        ),
      ],
    );
  }
}

class FollowUpChips extends StatelessWidget {
  const FollowUpChips({
    required this.questions,
    required this.onSelected,
    super.key,
  });
  final List<String> questions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) return const SizedBox.shrink();
    final strings = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(
              Icons.help_outline_rounded,
              size: 18,
              color: PranataColors.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                strings.chatFollowUpsTitle,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: PranataColors.textSecondary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 50,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: questions.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) => ActionChip(
              onPressed: () => onSelected(questions[index]),
              avatar: Icon(
                index.isEven
                    ? Icons.help_outline_rounded
                    : Icons.access_time_rounded,
                size: 18,
                color: PranataColors.primary,
              ),
              label: Text(questions[index]),
              backgroundColor: PranataColors.safeContainer,
              side: BorderSide.none,
              labelStyle: const TextStyle(
                color: PranataColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    required this.controller,
    required this.isSending,
    required this.onSend,
    super.key,
  });
  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: PranataColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              key: const ValueKey<String>('chat-input'),
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: strings.chatInputPlaceholder,
                filled: true,
                fillColor: PranataColors.surfaceTint2,
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 52,
            height: 52,
            child: IconButton.filled(
              tooltip: strings.chatSend,
              onPressed: isSending ? null : onSend,
              style: IconButton.styleFrom(
                backgroundColor: PranataColors.primary,
                foregroundColor: PranataColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: isSending
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatTransparencyNote extends StatelessWidget {
  const ChatTransparencyNote({required this.sources, super.key});
  final List<ChatSource> sources;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final sourceNames = sources
        .map((source) => source.name)
        .where((name) => name.isNotEmpty)
        .toSet();
    final sourceText = sourceNames.isEmpty
        ? ''
        : ' (${sourceNames.join(', ')})';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PranataColors.surfaceTint2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.info_outline_rounded,
            color: PranataColors.textSecondary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${strings.chatTransparencyLead}$sourceText ${strings.chatTransparencyTail}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: PranataColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
