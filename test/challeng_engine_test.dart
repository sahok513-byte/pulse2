import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/challeng_engine.dart';
import 'package:pulse/models.dart';

InventoryItem _item(String subtype, {int id = 1, String zone = 'wearing'}) {
  return InventoryItem(
    id: id,
    name: subtype,
    category: subtype,
    subtype: subtype,
    zone: zone,
  );
}

void main() {
  group('ChallengCondition parsing and text', () {
    test('roundtrips through JSON and keeps optional fields', () {
      const condition = ChallengCondition(
        placeKey: 'home',
        placeTitle: 'Дома',
        extreme: true,
        inscriptionKey: 'pulse',
        inscriptionTitle: 'PULSE',
        inscriptionOnKey: 'paper',
        inscriptionOnTitle: 'на бумаге',
        actionKey: 'two_photos',
        actionTitle: 'Два фото',
        items: [
          ChallengItem(
            id: 1,
            name: 'Платье',
            subtype: 'dress',
            zone: 'wearing',
          ),
          ChallengItem(
            id: 2,
            name: 'Каблуки',
            subtype: 'heels',
            zone: 'wearing',
          ),
        ],
      );

      final parsed = ChallengEngine.tryParse(condition.toJson());
      expect(parsed, isNotNull);
      expect(parsed!.toMap(), equals(condition.toMap()));
      expect(parsed.extreme, isTrue);
      expect(parsed.items.length, 2);
      expect(parsed.items.first.id, 1);
    });

    test('returns null for empty, plain text, and broken JSON', () {
      expect(ChallengEngine.tryParse(null), isNull);
      expect(ChallengEngine.tryParse(''), isNull);
      expect(ChallengEngine.tryParse('просто текст'), isNull);
      expect(ChallengEngine.tryParse('{'), isNull);
      expect(ChallengEngine.tryParse('[1, 2]'), isNull);
    });

    test(
      'builds readable text for places, items, inscriptions, and actions',
      () {
        const oneItem = ChallengCondition(
          placeKey: 'home',
          placeTitle: 'Дома',
          items: [
            ChallengItem(name: 'Платье', subtype: 'dress', zone: 'wearing'),
          ],
        );
        expect(oneItem.toText(), 'Дома · в платье');

        const twoItems = ChallengCondition(
          placeKey: 'home',
          placeTitle: 'Дома',
          items: [
            ChallengItem(name: 'Платье', subtype: 'dress', zone: 'wearing'),
            ChallengItem(name: 'Каблуки', subtype: 'heels', zone: 'wearing'),
          ],
        );
        expect(twoItems.toText(), 'Дома · в платье и на каблуках');

        const unknownItem = ChallengCondition(
          placeKey: 'home',
          placeTitle: 'Дома',
          items: [
            ChallengItem(
              name: 'Своя вещь',
              subtype: 'unknown',
              zone: 'wearing',
            ),
          ],
        );
        expect(unknownItem.toText(), 'Дома · + Своя вещь');

        const full = ChallengCondition(
          placeKey: 'home',
          placeTitle: 'Дома',
          inscriptionTitle: 'PULSE',
          inscriptionOnTitle: 'на теле',
          actionTitle: 'Фото',
        );
        expect(full.toText(), 'Дома · Надпись «PULSE» на теле · Фото');

        const empty = ChallengCondition(placeKey: 'home', placeTitle: '');
        expect(empty.toText(), 'Подтверди, что пояс на тебе');
      },
    );

    test('describe returns text for JSON and plain values', () {
      const condition = ChallengCondition(
        placeKey: 'home',
        placeTitle: 'Дома',
        actionTitle: 'Фото',
      );

      expect(ChallengEngine.describe(condition.toJson()), 'Дома · Фото');
      expect(ChallengEngine.describe('Обычный текст'), 'Обычный текст');
      expect(ChallengEngine.describe(null), 'Подтверди, что пояс на тебе');
      expect(ChallengEngine.describe(''), 'Подтверди, что пояс на тебе');
    });

    test('fromMap applies defaults and skips unknown item fields safely', () {
      final item = ChallengItem.fromMap({'name': null, 'subtype': 5});
      expect(item.id, isNull);
      expect(item.name, '');
      expect(item.subtype, '5');
      expect(item.zone, '');

      final condition = ChallengCondition.fromMap({
        'items': [
          {'name': 'Вещь', 'subtype': 'dress', 'zone': 'wearing'},
        ],
      });
      expect(condition.placeKey, 'home');
      expect(condition.placeTitle, 'Дома');
      expect(condition.extreme, isFalse);
      expect(condition.items.single.name, 'Вещь');
    });
  });

  group('ChallengEngine.generate', () {
    test('returns the same condition for the same seed', () {
      final first = ChallengEngine.generate(
        disabledPlaces: ChallengEngine.defaultDisabledPlaces(),
        allowBodyInscription: true,
        allowFace: true,
        inventory: const [],
        random: Random(123),
      );
      final second = ChallengEngine.generate(
        disabledPlaces: ChallengEngine.defaultDisabledPlaces(),
        allowBodyInscription: true,
        allowFace: true,
        inventory: const [],
        random: Random(123),
      );

      expect(first, isNotNull);
      expect(second, isNotNull);
      expect(first!.toMap(), equals(second!.toMap()));
    });

    test('does not add items when the inventory is empty', () {
      for (var seed = 0; seed < 25; seed++) {
        final result = ChallengEngine.generate(
          disabledPlaces: ChallengEngine.defaultDisabledPlaces(),
          allowBodyInscription: true,
          allowFace: true,
          inventory: const [],
          random: Random(seed),
        );

        expect(result, isNotNull, reason: 'seed $seed');
        expect(result!.items, isEmpty, reason: 'seed $seed');
      }
    });

    test('uses only base places when extreme places are disabled', () {
      for (var seed = 0; seed < 50; seed++) {
        final result = ChallengEngine.generate(
          disabledPlaces: ChallengEngine.defaultDisabledPlaces(),
          allowBodyInscription: true,
          allowFace: true,
          inventory: const [],
          random: Random(seed),
        );

        expect(result, isNotNull, reason: 'seed $seed');
        expect(result!.extreme, isFalse, reason: 'seed $seed');
        expect(
          ChallengEngine.basePlaces.containsKey(result.placeKey),
          isTrue,
          reason: 'seed $seed',
        );
      }
    });

    test(
      'skips disabled base places and falls back to home when none remain',
      () {
        final allButHome = <String>{
          ...ChallengEngine.basePlaces.keys.where((k) => k != 'home'),
          ...ChallengEngine.extremePlaces.keys,
        };

        for (var seed = 0; seed < 50; seed++) {
          final result = ChallengEngine.generate(
            disabledPlaces: allButHome,
            allowBodyInscription: true,
            allowFace: true,
            inventory: const [],
            random: Random(seed),
          );

          expect(result!.placeKey, 'home', reason: 'seed $seed');
          expect(result.extreme, isFalse, reason: 'seed $seed');
        }

        final disabledAll = <String>{
          ...ChallengEngine.basePlaces.keys,
          ...ChallengEngine.extremePlaces.keys,
        };
        final fallback = ChallengEngine.generate(
          disabledPlaces: disabledAll,
          allowBodyInscription: false,
          allowFace: false,
          inventory: const [],
          random: Random(1),
        );
        expect(fallback!.placeKey, 'home');
        expect(fallback.extreme, isFalse);
      },
    );

    test('respects allowFace and allowBodyInscription flags', () {
      for (var seed = 0; seed < 100; seed++) {
        final result = ChallengEngine.generate(
          disabledPlaces: ChallengEngine.defaultDisabledPlaces(),
          allowBodyInscription: false,
          allowFace: false,
          inventory: const [],
          random: Random(seed),
        );

        expect(result!.actionKey, isNot('face'), reason: 'seed $seed');
        expect(result.inscriptionOnKey, isNot('body'), reason: 'seed $seed');
        expect(result.inscriptionOnKey, isNot('ass'), reason: 'seed $seed');
      }
    });

    test('can pick eligible wearing items and toys from the inventory', () {
      var sawWearing = false;
      var sawToy = false;
      final inventory = [
        _item('dress', id: 1),
        _item('plug', id: 2, zone: 'anal'),
        _item('chastity', id: 3),
        _item('other', id: 4),
      ];

      for (var seed = 0; seed < 200; seed++) {
        final result = ChallengEngine.generate(
          disabledPlaces: ChallengEngine.defaultDisabledPlaces(),
          allowBodyInscription: true,
          allowFace: true,
          inventory: inventory,
          random: Random(seed),
        );

        for (final item in result!.items) {
          expect(item.subtype, isNot('chastity'));
          expect(item.subtype, isNot('other'));
          if (item.subtype == 'dress') sawWearing = true;
          if (item.subtype == 'plug') sawToy = true;
        }
      }

      expect(sawWearing, isTrue);
      expect(sawToy, isTrue);
    });
  });

  group('ChallengEngine helpers', () {
    test('uses all extreme places as the default disabled set', () {
      expect(
        ChallengEngine.defaultDisabledPlaces(),
        equals(ChallengEngine.extremePlaces.keys.toSet()),
      );
    });

    test('returns known item phrases and null for unknown subtypes', () {
      expect(ChallengEngine.itemPhrase('dress'), 'в платье');
      expect(ChallengEngine.itemPhrase('heels'), 'на каблуках');
      expect(ChallengEngine.itemPhrase('unknown'), isNull);
    });

    test('calculates initial and reroll deadlines', () {
      const now = 1000000;
      expect(
        ChallengEngine.initialDeadline(now),
        now + ChallengEngine.reportWindowMinutes * 60 * 1000,
      );

      final current = now + 60 * 60 * 1000;
      expect(
        ChallengEngine.rerollDeadline(current, now),
        current - ChallengEngine.rerollPenaltyMinutes * 60 * 1000,
      );

      expect(
        ChallengEngine.rerollDeadline(now + 10 * 60 * 1000, now),
        now + 5 * 60 * 1000,
      );
    });
  });
}
