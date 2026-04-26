import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/expense_draft.dart';
import '../../domain/expense_parser.dart';

class ExpenseCaptureSheet extends StatefulWidget {
  const ExpenseCaptureSheet({
    required this.onSave,
    this.categories = ExpenseCategories.all,
    super.key,
  });

  final FutureOr<bool> Function(ExpenseDraft draft) onSave;
  final List<String> categories;

  @override
  State<ExpenseCaptureSheet> createState() => _ExpenseCaptureSheetState();
}

class _ExpenseCaptureSheetState extends State<ExpenseCaptureSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _speech = SpeechToText();

  String _selectedCategory = ExpenseCategories.other;
  DateTime _selectedDate = DateTime.now();
  ExpenseParseResult? _parseResult;
  bool _speechReady = false;
  bool _listening = false;
  String _transcript = '';
  String _voiceMessage = 'قول المصروف في جملة قصيرة، أو املأ الحقول يدويًا.';

  @override
  void dispose() {
    if (_speech.isListening) {
      _speech.stop();
    }
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SheetHandle(),
                  const SizedBox(height: 16),
                  const _SheetHeader(),
                  const SizedBox(height: 16),
                  _VoiceCapturePanel(
                    isListening: _listening,
                    message: _voiceMessage,
                    transcript: _transcript,
                    onMicPressed: _toggleListening,
                  ),
                  const SizedBox(height: 18),
                  _ReviewFields(
                    amountController: _amountController,
                    descriptionController: _descriptionController,
                    categories: widget.categories,
                    selectedCategory: _selectedCategory,
                    onCategoryChanged: (category) {
                      setState(() => _selectedCategory = category);
                    },
                  ),
                  if (_parseResult != null) ...[
                    const SizedBox(height: 12),
                    _ParseConfidence(result: _parseResult!),
                  ],
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    key: const Key('expense-save-button'),
                    onPressed: _save,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('حفظ المصروف'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) {
        setState(() => _listening = false);
      }
      return;
    }

    final ready =
        _speechReady ||
        await _speech.initialize(
          options: [SpeechToText.androidNoBluetooth],
          onStatus: (status) {
            if (!mounted) {
              return;
            }
            setState(() => _listening = status == SpeechToText.listeningStatus);
          },
          onError: (error) {
            if (!mounted) {
              return;
            }
            setState(() {
              _listening = false;
              _voiceMessage =
                  'لم أستطع سماع المصروف. املأ الحقول يدويًا أو جرّب تاني.';
            });
          },
        );

    if (!mounted) {
      return;
    }

    if (!ready) {
      setState(() {
        _voiceMessage = 'الميكروفون غير متاح. املأ الحقول يدويًا.';
      });
      return;
    }

    setState(() {
      _speechReady = true;
      _listening = true;
      _voiceMessage = 'أسمعك الآن...';
    });

    await _speech.listen(
      localeId: 'ar_EG',
      listenOptions: SpeechListenOptions(
        partialResults: true,
        listenMode: ListenMode.dictation,
        cancelOnError: false,
      ),
      pauseFor: const Duration(seconds: 3),
      onResult: (result) {
        if (!mounted) {
          return;
        }
        _setTranscript(result.recognizedWords);
      },
    );
  }

  void _setTranscript(String rawTranscript) {
    final transcript = rawTranscript.trim();
    if (transcript.isEmpty) {
      return;
    }

    final result = ExpenseParser.parse(transcript);
    final draft = result.draft;

    setState(() {
      _transcript = transcript;
      _parseResult = result;
      _amountController.text = draft.amount == null
          ? _amountController.text
          : _formatAmountInput(draft.amount!);
      _descriptionController.text = draft.description;
      _selectedCategory = draft.category;
      _selectedDate = draft.spentAt;
      _voiceMessage = result.isConfident
          ? 'اتملت الحقول تلقائيًا. راجع واحفظ.'
          : 'سمعت الكلام، وكمل الحقول الناقصة تحت.';
    });
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      return;
    }

    final amount = _parseAmountInput(_amountController.text);
    final draft = ExpenseDraft(
      amount: amount,
      category: _selectedCategory,
      description: _descriptionController.text.trim(),
      spentAt: _selectedDate,
      source: _transcript.isEmpty
          ? ExpenseEntrySource.manual
          : ExpenseEntrySource.voice,
      transcript: _transcript,
    );

    final saved = await Future<bool>.value(widget.onSave(draft));
    if (saved && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ المصروف')));
      Navigator.of(context).pop();
    }
  }

  static String _formatAmountInput(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.round().toString();
    }
    return amount.toStringAsFixed(2);
  }

  static double? _parseAmountInput(String value) {
    final normalized = value
        .replaceAll('٫', '.')
        .replaceAll(',', '.')
        .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
          const digits = {
            '٠': '0',
            '١': '1',
            '٢': '2',
            '٣': '3',
            '٤': '4',
            '٥': '5',
            '٦': '6',
            '٧': '7',
            '٨': '8',
            '٩': '9',
            '۰': '0',
            '۱': '1',
            '۲': '2',
            '۳': '3',
            '۴': '4',
            '۵': '5',
            '۶': '6',
            '۷': '7',
            '۸': '8',
            '۹': '9',
          };
          return digits[match.group(0)]!;
        });
    return double.tryParse(normalized);
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('سجل مصروف', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          'اتكلم أو اكتب. نفس الحقول تتحدث وتقدر تعدل قبل الحفظ.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _VoiceCapturePanel extends StatelessWidget {
  const _VoiceCapturePanel({
    required this.isListening,
    required this.message,
    required this.transcript,
    required this.onMicPressed,
  });

  final bool isListening;
  final String message;
  final String transcript;
  final VoidCallback onMicPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasTranscript = transcript.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.26),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tooltip(
            message: 'تسجيل مصروف بالصوت',
            child: FilledButton(
              key: const Key('voice-capture-button'),
              onPressed: onMicPressed,
              style: FilledButton.styleFrom(
                minimumSize: const Size(58, 58),
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
              ),
              child: Icon(
                isListening ? Icons.stop_rounded : Icons.mic_rounded,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isListening ? 'جاري الاستماع' : 'اضغط وتكلم',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(message, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 10),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: Text(
                    hasTranscript ? transcript : 'الكلام المسموع هيظهر هنا',
                    key: const Key('expense-transcript-live'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: hasTranscript
                          ? colorScheme.onSurface
                          : AppColors.textSecondary,
                      fontWeight: hasTranscript
                          ? FontWeight.w700
                          : FontWeight.w400,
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
}

class _ReviewFields extends StatelessWidget {
  const _ReviewFields({
    required this.amountController,
    required this.descriptionController,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  final TextEditingController amountController;
  final TextEditingController descriptionController;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          key: const Key('expense-amount-field'),
          controller: amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]')),
          ],
          decoration: const InputDecoration(
            labelText: 'المبلغ',
            suffixText: 'جنيه',
          ),
          validator: (value) {
            final amount = _parseAmountInput(value ?? '');
            if (amount == null || amount <= 0) {
              return 'اكتب مبلغ أكبر من صفر';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        Text('التصنيف', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in _visibleCategories)
              ChoiceChip(
                label: Text(category),
                selected: selectedCategory == category,
                onSelected: (_) => onCategoryChanged(category),
              ),
          ],
        ),
        const SizedBox(height: 14),
        TextFormField(
          key: const Key('expense-description-field'),
          controller: descriptionController,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'الوصف',
            hintText: 'مثال: القهوة مع الشغل',
          ),
        ),
      ],
    );
  }

  List<String> get _visibleCategories {
    if (categories.contains(selectedCategory)) {
      return categories;
    }

    return [selectedCategory, ...categories];
  }

  static double? _parseAmountInput(String value) {
    final normalized = value
        .replaceAll('٫', '.')
        .replaceAll(',', '.')
        .replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
          const digits = {
            '٠': '0',
            '١': '1',
            '٢': '2',
            '٣': '3',
            '٤': '4',
            '٥': '5',
            '٦': '6',
            '٧': '7',
            '٨': '8',
            '٩': '9',
            '۰': '0',
            '۱': '1',
            '۲': '2',
            '۳': '3',
            '۴': '4',
            '۵': '5',
            '۶': '6',
            '۷': '7',
            '۸': '8',
            '۹': '9',
          };
          return digits[match.group(0)]!;
        });
    return double.tryParse(normalized);
  }
}

class _ParseConfidence extends StatelessWidget {
  const _ParseConfidence({required this.result});

  final ExpenseParseResult result;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final message = result.isConfident
        ? 'جاهز للحفظ بعد المراجعة'
        : 'ناقص: ${result.missingFields.join('، ')}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: result.isConfident
            ? colorScheme.secondaryContainer
            : colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(
              result.isConfident
                  ? Icons.verified_rounded
                  : Icons.info_outline_rounded,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
