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
  final missingTraitIds = <int>{};
  bool omitSpecializations = false;
  bool useRealSpecializations = false;
  Object? specializationFailure;
  List<Build> storedBuilds = [];

  @override
  Future<List<Build>> getBuildStorage() async => storedBuilds;

  @override
  Future<List<Specialization>> getSpecializations() async {
    specializationRequests++;
    final failure = specializationFailure;
    if (failure != null) throw failure;
    if (useRealSpecializations) return super.getSpecializations();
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
        : ids
              .where((id) => !missingTraitIds.contains(id))
              .map((id) => SkillTrait(id: id, name: 'Trait $id'))
              .toList();
  }

  @override
  Future<List<SkillTrait>> getAvailableSkills(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) => getSkills(ids);

  @override
  Future<List<SkillTrait>> getAvailableTraits(
    List<int> ids, {
    required void Function(Object, StackTrace) onFailure,
  }) => getTraits(ids);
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
  test(
    'character builds retain available skills and recover missing metadata',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _BuildService(dio)..omitTraits = true;
      final repository = BuildRepository(buildService: service);
      final build = partialBuild();
      await repository.fillAvailableBuildInformation([build]);
      expect(build.metadataIncomplete, isTrue);
      expect(build.skills!.eliteDetails?.id, 3);
      expect(build.specializations!.last.specializationDetails?.id, 1);
      expect(
        build
            .specializations!
            .last
            .specializationDetails!
            .minorTraitDetails
            .first,
        isNull,
      );
      service.omitTraits = false;
      service.missingTraitIds.add(10);
      service.omitSkills = true;
      await repository.fillAvailableBuildInformation([build]);
      expect(build.metadataIncomplete, isTrue);
      expect(build.skills!.eliteDetails, isNull);
      expect(build.specializations!.last.specializationDetails?.id, 1);
      expect(
        build.specializations!.last.specializationDetails!.minorTraitDetails[0],
        isNull,
      );
      expect(
        build
            .specializations!
            .last
            .specializationDetails!
            .minorTraitDetails[1]
            ?.id,
        11,
      );
      service.omitSkills = false;
      service.missingTraitIds.clear();
      await repository.fillAvailableBuildInformation([build]);
      expect(build.metadataIncomplete, isFalse);
      expect(build.skills!.eliteDetails?.id, 3);
    },
  );

  test(
    'character build metadata does not hide cancellation or database errors',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _BuildService(dio);
      final repository = BuildRepository(buildService: service);
      for (final error in [
        DioException(
          requestOptions: RequestOptions(path: '/specializations'),
          type: DioExceptionType.cancel,
        ),
        StateError('database failure'),
      ]) {
        service.specializationFailure = error;
        await expectLater(
          repository.fillAvailableBuildInformation([partialBuild()]),
          throwsA(same(error)),
        );
      }
    },
  );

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

  test('build storage preserves builds and retries missing metadata', () async {
    final dio = Dio();
    addTearDown(dio.close);
    final service = _BuildService(dio)
      ..storedBuilds = [partialBuild()]
      ..omitSpecializations = true;
    final repository = BuildRepository(buildService: service);
    final incomplete = await repository.getBuildStorage();
    expect(incomplete.single.name, 'Partial');
    expect(incomplete.single.metadataIncomplete, isTrue);
    service.omitSpecializations = false;
    final recovered = await repository.getBuildStorage();
    expect(recovered.single.metadataIncomplete, isFalse);
    expect(recovered.single.specializations!.last.specializationDetails!.id, 1);
    expect(service.specializationRequests, 2);
  });

  test(
    'build storage invalidates an incomplete specialization catalog',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      var requests = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests++;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: [
                  {
                    'id': requests == 1 ? 2 : 1,
                    'name': 'Specialization',
                    'profession': 'Guardian',
                    'elite': false,
                    'minor_traits': [10, 11, 12],
                    'major_traits': [20, 21, 22, 23, 24, 25, 26, 27, 28],
                    'icon': '',
                    'background': '',
                  },
                ],
              ),
            );
          },
        ),
      );
      final service = _BuildService(dio)
        ..useRealSpecializations = true
        ..storedBuilds = [partialBuild()];
      final repository = BuildRepository(buildService: service);
      expect(
        (await repository.getBuildStorage()).single.metadataIncomplete,
        isTrue,
      );
      expect(
        (await repository.getBuildStorage()).single.metadataIncomplete,
        isFalse,
      );
      expect(requests, 2);
    },
  );

  test(
    'build storage propagates cancellations and unexpected failures',
    () async {
      final dio = Dio();
      addTearDown(dio.close);
      final service = _BuildService(dio)..storedBuilds = [partialBuild()];
      final repository = BuildRepository(buildService: service);
      for (final type in [DioExceptionType.cancel, DioExceptionType.unknown]) {
        service.specializationFailure = DioException(
          requestOptions: RequestOptions(path: '/specializations'),
          type: type,
        );
        await expectLater(
          repository.getBuildStorage(),
          throwsA(isA<DioException>()),
        );
      }
      service.specializationFailure = StateError('database failure');
      await expectLater(repository.getBuildStorage(), throwsStateError);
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
      BuildRepository(
        buildService: _BuildService(dio),
      ).fillBuildInformation([build]),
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
