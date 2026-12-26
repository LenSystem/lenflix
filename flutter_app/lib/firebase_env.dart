import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Valores públicos de Firebase entregados con --dart-define al compilar.
FirebaseOptions? firebaseOptionsFromEnvironment() {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
  const webId = String.fromEnvironment('FIREBASE_WEB_APP_ID');
  const androidId = String.fromEnvironment('FIREBASE_ANDROID_APP_ID');
  const iosId = String.fromEnvironment('FIREBASE_IOS_APP_ID');
  final appId = kIsWeb
      ? webId
      : defaultTargetPlatform == TargetPlatform.iOS
          ? iosId
          : androidId;
  if (apiKey.isEmpty || projectId.isEmpty || appId.isEmpty) return null;
  return FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: sender,
    projectId: projectId,
    authDomain: '$projectId.firebaseapp.com',
  );
}
