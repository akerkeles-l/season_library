import 'package:autumn_pages/cubits/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthCubit (LW12)', () {
    test('starts as AuthInitial', () {
      expect(AuthCubit(loginDelay: Duration.zero).state, isA<AuthInitial>());
    });

    test('demo credentials: AuthLoading then AuthSuccess', () async {
      final cubit = AuthCubit(loginDelay: Duration.zero);
      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.login('student@narxoz.kz', '123456');
      await pumpEventQueue();

      expect(states.first, isA<AuthLoading>());
      final last = states.last as AuthSuccess;
      expect(last.email, 'student@narxoz.kz');
      expect(last.username, isNotEmpty);

      await subscription.cancel();
      await cubit.close();
    });

    test('wrong password gives AuthError', () async {
      final cubit = AuthCubit(loginDelay: Duration.zero);
      await cubit.login('student@narxoz.kz', 'wrong-password');
      expect(cubit.state, isA<AuthError>());
      await cubit.close();
    });

    test('invalid input gives AuthError without loading', () async {
      final cubit = AuthCubit(loginDelay: Duration.zero);
      final states = <AuthState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.login('not-an-email', '123456');
      await cubit.login('student@narxoz.kz', '123');
      await pumpEventQueue();

      expect(states.every((s) => s is AuthError), isTrue);
      expect(states.length, 2);

      await subscription.cancel();
      await cubit.close();
    });

    test('logout returns to AuthInitial', () async {
      final cubit = AuthCubit(loginDelay: Duration.zero);
      await cubit.login('student@narxoz.kz', '123456');
      cubit.logout();
      expect(cubit.state, isA<AuthInitial>());
      await cubit.close();
    });
  });
}
