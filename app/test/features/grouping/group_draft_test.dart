import 'package:brackety/features/grouping/state/group_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DraftGroup pick(
    DraftGroup draft,
    List<String> ids, {
    Set<String> grouped = const {},
  }) {
    for (final id in ids) {
      draft = draft.toggle(id, grouped: grouped.contains(id));
    }
    return draft;
  }

  test('four picks complete a group and the rest become unavailable', () {
    final draft = pick(const DraftGroup(), ['a', 'b', 'c', 'd']);

    expect(draft.isComplete, isTrue);
    expect(draft.members, ['a', 'b', 'c', 'd']);
    expect(draft.stateOf('e', grouped: false), PickState.unavailable);
    expect(draft.toggle('e', grouped: false).members, hasLength(4));
  });

  test('tapping a pick again removes it', () {
    final draft = pick(const DraftGroup(), ['a', 'b', 'a']);

    expect(draft.members, ['b']);
    expect(draft.isComplete, isFalse);
  });

  test('participants already in a group cannot be picked', () {
    final draft = pick(const DraftGroup(), ['a'], grouped: {'a'});

    expect(draft.members, isEmpty);
    expect(draft.stateOf('a', grouped: true), PickState.unavailable);
  });

  test(
    'in ghost mode the fourth pick is the ghost and may be in a group already',
    () {
      var draft = const DraftGroup().setGhostMode(true);
      draft = pick(draft, ['a', 'b', 'c']);

      expect(draft.choosingGhost, isTrue);
      expect(draft.stateOf('x', grouped: true), PickState.free);
      expect(draft.stateOf('a', grouped: false), PickState.member);

      draft = pick(draft, ['x'], grouped: {'x'});
      expect(draft.ghosts, ['x']);
      expect(draft.stateOf('x', grouped: true), PickState.ghost);
      expect(draft.isComplete, isTrue);
      expect(draft.stateOf('y', grouped: false), PickState.unavailable);
    },
  );

  test('turning ghost mode on with four picks makes the last one the ghost, and off drops it', () {
    var draft = pick(const DraftGroup(), [
      'a',
      'b',
      'c',
      'd',
    ]).setGhostMode(true);

    expect(draft.members, ['a', 'b', 'c']);
    expect(draft.ghosts, ['d']);

    draft = draft.setGhostMode(false);
    expect(draft.members, ['a', 'b', 'c']);
    expect(draft.ghosts, isEmpty);
    expect(draft.isComplete, isFalse);
  });

  group(
    '"Add as wildcard" (F1-2: a wildcard picked first was saved as real)',
    () {
      test('a free participant picked first joins as the wildcard', () {
        var draft = const DraftGroup().setGhostMode(true).withPickGhost(true);
        expect(draft.addsAsGhost, isTrue);

        draft = pick(draft, ['x']);
        expect(draft.ghosts, ['x']);
        expect(draft.members, isEmpty);

        draft = pick(draft.withPickGhost(false), ['a', 'b', 'c']);
        expect(draft.members, ['a', 'b', 'c']);
        expect(draft.ghosts, ['x']);
        expect(draft.isComplete, isTrue);
      });

      test('the wildcard can go in any place, not only first or last', () {
        var draft = pick(const DraftGroup().setGhostMode(true), ['a']);
        draft = pick(draft.withPickGhost(true), ['x']);
        draft = pick(draft.withPickGhost(false), ['b', 'c']);

        expect(draft.members, ['a', 'b', 'c']);
        expect(draft.ghosts, ['x']);
        expect(draft.isComplete, isTrue);
      });

      test(
        'with 3 wildcards the 4th pick is real and the choice is locked',
        () {
          var draft = const DraftGroup().setGhostMode(true).withPickGhost(true);
          draft = pick(draft, ['x', 'y', 'z']);

          expect(draft.ghosts, ['x', 'y', 'z']);
          expect(draft.roleForced, isTrue);
          expect(draft.addsAsGhost, isFalse);
          expect(draft.stateOf('a', grouped: false), PickState.free);

          draft = pick(draft, ['a']);
          expect(draft.members, ['a']);
          expect(draft.isComplete, isTrue);
        },
      );

      test('with 3 real the choice is locked on wildcard', () {
        final draft = pick(const DraftGroup().setGhostMode(true), [
          'a',
          'b',
          'c',
        ]);
        expect(draft.roleForced, isTrue);
        expect(draft.addsAsGhost, isTrue);
      });

      test('turning wildcard mode off and on again starts with "Normal"', () {
        final draft = const DraftGroup()
            .setGhostMode(true)
            .withPickGhost(true)
            .setGhostMode(false)
            .setGhostMode(true);
        expect(draft.pickGhost, isFalse);
        expect(draft.addsAsGhost, isFalse);
      });

      test(
        'in a group of teams it only applies while a wildcard team fits',
        () {
          var draft = const DraftGroup(ofTeams: true)
              .setGhostMode(true)
              .withPickGhost(true);
          expect(draft.addsAsGhost, isTrue);

          draft = draft
              .addGhostTeam(['p1', 'p2'])
              .addGhostTeam(['p3', 'p4'])
              .addGhostTeam(['p5', 'p6']);
          expect(draft.canAddGhostTeam, isFalse);
          expect(draft.addsAsGhost, isFalse);
          expect(draft.toggle('t1', grouped: false).members, ['t1']);
        },
      );
    },
  );

  test('removing a member in ghost mode keeps the ghost', () {
    var draft = pick(const DraftGroup().setGhostMode(true), [
      'a',
      'b',
      'c',
      'x',
    ]);

    draft = draft.toggle('b', grouped: false);

    expect(draft.members, ['a', 'c']);
    expect(draft.ghosts, ['x']);
  });

  group('groups of teams', () {
    test('up to three wildcard teams of 2 or 3 fill a group of teams in', () {
      var draft = pick(const DraftGroup(ofTeams: true), [
        't1',
      ]).setGhostMode(true);

      expect(draft.choosingGhost, isFalse);
      expect(draft.canAddGhostTeam, isTrue);
      expect(draft.addGhostTeam(['p1']), same(draft));
      expect(draft.addGhostTeam(['p1', 'p2', 'p3', 'p4']), same(draft));

      draft = draft
          .addGhostTeam(['p1', 'p2'])
          .addGhostTeam(['p3', 'p4', 'p5'])
          .addGhostTeam(['p6', 'p7']);
      expect(draft.isComplete, isTrue);
      expect(draft.canAddGhostTeam, isFalse);
      expect(draft.stateOf('t2', grouped: false), PickState.unavailable);
      expect(draft.ghostTeamPeople, hasLength(7));

      draft = draft.removeGhostTeam(1);
      expect(draft.isComplete, isFalse);
      expect(draft.ghostTeams, [
        ['p1', 'p2'],
        ['p6', 'p7'],
      ]);
    });

    test('turning wildcard mode on with four teams drops the fourth, not making it a wildcard', () {
      final draft = pick(const DraftGroup(ofTeams: true), [
        't1',
        't2',
        't3',
        't4',
      ]).setGhostMode(true);

      expect(draft.members, ['t1', 't2', 't3']);
      expect(draft.ghosts, isEmpty);
      expect(draft.canAddGhostTeam, isTrue);
      expect(draft.ofTeams, isTrue);
    });

    test('without real teams the wildcard teams do not make a group', () {
      final draft = const DraftGroup(ofTeams: true)
          .setGhostMode(true)
          .addGhostTeam(['p1', 'p2'])
          .addGhostTeam(['p3', 'p4'])
          .addGhostTeam(['p5', 'p6']);
      expect(draft.isComplete, isFalse);
      expect(draft.canAddGhostTeam, isFalse);
    });
  });

  test(
    'in ghost mode up to three already grouped join as ghosts, with one real',
    () {
      var draft = const DraftGroup().setGhostMode(true);
      draft = pick(draft, ['x', 'y', 'z'], grouped: {'x', 'y', 'z'});

      expect(draft.ghosts, ['x', 'y', 'z']);
      expect(draft.isComplete, isFalse);
      expect(draft.stateOf('w', grouped: true), PickState.unavailable);

      draft = pick(draft, ['a']);
      expect(draft.members, ['a']);
      expect(draft.isComplete, isTrue);
    },
  );

  test('members someone else grouped leave the draft, the ghost stays', () {
    final draft = const DraftGroup()
        .setGhostMode(true)
        .toggle('a', grouped: false)
        .toggle('b', grouped: false)
        .toggle('c', grouped: false)
        .toggle('g', grouped: true);

    final left = draft.without({'b'});

    expect(left.members, ['a', 'c']);
    expect(left.ghosts, ['g']);
    expect(identical(draft.without({'x'}), draft), isTrue);
  });

  test('with 4 picked the ghost box cannot be ticked', () {
    var draft = const DraftGroup();
    for (final id in ['a', 'b', 'c']) {
      draft = draft.toggle(id, grouped: false);
    }
    expect(draft.canToggleGhost, isTrue);

    draft = draft.toggle('d', grouped: false);
    expect(draft.canToggleGhost, isFalse);
    expect(draft.setGhostMode(true).canToggleGhost, isTrue);
  });

  group('a size other than 4 (GR-5)', () {
    test('a group of 3 is complete with 3', () {
      final draft = pick(const DraftGroup(size: 3), ['a', 'b', 'c', 'd']);
      expect(draft.members, ['a', 'b', 'c']);
      expect(draft.isComplete, isTrue);
    });

    test(
      'in a group of 5 with wildcards, the 5th after 4 real is the wildcard',
      () {
        final draft = pick(const DraftGroup(size: 5).setGhostMode(true), [
          'a',
          'b',
          'c',
          'd',
          'e',
        ]);
        expect(draft.members, ['a', 'b', 'c', 'd']);
        expect(draft.ghosts, ['e']);
        expect(draft.isComplete, isTrue);
      },
    );

    test('it never shrinks below who is picked', () {
      final draft = pick(const DraftGroup(size: 5), ['a', 'b', 'c', 'd']);
      expect(draft.canResize(3), isFalse);
      expect(draft.withSize(3), same(draft));
      expect(draft.withSize(4).isComplete, isTrue);
    });

    test('a fresh draft opens with 4, within the category', () {
      expect(const DraftGroup().fitTo(3, 5).size, 4);
      expect(const DraftGroup().fitTo(5, 6).size, 5);
      expect(const DraftGroup().fitTo(2, 3).size, 3);
      expect(const DraftGroup(size: 3).fitTo(3, 5).size, 3);
      final four = pick(const DraftGroup(size: 5), ['a', 'b', 'c', 'd']);
      expect(four.fitTo(2, 3), same(four));
    });
  });
}
