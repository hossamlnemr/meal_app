import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../data/ingredient_synonyms.dart';
import '../models/recipe.dart';
import '../providers/fridge_provider.dart';
import '../providers/locale_provider.dart';
import 'meal_details_screen.dart';

/// منظم وصفات من مكونات البيت: اكتب أو قول بالمايك اللي عندك
/// في التلاجة، والتطبيق يقترح أكلة بالمطابقة المحلية من ملف
/// الوصفات الكبير — بدون سيرفر أو أي خدمة مدفوعة.
class FridgeScreen extends ConsumerStatefulWidget {
  const FridgeScreen({super.key, this.embedded = false});

  /// عند التضمين داخل شاشة التبويبات لا نعرض AppBar خاصًا.
  final bool embedded;

  @override
  ConsumerState<FridgeScreen> createState() => _FridgeScreenState();
}

class _FridgeScreenState extends ConsumerState<FridgeScreen> {
  String _latestText = '';

  final SpeechToText _speech = SpeechToText();
  bool _speechReady = false;
  bool _listening = false;
  bool _voiceErrorShown = false;
  String _heardText = '';

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// بدء/إيقاف الإدخال بالصوت بالعربية المصرية، مع رجوع هادئ
  /// للكتابة لو المايك أو الإذن مش متاحين.
  Future<void> _toggleListening() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (!_speechReady) {
      _speechReady = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if (status == 'doneNoResult') {
            setState(() => _listening = false);
            if (_heardText.trim().isEmpty && !_voiceErrorShown) {
              _showMessage(trWithLocale(
                  'voice_no_speech', ref.read(localeProvider)));
            }
          } else if (status == 'done' || status == 'notListening') {
            setState(() => _listening = false);
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() => _listening = false);
          _voiceErrorShown = true;
          // أخطاء المتصفح على الويب: not-allowed لو الإذن مرفوض،
          // وnetwork لو خدمة التعرف مش واصلة، وno-speech لو مفيش صوت.
          final msg = error.errorMsg;
          final key = (msg.contains('not-allowed') ||
                  msg.contains('service-not-allowed') ||
                  msg.contains('permission'))
              ? 'mic_permission'
              : msg.contains('network')
                  ? 'voice_network'
                  : msg.contains('no-speech') || msg.contains('no_match')
                      ? 'voice_no_speech'
                      : 'voice_unavailable';
          _showMessage(trWithLocale(key, ref.read(localeProvider)));
        },
      );
    }
    if (!_speechReady) {
      // على الويب فشل التهيئة معناه المتصفح مش بيدعم التعرف على الصوت.
      _showMessage(
          trWithLocale('voice_unavailable', ref.read(localeProvider)));
      return;
    }
    // على الويب locales() بترجع قائمة فاضية، فلازم نمرر العربية
    // المصرية صراحة بصيغة BCP47 وإلا المتصفح يسمع بلغة تانية.
    // على أندرويد نختار من اللغات المتاحة على الجهاز.
    String? localeId;
    if (kIsWeb) {
      localeId = 'ar-EG';
    } else {
      final locales = await _speech.locales();
      for (final locale in locales) {
        if (locale.localeId == 'ar_EG') {
          localeId = 'ar_EG';
          break;
        }
        if (localeId == null && locale.localeId.startsWith('ar')) {
          localeId = locale.localeId;
        }
      }
    }
    setState(() {
      _listening = true;
      _voiceErrorShown = false;
      _heardText = '';
    });
    await _speech.listen(
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      onResult: (result) {
        if (!mounted) return;
        setState(() => _heardText = result.recognizedWords);
        if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
          ref
              .read(fridgeProvider.notifier)
              .addSpokenIngredients(result.recognizedWords);
          setState(() => _listening = false);
        }
      },
    );
  }

  void _add() {
    final text = _latestText.trim();
    if (text.isEmpty) return;
    ref.read(fridgeProvider.notifier).addIngredient(text);
    _latestText = '';
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(fridgeProvider);
    final suggestions = ref.watch(fridgeSuggestionsProvider);
    final known = ref.watch(knownIngredientsProvider);

    final content = Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('fridge_intro', ref)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Autocomplete<String>(
                        optionsBuilder: (value) {
                          final query = normalizeIngredient(value.text);
                          if (query.isEmpty) return const Iterable.empty();
                          return known.where((name) =>
                              normalizeIngredient(name).contains(query));
                        },
                        onSelected: (selection) {
                          ref
                              .read(fridgeProvider.notifier)
                              .addIngredient(selection);
                          _latestText = '';
                        },
                        fieldViewBuilder:
                            (context, controller, focusNode, onSubmitted) {
                          return TextField(
                            controller: controller,
                            focusNode: focusNode,
                            decoration: InputDecoration(
                              hintText: tr('fridge_hint', ref),
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (value) => _latestText = value,
                            onSubmitted: (_) {
                              _add();
                              controller.clear();
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _toggleListening,
                      tooltip: _listening ? tr('stop_listening', ref) : tr('voice_input', ref),
                      style: _listening
                          ? IconButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.error,
                            )
                          : null,
                      icon: Icon(_listening ? Icons.stop : Icons.mic),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _add,
                      icon: const Icon(Icons.add),
                      label: Text(tr('add', ref)),
                    ),
                  ],
                ),
                if (_listening || _heardText.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        _listening ? Icons.mic : Icons.check_circle_outline,
                        size: 18,
                        color: _listening
                            ? Theme.of(context).colorScheme.error
                            : null,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _heardText.isEmpty
                              ? tr('listening_example', ref)
                              : _heardText,
                        ),
                      ),
                    ],
                  ),
                ],
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(tr('fridge_items', ref),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () =>
                            ref.read(fridgeProvider.notifier).clear(),
                        icon: const Icon(Icons.delete_sweep, size: 18),
                        label: Text(tr('clear_all', ref)),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in items)
                        InputChip(
                          label: Text(item),
                          onDeleted: () => ref
                              .read(fridgeProvider.notifier)
                              .removeIngredient(item),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.kitchen, size: 56),
                          const SizedBox(height: 12),
                          Text(
                            tr('fridge_empty', ref),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : suggestions.isEmpty
                    ? Center(
                        child: Text(tr('fridge_no_match', ref)),
                      )
                    : ListView.builder(
                        itemCount: suggestions.length,
                        itemBuilder: (context, index) =>
                            _SuggestionCard(suggestion: suggestions[index]),
                      ),
          ),
        ],
    );
    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('fridge_title', ref)),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: tr('clear_all', ref),
              onPressed: () => ref.read(fridgeProvider.notifier).clear(),
            ),
        ],
      ),
      body: content,
    );
  }
}

