import 'dart:io';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/theme/colors.dart';
import '../../../core/widgets/pranata_app_bar.dart';
import '../../chat/domain/document_chat_context.dart';
import '../../../features/auth/presentation/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/document_analysis.dart';
import 'document_scan_controller.dart';

enum _PickerChoice { camera, gallery, drive, files }

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  static const int _pdfLimit = 4 * 1024 * 1024;
  static const int _imageTarget = 1024 * 1024;
  final ImagePicker _imagePicker = ImagePicker();
  bool _preparing = false;

  AppLocalizations get _s => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(documentScanControllerProvider);
    return Scaffold(
      backgroundColor: PranataColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            const PranataAppBar(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 22),
                children: <Widget>[
                  _pageHeading(),
                  const SizedBox(height: 18),
                  _uploadPanel(state),
                  const SizedBox(height: 24),
                  _historyHeading(),
                  const SizedBox(height: 10),
                  if (state.loadingHistory)
                    _infoPanel(_s.scanLoadingHistory, Icons.hourglass_top),
                  if (state.historyFailed)
                    _actionPanel(
                      _s.scanHistoryError,
                      _s.scanRetry,
                      state.loadHistory,
                    ),
                  if (!state.loadingHistory &&
                      !state.historyFailed &&
                      state.recent.isEmpty)
                    _emptyHistory(),
                  for (final record in state.recent) ...<Widget>[
                    _historyCard(state, record),
                    if (state.selected?.id == record.id) _analysisCard(record),
                    const SizedBox(height: 10),
                  ],
                  if (state.analyzing)
                    _infoPanel(_s.scanAnalyzing, Icons.document_scanner),
                  if (_preparing)
                    _infoPanel(_s.scanPreparing, Icons.hourglass_top),
                  if (state.failure != null)
                    _actionPanel(
                      _failureMessage(state.failure!),
                      state.failure == AppFailureType.quotaUser
                          ? _s.scanCancel
                          : _s.scanRetry,
                      state.failure == AppFailureType.quotaUser
                          ? null
                          : _openPicker,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageHeading() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: PranataColors.secondaryLight,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.shield_outlined,
              size: 17,
              color: PranataColors.primary,
            ),
            const SizedBox(width: 6),
            Text(
              _s.scanBadge,
              style: const TextStyle(
                color: PranataColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _s.scanTitle,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: PranataColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 6),
      Text(
        _s.scanSubtitle,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: PranataColors.textSecondary, height: 1.45),
      ),
    ],
  );

  Widget _uploadPanel(DocumentScanController state) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: PranataColors.surfaceTint,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      children: <Widget>[
        Container(
          width: 64,
          height: 64,
          decoration: const BoxDecoration(
            color: PranataColors.iconBlueSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.document_scanner_outlined,
            size: 32,
            color: PranataColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _s.scanUploadTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: PranataColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _s.scanUploadHelp,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: PranataColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: state.analyzing || _preparing
                ? null
                : () => _pickImage(_PickerChoice.camera),
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(_s.scanCameraButton, textAlign: TextAlign.center),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(68),
              backgroundColor: PranataColors.primary,
              foregroundColor: PranataColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 9),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: state.analyzing || _preparing ? null : _openPicker,
            icon: const Icon(Icons.upload_file_outlined),
            label: Text(_s.scanPickFileButton, textAlign: TextAlign.center),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: PranataColors.primary,
              backgroundColor: PranataColors.surfaceTint2,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 13),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Icon(
              Icons.lock_outline,
              size: 18,
              color: PranataColors.noteAccent,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _s.scanPrivacyNotice,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: PranataColors.textSecondary, height: 1.4),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _historyHeading() => Row(
    children: <Widget>[
      const Icon(Icons.history, color: PranataColors.primary),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          _s.scanRecentTitle,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: PranataColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );

  Widget _emptyHistory() => _infoPanel(
    _s.scanEmptyTitle,
    Icons.description_outlined,
    body: _s.scanEmptyBody,
  );

  Widget _historyCard(
    DocumentScanController state,
    ScannedDocumentRecord record,
  ) {
    final selected = state.selected?.id == record.id;
    return Material(
      color: PranataColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () => state.select(record.id),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: PranataColors.secondaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  record.sourceType == 'pdf'
                      ? Icons.picture_as_pdf_outlined
                      : Icons.description_outlined,
                  color: PranataColors.primary,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        _pill(_s.scanDone, Icons.check_circle_outline),
                        Text(
                          _relativeTime(record.createdAt),
                          style: const TextStyle(
                            color: PranataColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${_s.scanCategory}: ${record.analysis.category}',
                      style: const TextStyle(
                        color: PranataColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      record.analysis.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: PranataColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.expand_less : Icons.expand_more,
                color: PranataColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _analysisCard(ScannedDocumentRecord record) {
    final analysis = record.analysis;
    final findings = [...analysis.findings]
      ..sort((a, b) => _riskOrder(a.level).compareTo(_riskOrder(b.level)));
    final dangerCount = analysis.indicatorSummary['danger'] ?? 0;
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PranataColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (analysis.isNotLegalDocument)
            _notice(
              _s.scanNotDocumentTitle,
              _s.scanNotDocumentBody,
              Icons.info_outline,
              PranataColors.cautionContainer,
              PranataColors.caution,
            ),
          if (analysis.isUnreadable) ...<Widget>[
            if (analysis.isNotLegalDocument) const SizedBox(height: 8),
            _notice(
              _s.scanUnreadableTitle,
              _s.scanUnreadableBody,
              Icons.visibility_off_outlined,
              PranataColors.cautionContainer,
              PranataColors.caution,
            ),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _s.scanIndicators,
                  style: const TextStyle(
                    color: PranataColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (dangerCount > 0)
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: PranataColors.danger,
                      size: 16,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _s.scanDangerCount(dangerCount),
                      style: const TextStyle(
                        color: PranataColors.danger,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 9),
          if (findings.isEmpty)
            _infoPanel(_s.scanNoFindings, Icons.info_outline)
          else
            for (final finding in findings) ...<Widget>[
              _findingCard(finding),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _s.scanThreeThings,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: PranataColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                _s.scanEverydayLanguage,
                style: const TextStyle(
                  color: PranataColors.primary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          for (var index = 0; index < 2; index++)
            if (index < analysis.keyPoints.length)
              _keyPointAccordion(analysis.keyPoints[index], index),
          _recommendationAccordion(analysis.recommendations),
          if (analysis.needsLawyer) ...<Widget>[
            const SizedBox(height: 8),
            _notice(
              _s.scanReferralTitle,
              _s.scanReferralBody,
              Icons.support_agent,
              PranataColors.surfaceTint2,
              PranataColors.primary,
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: () => _openAssistant(record),
              icon: const Icon(Icons.chat_bubble_outline),
              label: Text(_s.scanAskAssistant, textAlign: TextAlign.center),
              style: FilledButton.styleFrom(
                backgroundColor: PranataColors.primary,
                foregroundColor: PranataColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _s.scanDisclaimer,
            style: const TextStyle(
              color: PranataColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _keyPointAccordion(DocumentKeyPoint point, int index) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    child: Material(
      color: PranataColors.surfaceTint2,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: CircleAvatar(
          radius: 14,
          backgroundColor: PranataColors.iconBlueSoft,
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: PranataColors.primary),
          ),
        ),
        title: Text(
          point.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: <Widget>[
          Align(alignment: Alignment.centerLeft, child: Text(point.body)),
          if (point.callout != null && point.callout!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            _notice(
              point.callout!,
              '',
              Icons.gavel_outlined,
              Colors.white,
              PranataColors.primary,
            ),
          ],
        ],
      ),
    ),
  );

  Widget _recommendationAccordion(List<String> recommendations) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    child: Material(
      color: const Color(0xFFFFEDB3),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: const CircleAvatar(
          radius: 14,
          backgroundColor: PranataColors.caution,
          child: Icon(Icons.priority_high, size: 18, color: Colors.white),
        ),
        title: Text(
          _s.scanRecommendations,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: recommendations.isEmpty
            ? <Widget>[Text(_s.scanNoFindings)]
            : recommendations
                  .map(
                    (item) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(item, style: const TextStyle(height: 1.4)),
                    ),
                  )
                  .toList(),
      ),
    ),
  );

  Widget _findingCard(DocumentFinding finding) {
    final (color, background, icon, label) = switch (finding.level) {
      'danger' => (
        PranataColors.danger,
        PranataColors.dangerContainer,
        Icons.priority_high_rounded,
        _s.scanDanger,
      ),
      'safe' => (
        PranataColors.primary,
        PranataColors.safeContainer,
        Icons.check,
        _s.scanSafe,
      ),
      _ => (
        PranataColors.caution,
        PranataColors.cautionContainer,
        Icons.warning_amber_rounded,
        _s.scanWarning,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          CircleAvatar(
            radius: 16,
            backgroundColor: color,
            child: Icon(icon, size: 19, color: Colors.white),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$label · ${finding.title}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
                if (finding.clauseQuote.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    '“${finding.clauseQuote}”',
                    style: TextStyle(color: color, fontStyle: FontStyle.italic),
                  ),
                ],
                if (finding.explanation.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    finding.explanation,
                    style: TextStyle(color: color, height: 1.4),
                  ),
                ],
                if (finding.legalBasis?.isNotEmpty ?? false) ...<Widget>[
                  const SizedBox(height: 5),
                  Text(
                    finding.legalBasis!,
                    style: TextStyle(color: color, fontSize: 12),
                  ),
                ],
                if (finding.recommendation?.isNotEmpty ?? false) ...<Widget>[
                  const SizedBox(height: 5),
                  Text(
                    finding.recommendation!,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ],
              ],
            ),
          ),
          Icon(
            finding.level == 'safe'
                ? Icons.check_circle_outline
                : Icons.chevron_right,
            color: color,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _notice(
    String title,
    String body,
    IconData icon,
    Color background,
    Color foreground,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: foreground),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (body.isNotEmpty) ...<Widget>[
                const SizedBox(height: 3),
                Text(body, style: TextStyle(color: foreground, height: 1.4)),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _infoPanel(String title, IconData icon, {String? body}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: PranataColors.surface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: <Widget>[
        Icon(icon, color: PranataColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              if (body != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(color: PranataColors.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  Widget _actionPanel(String message, String action, VoidCallback? onPressed) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: PranataColors.dangerContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(message, style: const TextStyle(color: PranataColors.danger)),
            if (onPressed != null) ...<Widget>[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.refresh),
                label: Text(action),
              ),
            ],
          ],
        ),
      );

  Widget _pill(String text, IconData icon) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: PranataColors.secondaryLight,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: PranataColors.primary),
        const SizedBox(width: 3),
        Text(
          text,
          style: const TextStyle(fontSize: 12, color: PranataColors.primary),
        ),
      ],
    ),
  );

  String _relativeTime(DateTime value) {
    final elapsed = DateTime.now().difference(value);
    if (elapsed.inMinutes < 1) return _s.scanJustNow;
    if (elapsed.inHours < 1) return _s.scanMinutesAgo(elapsed.inMinutes);
    if (elapsed.inDays < 1) return _s.scanHoursAgo(elapsed.inHours);
    return _s.scanDaysAgo(elapsed.inDays);
  }

  String _failureMessage(AppFailureType type) => switch (type) {
    AppFailureType.network => _s.scanNetworkError,
    AppFailureType.timeout => _s.scanTimeoutError,
    AppFailureType.quotaUser => _s.scanQuotaUserError,
    AppFailureType.quotaGlobal => _s.scanQuotaGlobalError,
    AppFailureType.fileTooLarge => _s.scanTooLargeError,
    AppFailureType.unsupportedFile => _s.scanUnsupportedError,
    AppFailureType.providerUnavailable => _s.scanPermissionDenied,
    _ => _s.scanServerError,
  };

  Future<void> _openPicker() async {
    final choice = await showModalBottomSheet<_PickerChoice>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _s.scanPickerTitle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: PranataColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: _s.scanCancel,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  _pickerTile(
                    _PickerChoice.gallery,
                    Icons.photo_library_outlined,
                    _s.scanGallery,
                  ),
                  _pickerTile(
                    _PickerChoice.drive,
                    Icons.add_to_drive_outlined,
                    _s.scanDrive,
                  ),
                  _pickerTile(
                    _PickerChoice.files,
                    Icons.folder_outlined,
                    _s.scanFiles,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == _PickerChoice.gallery) {
      await _pickImage(choice);
    } else {
      await _pickPdf(choice);
    }
  }

  Widget _pickerTile(_PickerChoice choice, IconData icon, String label) =>
      Expanded(
        child: InkWell(
          onTap: () => Navigator.pop(context, choice),
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            child: Column(
              children: <Widget>[
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: PranataColors.surfaceTint2,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, size: 34, color: PranataColors.primary),
                ),
                const SizedBox(height: 8),
                Text(label, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );

  Future<void> _pickImage(_PickerChoice choice) async {
    if (!await _showRationale(camera: choice == _PickerChoice.camera)) return;
    XFile? picked;
    Uint8List? sourceBytes;
    Uint8List? compressedBytes;
    setState(() => _preparing = true);
    try {
      picked = await _imagePicker.pickImage(
        source: choice == _PickerChoice.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 100,
      );
      if (picked == null) return;
      sourceBytes = await picked.readAsBytes();
      compressedBytes = await _compressImage(sourceBytes);
      if (compressedBytes.length > _imageTarget) {
        ref
            .read(documentScanControllerProvider)
            .setFailure(AppFailureType.unsupportedFile);
        return;
      }
      if (!await _hasConsent()) return;
      await ref
          .read(documentScanControllerProvider)
          .analyze(
            bytes: compressedBytes,
            mimeType: 'image/jpeg',
            sourceType: 'image',
          );
    } on PlatformException catch (error) {
      final message = error.code.toLowerCase();
      final failure = message.contains('denied')
          ? AppFailureType.providerUnavailable
          : AppFailureType.server;
      ref.read(documentScanControllerProvider).setFailure(failure);
    } catch (_) {
      ref
          .read(documentScanControllerProvider)
          .setFailure(AppFailureType.server);
    } finally {
      sourceBytes?.fillRange(0, sourceBytes.length, 0);
      compressedBytes?.fillRange(0, compressedBytes.length, 0);
      await _deleteTemporary(picked?.path);
      if (mounted) setState(() => _preparing = false);
    }
  }

  Future<void> _pickPdf(_PickerChoice choice) async {
    if (!await _showRationale(camera: false)) return;
    Uint8List? bytes;
    setState(() => _preparing = true);
    try {
      final results = await FilePicker.pickFiles(
        dialogTitle: choice == _PickerChoice.drive
            ? _s.scanDrive
            : _s.scanFiles,
        type: FileType.custom,
        allowedExtensions: const <String>['pdf'],
      );
      if (results.isEmpty) return;
      final file = results.first;
      if (file.extension?.toLowerCase() != 'pdf') {
        ref
            .read(documentScanControllerProvider)
            .setFailure(AppFailureType.unsupportedFile);
        return;
      }
      final size = await file.length();
      if (size != null && size > _pdfLimit) {
        ref
            .read(documentScanControllerProvider)
            .setFailure(AppFailureType.fileTooLarge);
        return;
      }
      final selectedBytes = await file.readAsBytes();
      bytes = selectedBytes;
      if (selectedBytes.length > _pdfLimit) {
        ref
            .read(documentScanControllerProvider)
            .setFailure(AppFailureType.fileTooLarge);
        return;
      }
      if (selectedBytes.length < 5 ||
          String.fromCharCodes(selectedBytes.take(5)) != '%PDF-') {
        ref
            .read(documentScanControllerProvider)
            .setFailure(AppFailureType.unsupportedFile);
        return;
      }
      if (!await _hasConsent()) return;
      await ref
          .read(documentScanControllerProvider)
          .analyze(
            bytes: selectedBytes,
            mimeType: 'application/pdf',
            sourceType: 'pdf',
          );
    } on PlatformException catch (error) {
      final denied = error.code.toLowerCase().contains('denied');
      ref
          .read(documentScanControllerProvider)
          .setFailure(
            denied ? AppFailureType.providerUnavailable : AppFailureType.server,
          );
    } catch (_) {
      ref
          .read(documentScanControllerProvider)
          .setFailure(AppFailureType.server);
    } finally {
      bytes?.fillRange(0, bytes.length, 0);
      if (mounted) setState(() => _preparing = false);
    }
  }

  Future<Uint8List> _compressImage(Uint8List bytes) async {
    const sizes = <int>[2000, 1600, 1200];
    const qualities = <int>[80, 70, 60];
    Uint8List current = bytes;
    for (var index = 0; index < sizes.length; index++) {
      current = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: sizes[index],
        minHeight: sizes[index],
        quality: qualities[index],
        autoCorrectionAngle: true,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
      if (current.length <= _imageTarget) return current;
    }
    return current;
  }

  Future<bool> _showRationale({required bool camera}) async {
    final strings = _s;
    final proceed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          camera
              ? strings.scanPermissionCameraTitle
              : strings.scanPermissionMediaTitle,
        ),
        content: Text(
          camera
              ? strings.scanPermissionCameraHelp
              : strings.scanPermissionMediaHelp,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.scanConsentCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.scanPermissionContinue),
          ),
        ],
      ),
    );
    return proceed == true;
  }

  Future<bool> _hasConsent() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return false;
    final email =
        ref.read(authControllerProvider).session?.email ?? 'anonymous';
    final accountKey = sha256
        .convert(utf8.encode(email.trim().toLowerCase()))
        .toString();
    const key = 'scan_privacy_consent_v1_';
    if (preferences.getBool('$key$accountKey') == true) return true;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_s.scanConsentTitle),
        content: Text(_s.scanPrivacyNotice),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_s.scanConsentCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_s.scanConsentAction),
          ),
        ],
      ),
    );
    if (accepted != true) return false;
    await preferences.setBool('$key$accountKey', true);
    return true;
  }

  Future<void> _deleteTemporary(String? path) async {
    if (path == null || path.isEmpty || path.startsWith('content://')) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // The picker owns its temporary file when platform cleanup is unavailable.
    }
  }

  void _openAssistant(ScannedDocumentRecord record) {
    final analysis = record.analysis;
    final documentContext = buildDocumentChatContext(
      title: analysis.title,
      category: analysis.category,
      counts: analysis.indicatorSummary,
      findings: analysis.findings
          .map(
            (finding) => <String, dynamic>{
              'title': finding.title,
              'explanation': finding.explanation,
              if (finding.regulationId != null)
                'regulationId': finding.regulationId,
            },
          )
          .toList(growable: false),
    );
    context.go(
      '/chat?context=doc:${Uri.encodeQueryComponent(record.id)}',
      extra: <String, dynamic>{
        'documentId': record.id,
        'documentContext': documentContext,
      },
    );
  }

  int _riskOrder(String level) => switch (level) {
    'danger' => 0,
    'warning' => 1,
    'safe' => 2,
    _ => 1,
  };
}
