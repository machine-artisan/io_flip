// Entry point for the personal (machine-artisan) Firebase Hosting
// deployment, deployed to the `machine-artisan-io-flip` site under the
// reused `my-flutter-init` Firebase project - see
// pinball_flip_card_dice/llm-wiki/pages/runbook-firebase-hosting-deploy.md
// for the full runbook and known limitations.
//
// KNOWN LIMITATION: apiClient below still points at the original io-flip
// project's Cloud Run backend (`io-flip-api-...`), because this fork has
// not deployed its own copy of api/ anywhere. That backend's
// jwt_middleware strictly validates each request's Firebase ID token
// `aud` claim against its own configured project ID ('io-flip'), so
// every apiClient call made with a token minted by *this* deployment's
// `my-flutter-init` Firebase Auth will be rejected with 401 - card
// generation, deck creation, script fetching, and CPU/websocket
// matchmaking will not work. Anonymous sign-in and any direct Firestore
// reads/writes (ConfigRepository, MatchMakerRepository's scorecard
// lookups) DO work, since those talk to `my-flutter-init`'s own Auth/
// Firestore directly rather than through apiClient. Making the whole
// game loop work would require also deploying api/'s Dart Frog backend
// to a GCP project this account controls, which is out of scope for
// this pass.
import 'dart:async';

import 'package:api_client/api_client.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:config_repository/config_repository.dart';
import 'package:connection_repository/connection_repository.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:game_domain/game_domain.dart';
import 'package:game_script_machine/game_script_machine.dart';
import 'package:io_flip/app/app.dart';
import 'package:io_flip/bootstrap.dart';
import 'package:io_flip/firebase_options_personal.dart';
import 'package:io_flip/settings/persistence/persistence.dart';
import 'package:match_maker_repository/match_maker_repository.dart';

void main() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  unawaited(
    bootstrap(
      (firestore, firebaseAuth, appCheck) async {
        // App Check's reCAPTCHA v3 site key must be registered against
        // my-flutter-init in the Firebase Console (App Check section) for
        // this to produce a valid token - not something scriptable from
        // this sandbox (same class of manual step as verifying the
        // Anonymous sign-in provider, see the runbook). Guard both calls
        // so a missing/placeholder key degrades gracefully instead of
        // blocking runApp.
        try {
          await appCheck.activate(
            providerWeb: ReCaptchaV3Provider(
              const String.fromEnvironment('RECAPTCHA_KEY'),
            ),
          );
          await appCheck.setTokenAutoRefreshEnabled(true);
        } catch (_) {
          // Falls through with no App Check token below.
        }

        final authenticationRepository = AuthenticationRepository(
          firebaseAuth: firebaseAuth,
        );

        String? appCheckToken;
        try {
          appCheckToken = await appCheck.getToken();
        } catch (_) {
          appCheckToken = null;
        }

        final apiClient = ApiClient(
          baseUrl: 'https://io-flip-api-5eji7gzgvq-uc.a.run.app',
          idTokenStream: authenticationRepository.idToken,
          refreshIdToken: authenticationRepository.refreshIdToken,
          appCheckTokenStream: appCheck.onTokenChange,
          appCheckToken: appCheckToken,
        );

        await authenticationRepository.signInAnonymously();
        await authenticationRepository.idToken.first;

        // NOTE: this call is expected to fail (401) per the module doc
        // above - the original io-flip Cloud Run backend rejects ID
        // tokens minted by any other Firebase project. Fall back to the
        // bundled default script (the same one game_script_machine uses
        // "when none is found in the firebase") so the app still boots
        // instead of hanging on an uncaught exception before runApp.
        String currentScript;
        try {
          currentScript = await apiClient.scriptsResource.getCurrentScript();
        } catch (_) {
          currentScript = defaultGameLogic;
        }
        final gameScriptMachine = GameScriptMachine.initialize(currentScript);

        return App(
          settingsPersistence: LocalStorageSettingsPersistence(),
          apiClient: apiClient,
          matchMakerRepository: MatchMakerRepository(db: firestore),
          configRepository: ConfigRepository(db: firestore),
          connectionRepository: ConnectionRepository(apiClient: apiClient),
          matchSolver: MatchSolver(gameScriptMachine: gameScriptMachine),
          gameScriptMachine: gameScriptMachine,
          user: await authenticationRepository.user.first,
          isScriptsEnabled: false,
        );
      },
    ),
  );
}
