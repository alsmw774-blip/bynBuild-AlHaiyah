import 'package:flutter/material.dart';
import '../data/academy_data.dart';
import '../models/models.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_pattern.dart';
import 'certificate_screen.dart';
import 'lesson_detail_screen.dart';

class QuizScreen extends StatefulWidget {
  final bool isFinalExam;
  final Lesson? lesson;
  final ProgressService progress;

  const QuizScreen._({
    required this.isFinalExam,
    this.lesson,
    required this.progress,
  });

  factory QuizScreen.lesson({
    required Lesson lesson,
    required ProgressService progress,
  }) {
    return QuizScreen._(
      isFinalExam: false,
      lesson: lesson,
      progress: progress,
    );
  }

  factory QuizScreen.finalExam({
    required ProgressService progress,
  }) {
    return QuizScreen._(
      isFinalExam: true,
      lesson: null,
      progress: progress,
    );
  }

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<QuizQuestion> _questions;
  final Map<int, String> _userAnswers = {};
  final TextEditingController _textController = TextEditingController();
  int _currentIndex = 0;
  bool _submitted = false;
  int _correctCount = 0;
  int _scorePercent = 0;
  bool _passed = false;

  @override
  void initState() {
    super.initState();
    _initQuiz();
  }

  void _initQuiz() {
    _questions = widget.isFinalExam
        ? AcademyData.generateFinalExam()
        : AcademyData.generateLessonQuiz(widget.lesson!.id);
    _userAnswers.clear();
    _currentIndex = 0;
    _submitted = false;
    _correctCount = 0;
    _scorePercent = 0;
    _passed = false;
    _textController.clear();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  bool _isAnswerCorrect(QuizQuestion q, String? rawAnswer) {
    if (rawAnswer == null || rawAnswer.trim().isEmpty) return false;
    if (q.type == QuestionType.fillBlank) {
      final normUser = normalizeArabic(rawAnswer);
      final targets = <String>[
        q.correctAnswer,
        ...q.acceptedAnswers,
      ].map(normalizeArabic);
      return targets.contains(normUser);
    }
    return rawAnswer.trim() == q.correctAnswer.trim();
  }

  void _syncTextForCurrent() {
    final q = _questions[_currentIndex];
    if (q.type == QuestionType.fillBlank) {
      _textController.text = _userAnswers[_currentIndex] ?? '';
    }
  }

  void _goToQuestion(int index) {
    setState(() {
      _currentIndex = index;
      _syncTextForCurrent();
    });
  }

  Future<void> _submitQuiz() async {
    int correct = 0;
    for (int i = 0; i < _questions.length; i++) {
      if (_isAnswerCorrect(_questions[i], _userAnswers[i])) {
        correct++;
      }
    }

    final int total = _questions.length;
    final int percent = ((correct * 100) / total).round();

    bool passed;
    if (widget.isFinalExam) {
      passed = await widget.progress.recordFinalExamResult(percent);
    } else {
      passed = await widget.progress.recordLessonQuizResult(
        widget.lesson!.id,
        percent,
      );
    }

    if (!mounted) return;
    setState(() {
      _correctCount = correct;
      _scorePercent = percent;
      _passed = passed;
      _submitted = true;
    });
  }

  void _confirmSubmit() {
    final unanswered = _questions.length - _userAnswers.length;
    if (unanswered > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('يرجى الإجابة عن جميع الأسئلة أولاً (متبقي $unanswered).'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }
    _submitQuiz();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isFinalExam
        ? 'الاختبار النهائي الشامل'
        : 'اختبار الدرس ${widget.lesson!.id}';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: IslamicPatternBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: _submitted ? _buildResultsView() : _buildQuestionView(),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionView() {
    final q = _questions[_currentIndex];
    final currentAnswer = _userAnswers[_currentIndex];
    final isLast = _currentIndex == _questions.length - 1;
    final pointsPerQ = widget.isFinalExam ? 2 : 10;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Progress bar & header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'السؤال ${_currentIndex + 1} من ${_questions.length}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 15,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Text(
                  _typeLabel(q.type),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_currentIndex + 1) / _questions.length,
              minHeight: 8,
              backgroundColor: AppColors.surfaceAlt,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: SingleChildScrollView(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '($pointsPerQ درجات)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        q.prompt,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          height: 1.7,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 18),
                      if (q.type == QuestionType.fillBlank)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller: _textController,
                              textDirection: TextDirection.rtl,
                              decoration: const InputDecoration(
                                labelText: 'اكتب الكلمة المفقودة هنا',
                                hintText: 'يمكن الكتابة بدون تشكيل...',
                                prefixIcon: Icon(Icons.edit_rounded),
                              ),
                              onChanged: (val) {
                                setState(() {
                                  if (val.trim().isEmpty) {
                                    _userAnswers.remove(_currentIndex);
                                  } else {
                                    _userAnswers[_currentIndex] = val;
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'ملاحظة: يتم تصحيح الإجابة تلقائياً مع مراعاة عدم اشتراط التشكيل.',
                              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                            ),
                          ],
                        )
                      else
                        ...q.options.map((opt) {
                          final selected = currentAnswer == opt;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary.withAlpha(20)
                                  : AppColors.ivory,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.gold.withAlpha(110),
                                width: selected ? 1.8 : 1,
                              ),
                            ),
                            child: RadioListTile<String>(
                              value: opt,
                              groupValue: currentAnswer,
                              activeColor: AppColors.primary,
                              title: Text(
                                opt,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight:
                                      selected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              onChanged: (val) {
                                if (val == null) return;
                                setState(() {
                                  _userAnswers[_currentIndex] = val;
                                });
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              if (_currentIndex > 0)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _goToQuestion(_currentIndex - 1),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('السابق'),
                  ),
                ),
              if (_currentIndex > 0) const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (!isLast) {
                      if ((_userAnswers[_currentIndex] ?? '').trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('اختر أو اكتب إجابة قبل الانتقال للسؤال التالي.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }
                      _goToQuestion(_currentIndex + 1);
                    } else {
                      _confirmSubmit();
                    }
                  },
                  icon: Icon(isLast ? Icons.check_circle_rounded : Icons.arrow_forward_rounded),
                  label: Text(isLast ? 'إنهاء الاختبار وعرض النتيجة' : 'السؤال التالي'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsView() {
    final total = _questions.length;
    final wrongCount = total - _correctCount;
    final hasNextLesson = !widget.isFinalExam &&
        widget.lesson!.id < ProgressService.totalLessons &&
        _passed;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _passed
                  ? [AppColors.primary, AppColors.success]
                  : [AppColors.danger, const Color(0xFF7D2323)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold, width: 1.6),
          ),
          child: Column(
            children: [
              Icon(
                _passed ? Icons.emoji_events_rounded : Icons.refresh_rounded,
                color: AppColors.goldLight,
                size: 56,
              ),
              const SizedBox(height: 10),
              Text(
                _passed ? 'أحسنت! تم اجتياز الاختبار بنجاح' : 'لم تبلغ درجة النجاح (80%)',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'النتيجة: $_scorePercent / 100  ($_scorePercent%)',
                style: const TextStyle(
                  color: AppColors.goldLight,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _resultStat('صحيحة', '$_correctCount', Icons.check_circle_outline),
                  _resultStat('خاطئة', '$wrongCount', Icons.cancel_outlined),
                  _resultStat('الإتقان', '$_scorePercent%', Icons.star_outline),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _passed
                    ? (widget.isFinalExam
                        ? 'مبارك! يمكنك الآن عرض شهادة إتمام منظومة الحائية.'
                        : (hasNextLesson
                            ? 'تم فتح الدرس ${widget.lesson!.id + 1} بنجاح 🔓'
                            : 'أكملت جميع الدروس! الاختبار النهائي مفتوح الآن 🔓'))
                    : 'يبقى الدرس التالي مقفلاً حتى تحقق 80% على الأقل. يمكنك إعادة الاختبار الآن بأسئلة وخيارات متجددة.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.ivory, fontSize: 13.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Action buttons
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _initQuiz();
                  });
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('إعادة الاختبار بأسئلة وترتيب جديد'),
              ),
            ),
            if (hasNextLesson)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.primaryDark,
                  ),
                  onPressed: () {
                    final nextLesson =
                        AcademyData.getLessonById(widget.lesson!.id + 1);
                    widget.progress.setLastLesson(nextLesson.id);
                    Navigator.of(context).pushReplacement(
                      smoothRoute(
                        LessonDetailScreen(
                          lesson: nextLesson,
                          progress: widget.progress,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.lock_open_rounded),
                  label: Text('الانتقال إلى الدرس ${widget.lesson!.id + 1}'),
                ),
              ),
            if (widget.isFinalExam && _passed)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: AppColors.primaryDark,
                  ),
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      smoothRoute(CertificateScreen(progress: widget.progress)),
                    );
                  },
                  icon: const Icon(Icons.workspace_premium_rounded),
                  label: const Text('عرض شهادة إتمام المنظومة'),
                ),
              ),
          ],
        ),

        const SizedBox(height: 20),
        const Text(
          'مراجعة الإجابات الصحيحة والخاطئة',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 10),

        ...List.generate(_questions.length, (i) {
          final q = _questions[i];
          final ans = _userAnswers[i] ?? 'لم تُجب';
          final ok = _isAnswerCorrect(q, _userAnswers[i]);

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: ok ? AppColors.success : AppColors.danger,
                width: 1.2,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                        color: ok ? AppColors.success : AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'س${i + 1}: ${q.prompt}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'إجابتك: $ans',
                    style: TextStyle(
                      color: ok ? AppColors.success : AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (!ok) ...[
                    const SizedBox(height: 4),
                    Text(
                      'الإجابة الصحيحة: ${q.correctAnswer}',
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'التوضيح: ${q.explanation}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _resultStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.goldLight, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.ivory, fontSize: 12),
        ),
      ],
    );
  }

  String _typeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.mcq:
        return 'اختيار من متعدد';
      case QuestionType.trueFalse:
        return 'صح أو خطأ';
      case QuestionType.fillBlank:
        return 'إكمال الفراغ';
    }
  }
}
