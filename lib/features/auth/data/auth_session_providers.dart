import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rxdart/rxdart.dart';

import '../domain/auth_session.dart';
import '../domain/auth_session_service.dart';
import 'auth_session_service_impl.dart';
import 'providers.dart';

final authProfileBusProvider = Provider<BehaviorSubject<AuthSession?>>((ref) {
  final subject = BehaviorSubject<AuthSession?>();
  ref.onDispose(subject.close);
  return subject;
});

final authProfileStreamProvider = Provider<Stream<AuthSession?>>((ref) {
  return ref.watch(authProfileBusProvider).stream.distinct();
});

final authSessionServiceProvider = Provider<AuthSessionService>((ref) {
  return AuthSessionServiceImpl(
    ref.watch(authRepositoryProvider),
    ref.watch(authProfileBusProvider),
  );
});

final authSessionProvider = StreamProvider<AuthSession?>((ref) {
  return ref.watch(authProfileStreamProvider);
});
