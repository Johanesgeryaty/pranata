import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/colors.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/pranata_app_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../data/letter_database.dart';
import '../data/letter_pdf_generator.dart';
import '../data/letter_pdf_output.dart';
import '../data/letter_prefill.dart';

final class _LetterType {
  const _LetterType(
    this.id,
    this.icon,
    this.titleKey,
    this.subtitleKey,
    this.descriptionKey,
  );
  final String id;
  final IconData icon;
  final String titleKey;
  final String subtitleKey;
  final String descriptionKey;
}

const List<_LetterType> _types = <_LetterType>[
  _LetterType(
    'posbakum_request',
    Icons.gavel_rounded,
    'letterTypePosbakum',
    'letterTypePosbakumSubtitle',
    'letterTypePosbakumDescription',
  ),
  _LetterType(
    'salary_phk_complaint',
    Icons.work_outline_rounded,
    'letterTypeSalary',
    'letterTypeSalarySubtitle',
    'letterTypeSalaryDescription',
  ),
  _LetterType(
    'loan_collection_rejection',
    Icons.phone_iphone_rounded,
    'letterTypeLoan',
    'letterTypeLoanSubtitle',
    'letterTypeLoanDescription',
  ),
  _LetterType(
    'family_power_of_attorney',
    Icons.family_restroom_rounded,
    'letterTypeFamily',
    'letterTypeFamilySubtitle',
    'letterTypeFamilyDescription',
  ),
  _LetterType(
    'bipartite_invitation',
    Icons.handshake_rounded,
    'letterTypeBipartite',
    'letterTypeBipartiteSubtitle',
    'letterTypeBipartiteDescription',
  ),
];

class LettersScreen extends ConsumerStatefulWidget {
  const LettersScreen({super.key, this.initialType, this.initialPrefill});
  final String? initialType;
  final Map<String, dynamic>? initialPrefill;
  @override
  ConsumerState<LettersScreen> createState() => _LettersScreenState();
}

class _LettersScreenState extends ConsumerState<LettersScreen> {
  LetterDatabase get _database => ref.read(letterDatabaseProvider);
  final _scroll = ScrollController();
  final _name = TextEditingController(text: 'Siti Rahmawati');
  final _phone = TextEditingController(text: '085712349876');
  final _story = TextEditingController();
  final _city = TextEditingController();
  final _custom = <String, TextEditingController>{};
  final _editDraft = TextEditingController();
  Timer? _saveTimer;
  List<Map<String, dynamic>> _templates = <Map<String, dynamic>>[];
  String _typeId = _types.first.id;
  String _sktm = 'yes';
  int _step = 1;
  bool _loaded = false;
  bool _loadFailed = false;
  bool _saving = false;
  bool _loadingPdf = false;
  bool _prefillApplied = false;
  bool _suppressSave = false;
  bool? _downloadSucceeded;
  Future<void>? _pendingSave;

  @override
  void initState() {
    super.initState();
    if (widget.initialType != null &&
        (_types.any((type) => type.id == widget.initialType) ||
            widget.initialType == 'bipartite_invitation')) {
      _typeId = widget.initialType!;
    }
    _ensureExtraControllers();
    for (final controller in <TextEditingController>[
      _name,
      _phone,
      _story,
      _city,
    ]) {
      controller.addListener(_queueSave);
    }
    _editDraft.addListener(_queueSave);
    unawaited(_restoreDraft());
  }

