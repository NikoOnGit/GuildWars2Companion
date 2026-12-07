import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guildwars2_companion/features/build/models/build.dart';
import 'package:guildwars2_companion/features/build/models/skill_trait.dart';
import 'package:guildwars2_companion/features/build/models/specialization.dart';
import 'package:guildwars2_companion/features/build/repositories/build.dart';
import 'package:guildwars2_companion/features/build/services/build.dart';

class _BuildService extends BuildService {
  _BuildService(Dio dio) : super(dio: dio);
  List<int> requestedSkills = [];
  List<int> requestedTraits = [];
  int specializationRequests = 0;
  bool omitSkills = false;
  bool omitTraits = false;
  bool omitSpecializations = false;
  List<Build> storedBuilds = [];

  @override
  Future<List<Build>> getBuildStorage() async => storedBuilds;

  @override
  Future<List<Specialization>> getSpecializations() async {
    specializationRequests++;
    if (omitSpecializations) return [];
    return [
      Specialization(
        id: 1,
        name: 'Test specialization',
        profession: 'Guardian',
        elite: false,
        minorTraits: [10, 11, 12],
        majorTraits: [20, 21, 22, 23, 24, 25, 26, 27, 28],
        icon: '',
        background: '',
      ),
    ];
  }

  @override
  Future<List<SkillTrait>> getSkills(List<int> ids) async {
    requestedSkills = ids;
    return omitSkills
        ? []
        : ids.map((id) => SkillTrait(id: id, name: 'Skill $id')).toList();
  }

  @override
  Future<List<SkillTrait>> getTraits(List<int> ids) async {
    requestedTraits = ids;
    return omitTraits
        ? []
        : ids.map((id) => SkillTrait(id: id, name: 'Trait $id')).toList();
  }
}

Build partialBuild() => Build.fromJson({
  'name': 'Partial',
  'profession': 'Guardian',
  'specializations': [
    {
      'id': null,
      'traits': [null, null, null],
    },
    {
      'id': 1,
      'traits': [20, null, 26],
    },
  ],
  'skills': {
    'heal': null,
    'utilities': [null, 2, null],
    'elite': 3,
  },
});

void main() {
  test('partial selections preserve null slot positions in JSON', () {
    final build = partialBuild();
    final copy = Build.fromJson(build.toJson());
    expect(copy.specializations!.first.id, isNull);
    expect(copy.specializations!.last.traits, [20, null, 26]);
    expect(copy.skills!.heal, isNull);
    expect(copy.skills!.utilities, [null, 2, null]);
    expect(copy.skills!.elite, 3);
  });

  test(
    'hydration requests only selected IDs and keeps slot positions',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _BuildService(dio);
      final build = partialBuild();
      await BuildRepository(
        buildService: service,
      ).fillBuildInformation([build]);
      expect(service.requestedSkills, [3, 2]);
      expect(service.requestedTraits.length, 12);
      expect(build.specializations!.first.specializationDetails, isNull);
      expect(build.specializations!.last.specializationDetails?.id, 1);
      expect(build.skills!.healDetails, isNull);
      expect(build.skills!.utilityDetails.map((skill) => skill?.id), [
        null,
        2,
        null,
      ]);
      expect(build.skills!.eliteDetails?.id, 3);
    },
  );

  test(
    'build storage hydrates selected entries and skips empty storage',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _BuildService(dio);
      final repository = BuildRepository(buildService: service);
      expect(await repository.getBuildStorage(), isEmpty);
      expect(service.specializationRequests, 0);

      service.storedBuilds = [partialBuild()];
      final builds = await repository.getBuildStorage();
      expect(builds.single.skills!.utilityDetails[1]?.id, 2);
      expect(builds.single.specializations!.last.specializationDetails?.id, 1);
    },
  );

  test('missing selected specialization or trait fails explicitly', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _BuildService(dio);
    final repository = BuildRepository(buildService: service);
    service.omitSpecializations = true;
    await expectLater(
      repository.fillBuildInformation([partialBuild()]),
      throwsStateError,
    );
    service.omitSpecializations = false;
    service.omitTraits = true;
    final build = partialBuild();
    await expectLater(
      repository.fillBuildInformation([build]),
      throwsStateError,
    );
    expect(build.specializations!.last.specializationDetails, isNull);
  });

  test('selected traits must belong to their specialization', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final build = partialBuild();
    build.specializations!.last.traits[0] = 999;
    await expectLater(
      BuildRepository(buildService: _BuildService(dio)).fillBuildInformation([
        build,
      ]),
      throwsStateError,
    );
  });

  test(
    'empty builds do not fetch reference data and missing IDs fail',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _BuildService(dio);
      final repository = BuildRepository(buildService: service);
      await repository.fillBuildInformation([]);
      final empty = Build.fromJson({
        'name': 'Empty',
        'profession': 'Guardian',
        'specializations': [
          {
            'id': null,
            'traits': [null, null, null],
          },
        ],
        'skills': {
          'heal': null,
          'utilities': [null],
          'elite': null,
        },
      });
      await repository.fillBuildInformation([empty]);
      expect(service.specializationRequests, 0);
      expect(service.requestedSkills, isEmpty);
      expect(service.requestedTraits, isEmpty);

      service.omitSkills = true;
      await expectLater(
        repository.fillBuildInformation([partialBuild()]),
        throwsStateError,
      );
    },
  );
}
