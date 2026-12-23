import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/util/result.dart';
import '../data/auth/auth_user.dart';
import 'auth_providers.dart';

class SessionNotifier extends Notifier<AuthSession?> {
  @override
  AuthSession? build() => null;

  void setSession(AuthSession session) => state = session;

  void updateUser(AuthUser user) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(user: user);
  }

  Future<void> restore() async {
    final result = await ref.read(authRepositoryProvider).restoreSession();
    if (result case Success(data: final session?)) state = session;
  }

  /// Called when the backend rejects the token.
  Future<void> expire() async {
    await ref.read(tokenStorageProvider).clear();
    state = null;
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = null;
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, AuthSession?>(
  SessionNotifier.new,
);
