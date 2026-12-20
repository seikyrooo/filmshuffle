import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

/// Settings of the server, read from /config.json at start, so one build fits every deployment.
class AppConfig {
  const AppConfig({this.firebase, this.firebaseEmulator});

  factory AppConfig.fromJson(Map<String, dynamic> json) {
    String value(String key) => json[key] as String? ?? '';
    final apiKey = value('firebaseApiKey');
    final projectId = value('firebaseProjectId');
    final appId = value('firebaseAppId');
    final emulator = value('firebaseEmulator');
    return AppConfig(
      firebase: apiKey.isEmpty || projectId.isEmpty || appId.isEmpty
          ? null
          : FirebaseOptions(
              apiKey: apiKey,
              projectId: projectId,
              appId: appId,
              // The sender id is the second part of 1:<sender>:web:<app>.
              messagingSenderId: appId.split(':').elementAtOrNull(1) ?? '',
            ),
      firebaseEmulator: emulator.isEmpty ? null : emulator,
    );
  }

  /// Null when the server has no Firebase project. The app then runs without accounts.
  final FirebaseOptions? firebase;

  /// Host of a local Firebase emulator, for trying accounts without a real project.
  final String? firebaseEmulator;

  static Future<AppConfig> load(http.Client client) async {
    try {
      final response = await client.get(Uri.base.resolve('/config.json'));
      return AppConfig.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } on Exception {
      return const AppConfig();
    }
  }
}
