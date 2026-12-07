import 'package:bloc/bloc.dart';
import 'package:guildwars2_companion/features/changelog/models/changelog.dart';
import 'package:guildwars2_companion/features/changelog/repositories/changelog.dart';
import 'package:meta/meta.dart';

part 'changelog_event.dart';
part 'changelog_state.dart';

class ChangelogBloc extends Bloc<ChangelogEvent, ChangelogState> {
  final ChangelogRepository changelogRepository;

  ChangelogBloc({required this.changelogRepository})
    : super(
        ChangelogState(
          changelogs: changelogRepository.getChangelogData().changelog,
          allChanges: changelogRepository.getChangelogData().allChanges,
        ),
      ) {
    on<SetNewFeaturesSeenEvent>((event, emit) async {
      await changelogRepository.saveNewFeaturesSeen();
      emit(getChangelog());
    });
  }

  ChangelogState getChangelog() {
    final changelogData = changelogRepository.getChangelogData();

    return ChangelogState(
      changelogs: changelogData.changelog,
      allChanges: changelogData.allChanges,
    );
  }
}