  @override
  void didUpdateWidget(covariant LettersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialType == widget.initialType &&
        identical(oldWidget.initialPrefill, widget.initialPrefill)) {
      return;
    }
    if (widget.initialType == null && widget.initialPrefill == null) {
      return;
    }
    final requestedType = widget.initialType;
    if (requestedType != null &&
        (_types.any((type) => type.id == requestedType) ||
            requestedType == 'bipartite_invitation')) {
      _typeId = requestedType;
      _ensureExtraControllers();
    }
    _prefillApplied = false;
    if (_loaded) {
      _applyInitialPrefill();
      _syncDraft();
      _queueSave();
    }
  }

  void _ensureExtraControllers() {
    for (final key in _customKeys) {
      _custom.putIfAbsent(
        key,
        () => TextEditingController()..addListener(_queueSave),
      );
    }
    if (_typeId == 'bipartite_invitation') {
      for (final key in <String>[
        'invitedPartyName',
        'invitedPartyRole',
        'meetingDate',
        'meetingPlace',
        'discussionPoints',
        'desiredOutcome',
      ]) {
        _custom.putIfAbsent(
          key,
          () => TextEditingController()..addListener(_queueSave),
        );
      }
    }
  }

  List<String> get _customKeys => switch (_typeId) {
    'salary_phk_complaint' => <String>[
      'company',
      'position',
      'duration',
      'incidentType',
      'incidentDate',
    ],
    'loan_collection_rejection' => <String>[
      'collector',
      'collectionDate',
      'threatType',
    ],
    'family_power_of_attorney' => <String>[
      'grantor',
      'grantee',
      'purpose',
      'relationship',
      'authorityLimits',
    ],
    _ => <String>[],
  };

  @override
  void dispose() {
    _saveTimer?.cancel();
    _scroll.dispose();
    _name.dispose();
    _phone.dispose();
    _story.dispose();
    _city.dispose();
    _editDraft.dispose();
    for (final controller in _custom.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    if (mounted) {
      setState(() {
        _loaded = false;
        _loadFailed = false;
      });
    }
    try {
      final data = await _database.loadCurrentDraft().timeout(
        const Duration(seconds: 15),
      );
      if (!mounted) return;
      if (data != null) {
        _typeId =
            widget.initialType ?? (data['templateId'] as String?) ?? _typeId;
        _ensureExtraControllers();
        _name.text = (data['name'] as String?) ?? _name.text;
        _phone.text = (data['phone'] as String?) ?? _phone.text;
        _story.text = (data['story'] as String?) ?? '';
        _city.text = (data['city'] as String?) ?? '';
        _sktm = (data['sktm'] as String?) ?? 'yes';
        _step = (data['step'] as int?) ?? 1;
        final extra =
            data['extra'] as Map<String, dynamic>? ?? <String, dynamic>{};
        for (final entry in extra.entries) {
          _custom
                  .putIfAbsent(
                    entry.key,
                    () => TextEditingController()..addListener(_queueSave),
                  )
                  .text =
              entry.value as String;
        }
        _editDraft.text = (data['editedDraft'] as String?) ?? '';
      } else {
        _story.text = _s.letterStoryExample;
      }
      _ensureExtraControllers();
      await DefaultAssetBundle.of(context)
          .loadString('assets/legal/letter_templates/templates.json')
          .timeout(const Duration(seconds: 15))
          .then((json) {
            final decoded = jsonDecode(json) as Map<String, dynamic>;
            _templates = (decoded['templates'] as List<dynamic>)
                .cast<Map<String, dynamic>>();
          });
      _syncDraft();
      _applyInitialPrefill();
      _syncDraft();
      if (mounted) setState(() => _loaded = true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loaded = false;
          _loadFailed = true;
        });
      }
    }
  }

  void _applyInitialPrefill() {
    if (_prefillApplied) return;
    final prefill = widget.initialPrefill;
    if (prefill == null) return;
    _ensureExtraControllers();
    final normalized = normalizeLetterPrefill(prefill, _typeId);
    if (normalized['name']?.isNotEmpty ?? false) {
      _name.text = normalized['name']!;
    }
    if (normalized['phone']?.isNotEmpty ?? false) {
      _phone.text = normalized['phone']!;
    }
    if (normalized['city']?.isNotEmpty ?? false) {
      _city.text = normalized['city']!;
    }
    for (final entry in normalized.entries) {
      _custom[entry.key]?.text = entry.value;
    }
    final initialStory = normalized['discussionPoints'] ?? normalized['story'];
    if (initialStory != null) _story.text = initialStory;
    _prefillApplied = true;
  }

  void _queueSave() {
    if (_suppressSave) return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 300), () {
      final operation = _saveDraft();
      _pendingSave = operation;
      unawaited(
        operation.whenComplete(() {
          if (identical(_pendingSave, operation)) _pendingSave = null;
        }),
      );
    });
    if (mounted) setState(() {});
  }

  Future<void> _saveDraft() async {
    if (!_loaded) return;
    setState(() => _saving = true);
    try {
      await _database
          .saveCurrentDraft(_typeId, <String, dynamic>{
            'name': _name.text,
            'phone': _phone.text,
            'story': _story.text,
            'city': _city.text,
            'sktm': _sktm,
            'step': _step,
            'extra': _custom.map((key, value) => MapEntry(key, value.text)),
            'editedDraft': _editDraft.text,
          })
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      if (mounted) {
        _showRetry(AppLocalizations.of(context).letterSaveError, _saveDraft);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Map<String, dynamic>? get _template {
    for (final template in _templates) {
      if (template['id'] == _typeId) return template;
    }
    return null;
  }

  AppLocalizations get _s => AppLocalizations.of(context);
  String get _date => DateFormat('d MMMM y', 'id').format(DateTime.now());
  String get _cityAndDate =>
      '${_city.text.trim().isEmpty ? _s.letterDateCity : _city.text.trim()}, $_date';

  String get _statusEconomy => switch (_sktm) {
    'no' => _s.letterSktmNo,
    'help' => _s.letterSktmHelp,
    _ => _s.letterStatusEconomy,
  };

  String get _draftText {
    final type = _types.firstWhere(
      (item) => item.id == _typeId,
      orElse: () => _types.first,
    );
    final title = _localized(type.titleKey);
    if (_typeId == 'posbakum_request') {
      return '${_s.letterPreviewDocumentTitle}\n\n$_cityAndDate\n\n${_s.letterRecipient}\n\n${_s.letterOpening}\n${_s.letterNameLabel}: ${_name.text}\n${_s.letterPhoneLabel}: ${_phone.text}\n${_s.letterEconomyLabel}: $_statusEconomy\n\n${_s.letterRequest}\n\n${_s.letterStory}: ${_story.text}\n\n${_city.text.trim().isEmpty ? '[TEMPAT]' : _city.text.trim()}, $_date\n\n[NAMA DAN TANDA TANGAN PEMOHON]';
    }
    final raw =
        (_template?['body'] as String?) ??
        'DRAF $title\n\n[ISI: LENGKAPI DAN PERIKSA]';
    final filled = raw
        .replaceAll(
          '[KOTA]',
          _city.text.trim().isEmpty ? '[KOTA]' : _city.text.trim(),
        )
        .replaceAll('[TANGGAL]', _date)
        .replaceAll('[NAMA]', _name.text)
        .replaceAll('[NOMOR HP]', _phone.text)
        .replaceAll(
          '[CERITA MASALAH]',
          _story.text.isEmpty ? '[CERITA MASALAH]' : _story.text,
        )
        .replaceAll('[NAMA PERUSAHAAN]', _custom['company']?.text ?? '')
        .replaceAll('[JABATAN]', _custom['position']?.text ?? '')
        .replaceAll('[LAMA BEKERJA]', _custom['duration']?.text ?? '')
        .replaceAll('[JENIS MASALAH]', _custom['incidentType']?.text ?? '')
        .replaceAll('[TANGGAL KEJADIAN]', _custom['incidentDate']?.text ?? '')
        .replaceAll(
          '[NAMA APLIKASI / PENAGIH]',
          _custom['collector']?.text ?? '',
        )
        .replaceAll(
          '[TANGGAL PENAGIHAN]',
          _custom['collectionDate']?.text ?? '',
        )
        .replaceAll('[BENTUK PENAGIHAN]', _custom['threatType']?.text ?? '')
        .replaceAll('[NAMA PEMBERI KUASA]', _custom['grantor']?.text ?? '')
        .replaceAll('[NAMA PENERIMA KUASA]', _custom['grantee']?.text ?? '')
        .replaceAll('[URUSAN]', _custom['purpose']?.text ?? '')
        .replaceAll('[HUBUNGAN KELUARGA]', _custom['relationship']?.text ?? '')
        .replaceAll(
          '[RINCIAN DAN BATAS KUASA]',
          _custom['authorityLimits']?.text.trim() ?? '',
        )
        .replaceAll('[TANGGAL DAN WAKTU]', _custom['meetingDate']?.text ?? '')
        .replaceAll('[TEMPAT]', _custom['meetingPlace']?.text ?? '');
    return _typeId == 'bipartite_invitation'
        ? resolveBipartiteTemplate(filled, <String, String>{
            for (final key in <String>[
              'invitedPartyName',
              'invitedPartyRole',
              'discussionPoints',
              'desiredOutcome',
            ])
              if (_custom[key]?.text.trim().isNotEmpty ?? false)
                key: _custom[key]!.text.trim(),
          })
        : filled;
  }

  String _localized(String key) {
    final strings = _s;
    return switch (key) {
      'letterTypePosbakum' => strings.letterTypePosbakum,
      'letterTypePosbakumSubtitle' => strings.letterTypePosbakumSubtitle,
      'letterTypePosbakumDescription' => strings.letterTypePosbakumDescription,
      'letterTypeSalary' => strings.letterTypeSalary,
      'letterTypeSalarySubtitle' => strings.letterTypeSalarySubtitle,
      'letterTypeSalaryDescription' => strings.letterTypeSalaryDescription,
      'letterTypeLoan' => strings.letterTypeLoan,
      'letterTypeLoanSubtitle' => strings.letterTypeLoanSubtitle,
      'letterTypeLoanDescription' => strings.letterTypeLoanDescription,
      'letterTypeFamily' => strings.letterTypeFamily,
      'letterTypeFamilySubtitle' => strings.letterTypeFamilySubtitle,
      'letterTypeFamilyDescription' => strings.letterTypeFamilyDescription,
      'letterTypeBipartite' => strings.letterTypeBipartite,
      'letterTypeBipartiteSubtitle' => strings.letterTypeBipartiteSubtitle,
      'letterTypeBipartiteDescription' =>
        strings.letterTypeBipartiteDescription,
      _ => key,
    };
  }

  void _syncDraft() {
    if (_typeId == 'posbakum_request') _editDraft.text = _draftText;
  }

  bool _validate() {
    if (_name.text.trim().length < 3 || _story.text.trim().isEmpty) {
      _show(_s.letterValidation);
      return false;
    }
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    final validPrefix =
        _phone.text.trim().startsWith('08') ||
        _phone.text.trim().startsWith('+62');
    if (digits.length < 9 || digits.length > 14 || !validPrefix) {
      _show(_s.letterPhoneValidation);
      return false;
    }
    return true;
  }

  void _advance() {
    if (_step == 1 && !_validate()) return;
    if (_step == 2 && _city.text.trim().isEmpty) {
      _show(_s.letterValidation);
      return;
    }
    if (_step == 2 &&
        _typeId == 'family_power_of_attorney' &&
        (_custom['authorityLimits']?.text.trim().isEmpty ?? true)) {
      _show(_s.letterAuthorityLimitsValidation);
      return;
    }
    if (_step == 2 &&
        _typeId == 'bipartite_invitation' &&
        (_custom['invitedPartyName']?.text.trim().isEmpty ?? true)) {
      _show(_s.letterInvitedPartyRequired);
      return;
    }
    setState(() {
      if (_step == 2) _editDraft.text = _draftText;
      _step = (_step + 1).clamp(1, 4);
    });
    _queueSave();
    _scrollToTopAfterLayout();
  }

  void _backStep() {
    if (_step <= 1) return;
    setState(() => _step--);
    _queueSave();
    _scrollToTopAfterLayout();
  }

  void _scrollToTopAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _show(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  void _showRetry(String message, VoidCallback retry) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(label: _s.letterRetry, onPressed: retry),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = _s;
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          const PranataAppBar(),
          Expanded(child: _content(s)),
        ],
      ),
    );
  }

  Widget _content(AppLocalizations s) {
    if (!_loaded) {
      if (_loadFailed) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(s.letterDraftLoadError, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _restoreDraft,
                  icon: const Icon(Icons.refresh),
                  label: Text(s.letterRetry),
                ),
              ],
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return SingleChildScrollView(
      controller: _scroll,
      key: const PageStorageKey<String>('letters-scroll'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _header(s),
            const SizedBox(height: 18),
            _infoBanner(s),
            if (_step == 1) ...<Widget>[
              const SizedBox(height: 24),
              _sectionTitle(s.letterChooseType, s.letterSwipe),
              const SizedBox(height: 10),
              ..._types.map(
                (type) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _typeCard(type),
                ),
              ),
            ],
            const SizedBox(height: 12),
            _progress(s),
            const SizedBox(height: 16),
            if (_step == 1) ...<Widget>[
              _stepOne(s),
              const SizedBox(height: 18),
              _guide(s),
              const SizedBox(height: 18),
              _preview(s, _draftText),
            ],
            if (_step == 2) _stepTwo(s),
            if (_step == 3) _stepThree(s),
            if (_step == 4) _stepFour(s),
            const SizedBox(height: 18),
            if (_step < 4) _primaryAction(s),
            if (_step > 1) ...<Widget>[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _backStep,
                icon: const Icon(Icons.arrow_back),
                label: Text(s.letterBack),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
            if (_step == 1) ...<Widget>[
              const SizedBox(height: 12),
              _helpLink(s),
            ],
            const SizedBox(height: 10),
            _autosaveStatus(s),
          ],
        ),
      ),
    );
  }

  Widget _header(AppLocalizations s) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: PranataColors.secondaryLight,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.verified_user_outlined,
              size: 18,
              color: PranataColors.primary,
            ),
            const SizedBox(width: 7),
            Text(
              s.letterBadge,
              style: const TextStyle(
                color: PranataColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Text(
        s.letterHeroTitle,
        style: Theme.of(context).textTheme.headlineLarge
            ?.copyWith(color: PranataColors.primary),
      ),
      const SizedBox(height: 10),
      Text(
        s.letterHeroBody,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: PranataColors.textSecondary),
      ),
    ],
  );

  Widget _infoBanner(AppLocalizations s) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF1CC),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: PranataColors.accentYellow,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.health_and_safety_outlined,
            color: PranataColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                s.letterBannerTitle,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                s.letterBannerBody,
                style: const TextStyle(
                  height: 1.45,
                  color: PranataColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _sectionTitle(String title, String action) => Row(
    children: <Widget>[
      const Icon(Icons.folder_special_outlined, color: PranataColors.primary),
      const SizedBox(width: 8),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      Text(
        action,
        style: const TextStyle(
          color: PranataColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );

  Widget _typeCard(_LetterType type) {
    final selected = _typeId == type.id;
    final title = _localized(type.titleKey);
    final subtitle = _localized(type.subtitleKey);
    final description = _localized(type.descriptionKey);
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $subtitle',
      child: InkWell(
        onTap: () {
          setState(() => _typeId = type.id);
          _ensureExtraControllers();
          _syncDraft();
          _queueSave();
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? PranataColors.surfaceTint : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? PranataColors.surfaceTint
                  : const Color(0xFFE8E9EF),
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected
                          ? PranataColors.primary
                          : PranataColors.surfaceTint2,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      type.icon,
                      color: selected ? Colors.white : PranataColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: selected
                                ? PranataColors.primary
                                : PranataColors.textPrimary,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: PranataColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    selected ? Icons.check_circle : Icons.chevron_right,
                    color: selected
                        ? PranataColors.primary
                        : PranataColors.textSecondary,
                  ),
                ],
              ),
              if (selected) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  description,
                  style: const TextStyle(
                    height: 1.45,
                    color: PranataColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _progress(AppLocalizations s) {
    final titles = <String>[
      s.letterStep1Title,
      s.letterStep2Title,
      s.letterStep3Title,
      s.letterStep4Title,
    ];
    final helps = <String>[
      s.letterStep1Help,
      s.letterStep2Help,
      s.letterStep3Help,
      s.letterStep4Help,
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PranataColors.surfaceTint2,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Langkah $_step dari 4',
                style: const TextStyle(
                  color: PranataColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${_step * 25}% Selesai',
                style: const TextStyle(color: PranataColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: LinearProgressIndicator(
              value: _step / 4,
              minHeight: 8,
              backgroundColor: const Color(0xFFD9DFFF),
              color: PranataColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            titles[_step - 1],
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            helps[_step - 1],
            style: const TextStyle(
              color: PranataColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepOne(AppLocalizations s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      _labeledField(
        1,
        s.letterName,
        s.letterNameExample,
        _name,
        icon: Icons.person_outline,
      ),
      _labeledField(
        2,
        s.letterPhone,
        s.letterPhoneExample,
        _phone,
        icon: Icons.phone_outlined,
        keyboard: TextInputType.phone,
      ),
      _labeledField(
        3,
        s.letterStory,
        s.letterStoryExample,
        _story,
        maxLines: 4,
      ),
      if (_typeId == 'posbakum_request') ...<Widget>[
        Text(
          '4. ${s.letterSktmQuestion}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          s.letterSktmHelper,
          style: const TextStyle(color: PranataColors.textSecondary),
        ),
        const SizedBox(height: 8),
        _radioCard('yes', s.letterSktmYes, Icons.check_circle_outline),
        _radioCard('no', s.letterSktmNo, Icons.more_horiz),
        _radioCard('help', s.letterSktmHelp, Icons.help_outline),
      ],
    ],
  );

  Widget _labeledField(
    int number,
    String label,
    String hint,
    TextEditingController controller, {
    IconData? icon,
    int maxLines = 1,
    TextInputType? keyboard,
    String? helper,
    bool required = true,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '$number. $label${required ? ' *' : ''}',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (helper != null) ...<Widget>[
          const SizedBox(height: 5),
          Text(
            helper,
            style: const TextStyle(
              height: 1.4,
              color: PranataColors.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboard,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            suffixIcon: icon == null
                ? null
                : Icon(icon, color: PranataColors.textSecondary),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 14,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _radioCard(String value, String label, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: InkWell(
      onTap: () {
        setState(() => _sktm = value);
        _queueSave();
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        decoration: BoxDecoration(
          color: _sktm == value ? PranataColors.surfaceTint : Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              color: value == 'help'
                  ? PranataColors.caution
                  : PranataColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            RadioGroup<String>(
              groupValue: _sktm,
              onChanged: (v) {
                if (v != null) {
                  setState(() => _sktm = v);
                  _queueSave();
                }
              },
              child: Radio<String>(value: value),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _guide(AppLocalizations s) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: PranataColors.surfaceTint,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: PranataColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.menu_book_outlined, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                s.letterGuideTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          s.letterGuideDisclaimer,
          style: const TextStyle(color: PranataColors.textSecondary),
        ),
        const SizedBox(height: 12),
        _guideRow(1, s.letterGuide1Title, s.letterGuide1Body),
        _guideRow(2, s.letterGuide2Title, s.letterGuide2Body),
        _guideRow(3, s.letterGuide3Title, s.letterGuide3Body),
      ],
    ),
  );

  Widget _guideRow(int number, String title, String body) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        CircleAvatar(
          radius: 15,
          backgroundColor: PranataColors.primary,
          child: Text(
            '$number',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 3),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: PranataColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _preview(AppLocalizations s, String draft) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(
        s.letterPreviewTitle,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _previewBody(draft),
            const SizedBox(height: 15),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    s.letterDraftFooter,
                    style: const TextStyle(
                      color: PranataColors.primary,
                      fontStyle: FontStyle.italic,
                      fontSize: 12,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: PranataColors.surfaceTint2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    s.letterSignatureBadge,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: PranataColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Text(
        s.letterDraftWarning,
        style: const TextStyle(
          fontSize: 12,
          color: PranataColors.textSecondary,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        s.letterDisclaimer,
        style: const TextStyle(
          fontSize: 12,
          color: PranataColors.textSecondary,
        ),
      ),
    ],
  );

  Widget _previewBody(String draft) {
    final lines = draft.split('\n');
    final labelPattern = RegExp(
      r'^(Nama|No\. HP|Status Ekonomi|Cerita masalah):\s*(.*)$',
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: lines.asMap().entries.map((entry) {
        final index = entry.key;
        final line = entry.value;
        if (line.isEmpty) return const SizedBox(height: 8);
        final match = labelPattern.firstMatch(line);
        if (match != null) {
          return Text.rich(
            TextSpan(
              children: <InlineSpan>[
                TextSpan(
                  text: '${match.group(1)}: ',
                  style: const TextStyle(
                    fontFamily: AppTypography.sansFamily,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextSpan(text: match.group(2) ?? ''),
              ],
            ),
            style: AppTypography.letterPreview.copyWith(
              color: PranataColors.textPrimary,
            ),
          );
        }
        return Text(
          line,
          textAlign: index == 0
              ? TextAlign.center
              : (index == 1 ? TextAlign.right : TextAlign.left),
          style: AppTypography.letterPreview.copyWith(
            color: PranataColors.textPrimary,
            fontWeight: index == 0 ? FontWeight.w700 : FontWeight.w400,
            fontSize: index == 0 ? 13 : 14,
          ),
        );
      }).toList(),
    );
  }

  Widget _stepTwo(AppLocalizations s) {
    final fields = switch (_typeId) {
      'salary_phk_complaint' => <(String, String)>[
        (s.letterCompany, 'company'),
        (s.letterPosition, 'position'),
        (s.letterDuration, 'duration'),
        (s.letterIncidentType, 'incidentType'),
        (s.letterIncidentDate, 'incidentDate'),
      ],
      'loan_collection_rejection' => <(String, String)>[
        (s.letterCollector, 'collector'),
        (s.letterCollectionDate, 'collectionDate'),
        (s.letterThreatType, 'threatType'),
      ],
      'family_power_of_attorney' => <(String, String)>[
        (s.letterGrantor, 'grantor'),
        (s.letterGrantee, 'grantee'),
        (s.letterPurpose, 'purpose'),
        (s.letterRelationship, 'relationship'),
      ],
      _ => <(String, String)>[],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _labeledField(1, s.letterCity, '', _city),
        for (final field in fields)
          _labeledField(
            fields.indexOf(field) + 2,
            field.$1,
            '',
            _custom.putIfAbsent(field.$2, TextEditingController.new),
          ),
        if (_typeId == 'family_power_of_attorney')
          _labeledField(
            6,
            s.letterAuthorityLimits,
            '',
            _custom['authorityLimits']!,
            maxLines: 4,
            keyboard: TextInputType.multiline,
            helper:
                '${s.letterAuthorityLimitsHelp}\n\n${s.letterAuthorityLimitsReminder}',
          ),
        if (_typeId == 'bipartite_invitation') ...<Widget>[
          _labeledField(
            2,
            s.letterInvitedPartyName,
            '',
            _custom.putIfAbsent('invitedPartyName', TextEditingController.new),
          ),
          _labeledField(
            3,
            s.letterInvitedPartyRole,
            '',
            _custom.putIfAbsent('invitedPartyRole', TextEditingController.new),
            helper: s.letterInvitedPartyRoleHelp,
            required: false,
          ),
          _labeledField(
            4,
            s.letterMeetingDate,
            '',
            _custom.putIfAbsent('meetingDate', TextEditingController.new),
          ),
          _labeledField(
            5,
            s.letterMeetingPlace,
            '',
            _custom.putIfAbsent('meetingPlace', TextEditingController.new),
          ),
          _labeledField(
            6,
            s.letterDiscussionPoints,
            '',
            _custom.putIfAbsent('discussionPoints', TextEditingController.new),
            maxLines: 4,
            keyboard: TextInputType.multiline,
            helper: s.letterDiscussionPointsHelp,
          ),
          _labeledField(
            7,
            s.letterDesiredOutcome,
            '',
            _custom.putIfAbsent('desiredOutcome', TextEditingController.new),
            maxLines: 4,
            keyboard: TextInputType.multiline,
            helper: s.letterDesiredOutcomeHelp,
          ),
        ],
      ],
    );
  }

  Widget _stepThree(AppLocalizations s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        s.letterDraftWarning,
        style: const TextStyle(color: PranataColors.textSecondary),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _editDraft,
        maxLines: 24,
        minLines: 16,
        decoration: const InputDecoration(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.all(14),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        s.letterDraftFooter,
        style: const TextStyle(
          color: PranataColors.primary,
          fontStyle: FontStyle.italic,
        ),
      ),
    ],
  );

  Widget _stepFour(AppLocalizations s) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(
        s.letterDraftStatus,
        style: const TextStyle(
          color: PranataColors.caution,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      _preview(s, _editDraft.text.isEmpty ? _draftText : _editDraft.text),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: _loadingPdf
            ? null
            : () => _makePdf(s, action: LetterPdfAction.download),
        icon: _loadingPdf
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.download_outlined),
        label: Text(s.letterDownloadPdf),
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          backgroundColor: PranataColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: _loadingPdf
            ? null
            : () => _makePdf(s, action: LetterPdfAction.print),
        icon: const Icon(Icons.print_outlined),
        label: Text(s.letterPrint),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: _loadingPdf
            ? null
            : () => _makePdf(s, action: LetterPdfAction.share),
        icon: const Icon(Icons.share_outlined),
        label: Text(s.letterSharePdf),
        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      ),
      if (_downloadSucceeded != null) ...<Widget>[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: PranataColors.safeContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(Icons.check_circle, color: PranataColors.primary),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _downloadSucceeded!
                          ? s.letterDownloadSuccess
                          : s.letterPrintSuccess,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: PranataColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _finishLetter(openHome: true),
                child: Text(s.letterFinish),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _finishLetter(openHome: false),
                child: Text(s.letterCreateAgain),
              ),
            ],
          ),
        ),
      ],
    ],
  );

  Widget _primaryAction(AppLocalizations s) => FilledButton.icon(
    onPressed: _advance,
    icon: const Icon(Icons.arrow_forward),
    label: Text(_step == 1 ? s.letterContinue : s.letterNext),
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      backgroundColor: PranataColors.primary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );

  Widget _helpLink(AppLocalizations s) => InkWell(
    onTap: () => _show(s.letterHelpLink),
    borderRadius: BorderRadius.circular(14),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PranataColors.surfaceTint2,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.support_agent, color: PranataColors.primary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              s.letterHelpLink,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: PranataColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _autosaveStatus(AppLocalizations s) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      if (_saving)
        const SizedBox.square(
          dimension: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      else
        const Icon(
          Icons.cloud_done_outlined,
          size: 16,
          color: PranataColors.textSecondary,
        ),
      const SizedBox(width: 6),
      Text(
        _saving ? 'Menyimpan…' : s.letterSaved,
        style: const TextStyle(
          fontSize: 12,
          color: PranataColors.textSecondary,
        ),
      ),
    ],
  );

  Future<void> _makePdf(
    AppLocalizations s, {
    required LetterPdfAction action,
  }) async {
    setState(() => _loadingPdf = true);
    try {
      final content = _editDraft.text.isEmpty ? _draftText : _editDraft.text;
      final bytes = await LetterPdfGenerator()
          .generate(
            body: content,
            draftNotice: s.letterDraftWarning,
            disclaimer: s.letterDisclaimer,
          )
          .timeout(const Duration(seconds: 30));
      final output = ref.read(letterPdfOutputProvider);
      final succeeded = await output(
        bytes,
        action: action,
        fileName: letterPdfFileName(_typeId, DateTime.now()),
      ).timeout(const Duration(seconds: 30));
      if (!mounted) return;
      switch (succeeded) {
        case LetterPdfOutputResult.savedToDownloads:
          _show(s.letterSavedDownloads);
          setState(() => _downloadSucceeded = true);
        case LetterPdfOutputResult.savedToSelectedLocation:
          _show(s.letterSavedSelectedLocation);
          setState(() => _downloadSucceeded = true);
        case LetterPdfOutputResult.printed:
          setState(() => _downloadSucceeded = false);
        case LetterPdfOutputResult.shared:
          _show(s.letterShareOpened);
        case LetterPdfOutputResult.cancelled:
          _show(
            action == LetterPdfAction.print
                ? s.letterPrintCancelled
                : s.letterDownloadCancelled,
          );
        case LetterPdfOutputResult.failed:
          _showRetry(
            action == LetterPdfAction.print
                ? s.letterPrintError
                : action == LetterPdfAction.share
                ? s.letterShareError
                : s.letterPdfOutputError,
            () => _makePdf(s, action: action),
          );
      }
    } catch (_) {
      if (mounted) {
        _showRetry(
          action == LetterPdfAction.print
              ? s.letterPrintError
              : action == LetterPdfAction.share
              ? s.letterShareError
              : s.letterPdfOutputError,
          () => _makePdf(s, action: action),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingPdf = false);
    }
  }

  Future<void> _finishLetter({required bool openHome}) async {
    _saveTimer?.cancel();
    _suppressSave = true;
    final pendingSave = _pendingSave;
    if (pendingSave != null) await pendingSave;
    try {
      await _database.deleteCurrentDraft().timeout(const Duration(seconds: 15));
    } catch (_) {
      _suppressSave = false;
      if (mounted) {
        _showRetry(_s.letterSaveError, () => _finishLetter(openHome: openHome));
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _typeId = _types.first.id;
      _step = 1;
      _sktm = 'yes';
      _downloadSucceeded = null;
      _prefillApplied = true;
      _name.clear();
      _phone.clear();
      _story.clear();
      _city.clear();
      _editDraft.clear();
      for (final controller in _custom.values) {
        controller.clear();
      }
    });
    _scrollToTopAfterLayout();
    context.go(openHome ? '/home' : '/letters');
  }
}
