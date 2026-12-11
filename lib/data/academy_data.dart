import 'dart:math';
import '../models/models.dart';
import 'lessons_part1.dart';
import 'lessons_part2.dart';

class AcademyData {
  static final List<Lesson> lessons = [
    ...lessonsPart1,
    ...lessonsPart2,
  ];

  static final List<Verse> allVerses = [
    for (final lesson in lessons) ...lesson.verses,
  ];

  static Lesson getLessonById(int id) {
    return lessons.firstWhere(
      (l) => l.id == id,
      orElse: () => lessons.first,
    );
  }

  /// Generates exactly 10 randomized questions for a lesson quiz,
  /// shuffling both question selection and MCQ option order each attempt.
  static List<QuizQuestion> generateLessonQuiz(int lessonId) {
    final lesson = getLessonById(lessonId);
    final rng = Random();
    final pool = List<QuizQuestion>.from(lesson.questionPool)..shuffle(rng);
    final selected = pool.take(10).toList();
    return selected.map((q) => _shuffleOptions(q, rng)).toList();
  }

  /// Generates exactly 50 randomized, balanced questions from all 8 lessons
  /// for the Final Exam, with shuffled MCQ options.
  static List<QuizQuestion> generateFinalExam() {
    final rng = Random();
    final List<QuizQuestion> selected = [];
    final List<QuizQuestion> remaining = [];

    // Take 6 balanced questions from each of the 8 lessons (= 48)
    for (final lesson in lessons) {
      final pool = List<QuizQuestion>.from(lesson.questionPool)..shuffle(rng);
      selected.addAll(pool.take(6));
      remaining.addAll(pool.skip(6));
    }

    // Add 2 more random questions from the remaining pool (= 50 total)
    remaining.shuffle(rng);
    selected.addAll(remaining.take(2));
    selected.shuffle(rng);

    return selected.map((q) => _shuffleOptions(q, rng)).toList();
  }

  static QuizQuestion _shuffleOptions(QuizQuestion q, Random rng) {
    if (q.type == QuestionType.mcq && q.options.isNotEmpty) {
      final opts = List<String>.from(q.options)..shuffle(rng);
      return QuizQuestion(
        id: q.id,
        lessonId: q.lessonId,
        type: q.type,
        prompt: q.prompt,
        options: opts,
        correctAnswer: q.correctAnswer,
        acceptedAnswers: q.acceptedAnswers,
        explanation: q.explanation,
      );
    }
    return q;
  }
}
