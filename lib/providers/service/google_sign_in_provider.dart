import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mama_story_flutter/core/constants/environtments.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'google_sign_in_provider.g.dart';

@Riverpod(keepAlive: true)
GoogleSignIn googleSignIn(Ref ref) {
  // Use web client ID for web platform, null for mobile (uses google-services.json)
  final clientId = kIsWeb ? Env.googleWebClientId : null;

  final googleSignIn = GoogleSignIn(
    clientId: clientId,
    serverClientId: kIsWeb ? null : Env.googleServerClientId,
    // scopes: ['email', 'profile'], // Remove explicit scopes to prefer ID Token flow on web
  );

  return googleSignIn;
}
