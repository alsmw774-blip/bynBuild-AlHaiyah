import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/academy_data.dart';
import '../models/models.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TtsService _tts = TtsService();
  String _searchQuery = '';
  int? _selectedLessonId;
  int? _playingVerseNumber;

  @override
  void initState() {
    super.initState();
    _tts.init(
      onComplete: () {
        if (mounted) setState(() => _playingVerseNumber = null);
      },
      onError: () {
        if (mounted) setState(() => _playingVerseNumber = null);
      },
    );
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speakVerse(Verse verse) async {
    if (_playingVerseNumber == verse.number) {
      await _tts.stop();
      setState(() => _playingVerseNumber = null);
      return;
    }
    setState(() => _playingVerseNumber = verse.number);
    final ok = await _tts.speak(verse.spokenText);
    if (!ok && mounted) {
      setState(() => _playingVerseNumber = null);
    }
  }

  void _copyAllVerses() {
    final text = AcademyData.allVerses
        .map((v) => '${v.number}. ${v.firstHalf} ... ${v.secondHalf}')
        .join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ منظومة الحائية كاملة بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final normQuery = normalizeArabic(_searchQuery);
    final filtered = AcademyData.allVerses.where((v) {
      if (_selectedLessonId != null && v.lessonId != _selectedLessonId) {
        return false;
      }
      if (normQuery.isEmpty) return true;
      return normalizeArabic(v.fullText).contains(normQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('مكتبة الأبيات'),
        actions: [
          IconButton(
            tooltip: 'نسخ المنظومة كاملة',
            icon: const Icon(Icons.copy_all_rounded),
            onPressed: _copyAllVerses,
          ),
        ],
      ),
      body: IslamicPatternBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'ابحث في أبيات منظومة الحائية...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: ChoiceChip(
                          label: const Text('الكل (٣٣)'),
                          selected: _selectedLessonId == null,
                          selectedColor: AppColors.goldSoft,
                          onSelected: (_) =>
                              setState(() => _selectedLessonId = null),
                        ),
                      ),
                      ...AcademyData.lessons.map((l) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ChoiceChip(
                            label: Text('الدرس ${l.id}'),
                            selected: _selectedLessonId == l.id,
                            selectedColor: AppColors.goldSoft,
                            onSelected: (_) =>
                                setState(() => _selectedLessonId = l.id),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد أبيات مطابقة للبحث.',
                            style: TextStyle(color: AppColors.textMuted),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final v = filtered[index];
                            final isPlaying = _playingVerseNumber == v.number;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 13,
                                              backgroundColor: AppColors.primary,
                                              child: Text(
                                                '${v.number}',
                                                style: const TextStyle(
                                                  color: AppColors.goldLight,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'الدرس ${v.lessonId}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              tooltip: 'نسخ البيت',
                                              icon: const Icon(
                                                Icons.copy_rounded,
                                                size: 19,
                                                color: AppColors.textMuted,
                                              ),
                                              onPressed: () {
                                                Clipboard.setData(
                                                  ClipboardData(text: v.fullText),
                                                );
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  const SnackBar(
                                                    content: Text('تم نسخ البيت'),
                                                    duration:
                                                        Duration(seconds: 1),
                                                  ),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              visualDensity:
                                                  VisualDensity.compact,
                                              tooltip:
                                                  isPlaying ? 'إيقاف' : 'استماع',
                                              icon: Icon(
                                                isPlaying
                                                    ? Icons.stop_circle_rounded
                                                    : Icons.volume_up_rounded,
                                                color: AppColors.primary,
                                              ),
                                              onPressed: () => _speakVerse(v),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Text(
                                      v.firstHalf,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryDark,
                                        height: 1.8,
                                      ),
                                    ),
                                    Text(
                                      v.secondHalf,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                        height: 1.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
