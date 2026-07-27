import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:api_client/api_client.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:config_repository/config_repository.dart';
import 'package:connection_repository/connection_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flame/cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_domain/game_domain.dart';
import 'package:game_script_machine/game_script_machine.dart';
import 'package:go_router/go_router.dart';
import 'package:io_flip/audio/audio_controller.dart';
import 'package:io_flip/l10n/l10n.dart';
import 'package:io_flip/settings/settings.dart';
import 'package:io_flip/style/snack_bar.dart';
import 'package:io_flip/terms_of_use/terms_of_use.dart';
import 'package:io_flip_ui/io_flip_ui.dart';
import 'package:match_maker_repository/match_maker_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

class _MockSettingsController extends Mock implements SettingsController {}

class _MockGameResource extends Mock implements GameResource {}

class _MockShareResource extends Mock implements ShareResource {}

class _MockPromptResource extends Mock implements PromptResource {}

class _MockScriptsResource extends Mock implements ScriptsResource {}

class _MockLeaderboardResource extends Mock implements LeaderboardResource {}

class _MockMatchMakerRepository extends Mock implements MatchMakerRepository {}

class _MockConfigRepository extends Mock implements ConfigRepository {}

class _MockConnectionRepository extends Mock implements ConnectionRepository {}

class _MockMatchSolver extends Mock implements MatchSolver {}

class _MockGameScriptMachine extends Mock implements GameScriptMachine {}

class _MockAudioController extends Mock implements AudioController {}

class _MockUser extends Mock implements User {}

class _MockUISoundAdapter extends Mock implements UISoundAdapter {}

class _MockGoRouter extends Mock implements GoRouter {}

class _MockImages extends Mock implements Images {}

class _MockTermsOfUseCubit extends MockCubit<bool> implements TermsOfUseCubit {}

UISoundAdapter _createUISoundAdapter() {
  final adapter = _MockUISoundAdapter();
  when(() => adapter.playButtonSound).thenReturn(() {});
  return adapter;
}

/// A [Images] mock whose `load` resolves to a real (blank) decoded image,
/// so widgets that build a Flame sprite animation widget (e.g. `ChargeBack`)
/// don't leave a dangling rejected future when no test-specific [Images] is
/// given.
Images _createMockImages() {
  final images = _MockImages();
  when(() => images.load(any())).thenAnswer((_) async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      Uint8List(4),
      1,
      1,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  });
  return images;
}

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    SettingsController? settingsController,
    GameResource? gameResource,
    ShareResource? shareResource,
    ScriptsResource? scriptsResource,
    PromptResource? promptResource,
    LeaderboardResource? leaderboardResource,
    MatchMakerRepository? matchMakerRepository,
    ConfigRepository? configRepository,
    AudioController? audioController,
    ConnectionRepository? connectionRepository,
    MatchSolver? matchSolver,
    GameScriptMachine? gameScriptMachine,
    UISoundAdapter? uiSoundAdapter,
    User? user,
    GoRouter? router,
    Images? images,
  }) {
    return pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(
            value: settingsController ?? _MockSettingsController(),
          ),
          Provider.value(
            value: gameResource ?? _MockGameResource(),
          ),
          Provider.value(
            value: shareResource ?? _MockShareResource(),
          ),
          Provider.value(
            value: scriptsResource ?? _MockScriptsResource(),
          ),
          Provider.value(
            value: promptResource ?? _MockPromptResource(),
          ),
          Provider.value(
            value: leaderboardResource ?? _MockLeaderboardResource(),
          ),
          Provider.value(
            value: matchMakerRepository ?? _MockMatchMakerRepository(),
          ),
          Provider.value(
            value: configRepository ?? _MockConfigRepository(),
          ),
          Provider.value(
            value: audioController ?? _MockAudioController(),
          ),
          Provider.value(
            value: connectionRepository ?? _MockConnectionRepository(),
          ),
          Provider.value(
            value: matchSolver ?? _MockMatchSolver(),
          ),
          Provider.value(
            value: uiSoundAdapter ?? _createUISoundAdapter(),
          ),
          Provider.value(
            value: gameScriptMachine ?? _MockGameScriptMachine(),
          ),
          Provider.value(
            value: user ?? _MockUser(),
          ),
          Provider.value(
            value: images ?? _createMockImages(),
          ),
        ],
        child: MockGoRouterProvider(
          goRouter: router ?? _MockGoRouter(),
          child: MaterialApp(
            scaffoldMessengerKey: scaffoldMessengerKey,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: widget,
          ),
        ),
      ),
    );
  }
}

extension PumpAppWithRouter on WidgetTester {
  Future<void> pumpAppWithRouter<T extends Bloc<Equatable, Equatable>>(
    GoRouter router, {
    SettingsController? settingsController,
    GameResource? gameResource,
    ShareResource? shareResource,
    ScriptsResource? scriptsResource,
    PromptResource? promptResource,
    LeaderboardResource? leaderboardResource,
    MatchMakerRepository? matchMakerRepository,
    ConfigRepository? configRepository,
    AudioController? audioController,
    ConnectionRepository? connectionRepository,
    MatchSolver? matchSolver,
    GameScriptMachine? gameScriptMachine,
    UISoundAdapter? uiSoundAdapter,
    User? user,
    Images? images,
    T? bloc,
    TermsOfUseCubit? termsOfUseCubit,
  }) {
    return pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(
            value: settingsController ?? _MockSettingsController(),
          ),
          Provider.value(
            value: gameResource ?? _MockGameResource(),
          ),
          Provider.value(
            value: shareResource ?? _MockShareResource(),
          ),
          Provider.value(
            value: scriptsResource ?? _MockScriptsResource(),
          ),
          Provider.value(
            value: promptResource ?? _MockPromptResource(),
          ),
          Provider.value(
            value: leaderboardResource ?? _MockLeaderboardResource(),
          ),
          Provider.value(
            value: matchMakerRepository ?? _MockMatchMakerRepository(),
          ),
          Provider.value(
            value: configRepository ?? _MockConfigRepository(),
          ),
          Provider.value(
            value: audioController ?? _MockAudioController(),
          ),
          Provider.value(
            value: connectionRepository ?? _MockConnectionRepository(),
          ),
          Provider.value(
            value: matchSolver ?? _MockMatchSolver(),
          ),
          Provider.value(
            value: uiSoundAdapter ?? _createUISoundAdapter(),
          ),
          Provider.value(
            value: gameScriptMachine ?? _MockGameScriptMachine(),
          ),
          Provider.value(
            value: user ?? _MockUser(),
          ),
          Provider.value(
            value: images ?? _createMockImages(),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            if (bloc != null) BlocProvider<T>.value(value: bloc),
            BlocProvider<TermsOfUseCubit>.value(
              value: termsOfUseCubit ?? _MockTermsOfUseCubit(),
            ),
          ],
          child: MaterialApp.router(
            scaffoldMessengerKey: scaffoldMessengerKey,
            routeInformationProvider: router.routeInformationProvider,
            routeInformationParser: router.routeInformationParser,
            routerDelegate: router.routerDelegate,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
  }
}
