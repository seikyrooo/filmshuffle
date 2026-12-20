import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/auth_service.dart';
import '../services/firebase.dart';

final _firebaseProvider = FutureProvider((ref) => connectFirebase());

/// Null while Firebase is still loading, which no page waits for, and on a server without a Firebase project.
final authServiceProvider = Provider<AuthService?>(
  (ref) => ref.watch(_firebaseProvider).value,
);

final accountProvider = StreamProvider<Account?>(
  (ref) => ref.watch(authServiceProvider)?.changes ?? Stream.value(null),
);
