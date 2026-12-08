import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:guildwars2_companion/features/changelog/bloc/changelog_bloc.dart';
import 'package:guildwars2_companion/features/changelog/repositories/changelog.dart';
import 'package:guildwars2_companion/core/widgets/simple_button.dart';

class ChangelogPopup extends StatefulWidget {
  @override
  _ChangelogPopupState createState() => _ChangelogPopupState();
}

class _ChangelogPopupState extends State<ChangelogPopup>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 250),
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(curve: Curves.easeInOutSine, parent: _controller),
    );

    super.initState();

    if (RepositoryProvider.of<ChangelogRepository>(context).anyNewChanges()) {
      Future.delayed(Duration(milliseconds: 250)).then((_) {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? child) {
        if (_animation.value == 0) {
          return Container();
        }

        return Opacity(
          opacity: _animation.value,
          child: _ChangelogLayout(
            onDismiss: () {
              BlocProvider.of<ChangelogBloc>(
                context,
              ).add(SetNewFeaturesSeenEvent());
              _controller.reverse();
            },
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _ChangelogLayout extends StatelessWidget {
  final VoidCallback onDismiss;

  _ChangelogLayout({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChangelogBloc, ChangelogState>(
      builder: (context, state) {
        return Container(
          color: Colors.black87,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            FaIcon(
                              FontAwesomeIcons.faceSmile,
                              size: 48,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "What's new",
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w500,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Here are the highlights of this update:',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ...state.allChanges.map(
                              (change) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    SizedBox(
                                      width: 20,
                                      child: FaIcon(
                                        FontAwesomeIcons.solidCircle,
                                        color: Colors.white,
                                        size: 6,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        change,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyLarge
                                            ?.copyWith(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  CompanionSimpleButton(text: 'Continue', onPressed: onDismiss),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
