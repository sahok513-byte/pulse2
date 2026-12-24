import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/hypno_engine.dart';
import 'package:pulse/hypno_phrases.dart';
import 'package:pulse/l10n/strings_extra.dart';

void main() {
  group('HypnoPhrases', () {
    test('has 12 fetishes with at least 8 phrases each', () {
      expect(HypnoPhrases.fetishes.length, 12);
      expect(
        HypnoPhrases.fetishes.map((f) => f.id).toSet(),
        {
          'sissification',
          'feminization',
          'submission',
          'humiliation',
          'chastity',
          'bondage',
          'public',
          'teasing',
          'maid',
          'toys',
          'under_clothes',
          'caught_risk',
        },
      );
      for (final fetish in HypnoPhrases.fetishes) {
        final total = fetish.phrases.values.fold<int>(
          0,
          (sum, list) => sum + list.length,
        );
        expect(total, greaterThanOrEqualTo(8), reason: fetish.id);
        for (final level in HypnoPhrases.levels) {
          expect(
            fetish.phrases[level]?.length ?? 0,
            greaterThanOrEqualTo(3),
            reason: '${fetish.id} $level',
          );
        }
      }
    });

    test('all phrase keys are unique across fetishes and neutral', () {
      final all = <String>[];
      for (final fetish in HypnoPhrases.fetishes) {
        for (final level in HypnoPhrases.levels) {
          all.addAll(fetish.phrases[level] ?? const []);
        }
      }
      for (final level in HypnoPhrases.levels) {
        all.addAll(HypnoPhrases.neutral[level] ?? const []);
      }
      expect(all.toSet().length, all.length);
      expect(all.length, 120);
    });

    test('each phrase has en, uk and de translation', () {
      for (final fetish in HypnoPhrases.fetishes) {
        expect(extraEn.containsKey(fetish.nameKey), isTrue);
        expect(extraUk.containsKey(fetish.nameKey), isTrue);
        expect(extraDe.containsKey(fetish.nameKey), isTrue);
        for (final level in HypnoPhrases.levels) {
          for (final phrase in fetish.phrases[level] ?? const <String>[]) {
            expect(extraEn.containsKey(phrase), isTrue, reason: phrase);
            expect(extraUk.containsKey(phrase), isTrue, reason: phrase);
            expect(extraDe.containsKey(phrase), isTrue, reason: phrase);
          }
        }
      }
      for (final level in HypnoPhrases.levels) {
        for (final phrase in HypnoPhrases.neutral[level] ?? const <String>[]) {
          expect(extraEn.containsKey(phrase), isTrue, reason: phrase);
          expect(extraUk.containsKey(phrase), isTrue, reason: phrase);
          expect(extraDe.containsKey(phrase), isTrue, reason: phrase);
        }
      }
    });

    test('pool follows active fetishes and level', () {
      final neutral = HypnoEngine.phrasePool(level: 'light');
      expect(neutral, HypnoPhrases.neutral[HypnoPhrases.levelLight]);

      final sissyLight = HypnoEngine.phrasePool(
        level: HypnoPhrases.levelLight,
        fetishIds: {'sissification'},
      );
      final sissyStrict = HypnoEngine.phrasePool(
        level: HypnoPhrases.levelStrict,
        fetishIds: {'sissification'},
      );
      expect(sissyLight.length, 3);
      expect(sissyStrict.length, 3);
      expect(sissyLight.toSet().intersection(sissyStrict.toSet()), isEmpty);

      final both = HypnoEngine.phrasePool(
        level: HypnoPhrases.levelMedium,
        fetishIds: {'sissification', 'submission'},
      );
      expect(both.length, 6);

      final oldOnly = HypnoEngine.phrasePool(
        level: HypnoPhrases.levelLight,
        fetishIds: {'stockings', 'dresses_skirts', 'corsets'},
      );
      expect(oldOnly, HypnoPhrases.neutral[HypnoPhrases.levelLight]);

      final mixed = HypnoEngine.phrasePool(
        level: HypnoPhrases.levelLight,
        fetishIds: {'stockings', 'feminization'},
      );
      expect(mixed.length, 3);
      expect(mixed, isNot(HypnoPhrases.neutral[HypnoPhrases.levelLight]));
    });

    test('deck does not repeat phrases back to back', () {
      final deck = HypnoEngine.phraseDeck(
        level: HypnoPhrases.levelMedium,
        fetishIds: {'toys', 'feminization'},
      );
      String? previous;
      final seen = <String>{};
      for (var i = 0; i < 120; i++) {
        final next = deck.next();
        expect(next, isNotNull);
        expect(next, isNot(previous));
        seen.add(next!);
        previous = next;
      }
      expect(seen.length, 6);
    });
  });
}