class _SuggestionCard extends ConsumerWidget {
  const _SuggestionCard({required this.suggestion});

  final FridgeSuggestion suggestion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final recipe = suggestion.recipe;
    final missing = suggestion.missing;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          child: Text('${(suggestion.matchRatio * 100).round()}%'),
        ),
        title: Text(recipe.title),
        subtitle: Text(
          '${recipe.mealTypeLabelFor(locale)} • ${recipe.tier.labelFor(locale)} • '
          '${recipe.method.labelFor(locale)} • ${recipe.durationMinutes} ${tr('minutes', ref)}\n'
          '${missing.isEmpty ? tr('all_ingredients_available', ref) : '${tr('missing', ref)}: ${missing.map((i) => i.name).join(locale == 'ar' ? '، ' : ', ')}'}\n'
          '${recipe.nutrition.calories} ${tr('kcal', ref)} / ${tr('per_100g', ref)} • ${tr('protein', ref)} ${recipe.nutrition.protein.toStringAsFixed(recipe.nutrition.protein % 1 == 0 ? 0 : 1)} ${tr('gram', ref)}${recipe.isHealthy ? ' • ${tr('healthy_badge', ref)}' : ''}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => MealDetail(meal: recipe.toMeal()),
            ),
          );
        },
      ),
    );
  }
}
