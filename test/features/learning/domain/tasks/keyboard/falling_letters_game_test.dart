import 'package:flutter_test/flutter_test.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/falling_letters_game.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/falling_schedule.dart';
import 'package:school_tasks/features/learning/domain/tasks/keyboard/key_matcher.dart';
import 'package:school_tasks/features/learning/domain/word_content/language.dart';

void main() {
  FallingLettersGame build({
    List<String> letters = const ['a', 'b', 'a'],
    Language language = Language.en,
    Duration startDelay = Duration.zero,
  }) {
    return FallingLettersGame(
      items: letters,
      matcher: KeyMatcher(language),
      fallDuration: const Duration(seconds: 4),
      spawnInterval: const Duration(seconds: 1),
      startDelay: startDelay,
    );
  }

  FallingLettersGame buildCustom(List<String> items, KeyMatcher matcher) {
    return FallingLettersGame(
      items: items,
      matcher: matcher,
      fallDuration: const Duration(seconds: 4),
      spawnInterval: const Duration(seconds: 1),
    )..tick(Duration.zero);
  }

  group('FallingLettersGame', () {
    test('до появи першої літери натискання ігнорується', () {
      final game = build(startDelay: const Duration(seconds: 1));
      game.tick(const Duration(milliseconds: 500));

      expect(game.press('a'), KeyPressKind.noTarget);
      expect(game.visibleIndices, isEmpty);
    });

    test('зараховує найнижчу літеру', () {
      final game = build()..tick(Duration.zero);

      expect(game.press('a'), KeyPressKind.hit);
      expect(game.popped, 1);
    });

    test('збіг з вищою літерою є помилкою', () {
      final game = build()..tick(const Duration(seconds: 2));

      expect(game.visibleIndices, [0, 1, 2]);
      // Найнижча — 'a' (індекс 0), 'b' вище.
      expect(game.press('b'), KeyPressKind.wrong);
      expect(game.wrongPresses, 1);
      expect(game.popped, 0);
    });

    test('однакові літери: зараховується лише найнижча', () {
      final game = build()..tick(const Duration(seconds: 2));

      expect(game.press('a'), KeyPressKind.hit);
      expect(game.visibleIndices, [1, 2]);
      expect(game.press('b'), KeyPressKind.hit);
      expect(game.press('a'), KeyPressKind.hit);
      expect(game.isComplete, isTrue);
    });

    test('літера, що впала, рахується пропущеною', () {
      final game = build();

      expect(game.tick(const Duration(seconds: 4)), [0]);
      expect(game.missed, 1);
      expect(game.press('b'), KeyPressKind.hit);
    });

    test('великий стрибок часу пропускає всі літери', () {
      final game = build();

      expect(game.tick(const Duration(seconds: 20)), [0, 1, 2]);
      expect(game.isComplete, isTrue);
      expect(game.resolved, 3);
      expect(game.press('a'), KeyPressKind.noTarget);
    });

    test('час не повертається назад', () {
      final game = build()..tick(const Duration(seconds: 3));

      expect(game.tick(const Duration(seconds: 1)), isEmpty);
      expect(game.elapsed, const Duration(seconds: 3));
    });

    test('символ іншої абетки ігнорується', () {
      final game = build()..tick(Duration.zero);

      expect(game.press('ф'), KeyPressKind.foreign);
      expect(game.wrongPresses, 0);
    });

    test('регістр не має значення', () {
      final game = build()..tick(Duration.zero);

      expect(game.press('A'), KeyPressKind.hit);
    });

    test('турецька: I відповідає ı, İ відповідає i', () {
      final game = build(letters: ['ı', 'i'], language: Language.tr)
        ..tick(const Duration(seconds: 1));

      expect(game.press('i'), KeyPressKind.wrong);
      expect(game.press('I'), KeyPressKind.hit);
      expect(game.press('İ'), KeyPressKind.hit);
    });

    test('progressOf і totalDuration', () {
      final game = build()..tick(const Duration(seconds: 2));

      expect(game.progressOf(0), closeTo(0.5, 1e-9));
      expect(game.progressOf(2), 0.0);
      expect(game.totalDuration, const Duration(seconds: 6));
    });
  });

  group('caseSensitive і символи', () {
    test('неправильний регістр: помилка', () {
      final game = buildCustom([
        'Q',
      ], KeyMatcher(Language.en, caseSensitive: true));

      expect(game.press('q'), KeyPressKind.wrong);
      expect(game.press('Q'), KeyPressKind.hit);
    });

    test('неправильний регістр: підказка без помилки', () {
      final game = buildCustom(
        ['Q'],
        KeyMatcher(
          Language.en,
          caseSensitive: true,
          wrongCase: WrongCaseBehavior.hint,
        ),
      );

      expect(game.press('q'), KeyPressKind.wrongCase);
      expect(game.wrongPresses, 0);
    });

    test('цифри й символи', () {
      final letters = ['1', '.'];
      final game = buildCustom(
        letters,
        KeyMatcher(Language.en, targets: letters),
      );

      expect(game.press(' '), KeyPressKind.foreign);
      expect(game.press('!'), KeyPressKind.foreign);
      expect(game.press('2'), KeyPressKind.wrong);
      expect(game.press('1'), KeyPressKind.hit);
      expect(game.press('.'), KeyPressKind.noTarget);
    });

    test('апострофи рівнозначні', () {
      final game = buildCustom([
        "'",
      ], KeyMatcher(Language.uk, targets: const ["'"]));

      expect(game.press('ʼ'), KeyPressKind.hit);
    });
  });

  group('слова й фрази', () {
    test('курсор у слові', () {
      final game = buildCustom(['ab'], KeyMatcher(Language.en));

      expect(game.press('a'), KeyPressKind.progress);
      expect(game.typedOf(0), 1);
      expect(game.popped, 0);

      expect(game.press('b'), KeyPressKind.hit);
      expect(game.popped, 1);
      expect(game.correctChars, 2);
      expect(game.isComplete, isTrue);
    });

    test('неправильна клавіша не зсуває курсор', () {
      final game = buildCustom(['ab'], KeyMatcher(Language.en));

      expect(game.press('x'), KeyPressKind.wrong);
      expect(game.typedOf(0), 0);
      expect(game.press('a'), KeyPressKind.progress);
      expect(game.press('x'), KeyPressKind.wrong);
      expect(game.typedOf(0), 1);
      expect(game.wrongPresses, 2);
    });

    test('пропущене слово зберігає набране', () {
      final game = buildCustom(['abc', 'd'], KeyMatcher(Language.en))
        ..tick(const Duration(seconds: 1));

      game.press('a');
      game.press('b');

      expect(game.tick(const Duration(seconds: 4)), [0]);
      expect(game.typedOf(0), 2);
      expect(game.correctChars, 2);
      expect(game.totalChars, 4);
      expect(game.missed, 1);
      expect(game.press('d'), KeyPressKind.hit);
    });

    test('пробіл у фразі', () {
      final game = buildCustom([
        'a b',
      ], KeyMatcher(Language.en, targets: const ['a b']));

      expect(game.press('a'), KeyPressKind.progress);
      expect(game.press(' '), KeyPressKind.progress);
      expect(game.press('b'), KeyPressKind.hit);
    });

    test('без пробілу в цілях пробіл ігнорується', () {
      expect(KeyMatcher(Language.en).isKnown(' '), isFalse);
    });

    test('нерівномірний розклад появ', () {
      final game = FallingLettersGame.scheduled(
        items: ['a', 'b'],
        matcher: KeyMatcher(Language.en),
        fallDuration: const Duration(seconds: 6),
        spawnTimes: const [Duration.zero, Duration(seconds: 3)],
      );

      game.tick(const Duration(seconds: 1));
      expect(game.visibleIndices, [0]);

      game.tick(const Duration(seconds: 3));
      expect(game.visibleIndices, [0, 1]);
      expect(game.totalDuration, const Duration(seconds: 9));
    });

    test('розклад має строго зростати', () {
      expect(
        () => FallingLettersGame.scheduled(
          items: ['a', 'b'],
          matcher: KeyMatcher(Language.en),
          fallDuration: const Duration(seconds: 6),
          spawnTimes: const [Duration(seconds: 1), Duration(seconds: 1)],
        ),
        throwsArgumentError,
      );
    });
  });

  group('FallingSchedule.byLength', () {
    FallingSchedule schedule(List<int> lengths) {
      return FallingSchedule.byLength(
        lengths: lengths,
        travelPx: 300,
        speedPxPerSecond: 100,
        spacingPx: 100,
        secondsPerChar: 1,
        reserveSeconds: 3,
      );
    }

    test('час падіння вистачає на найдовше слово', () {
      // max(300 / 100, 5 * 1 + 3) = 8 с.
      expect(schedule([1, 5]).fallDuration, const Duration(seconds: 8));
    });

    test('інтервал не менший за час набору слова', () {
      expect(schedule([5, 1]).spawnTimes[1], const Duration(seconds: 5));
    });

    test('інтервал не менший за мінімальну відстань', () {
      // 100 * 8 / 300 = 2.667 с для коротких слів.
      final times = schedule([1, 5, 1]).spawnTimes;

      expect(times[1].inMilliseconds, closeTo(2667, 1));
    });
  });
}
