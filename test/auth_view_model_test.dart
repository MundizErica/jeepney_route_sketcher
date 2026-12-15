import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeepney_route_sketcher/features/auth/model/auth_repository.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_providers.dart';
import 'package:jeepney_route_sketcher/features/auth/view_model/auth_view_model.dart';

void main() {
  late InMemoryAuthRepository repo;
  late ProviderContainer container;
  late AuthViewModel vm;

  setUp(() {
    repo = InMemoryAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    vm = container.read(authViewModelProvider.notifier);
  });

  String? error() => container.read(authViewModelProvider).error;

  Future<bool> signUp({
    String name = 'Erica Mae',
    String email = 'erica@example.com',
    String password = 'abcd1234',
    String confirmation = 'abcd1234',
  }) =>
      vm.signUp(
        name: name,
        email: email,
        password: password,
        confirmation: confirmation,
      );

  test('sign up creates the account and signs the user in', () async {
    expect(await signUp(), isTrue);
    expect(repo.currentUser?.email, 'erica@example.com');
    expect(repo.currentUser?.shownName, 'Erica Mae');
    expect(error(), isNull);
  });

  test('sign up rejects a weak password and a wrong confirmation', () async {
    expect(await signUp(password: 'abc', confirmation: 'abc'), isFalse);
    expect(error(), isNotNull);
    expect(await signUp(confirmation: 'different1'), isFalse);
    expect(error(), 'The passwords do not match.');
  });

  test('sign up with a used email shows a clear message', () async {
    await signUp();
    await vm.logOut();
    expect(await signUp(), isFalse);
    expect(error(), contains('already exists'));
  });

  test('log in works with the right password only', () async {
    await signUp();
    await vm.logOut();
    expect(repo.currentUser, isNull);

    expect(await vm.logIn(email: 'erica@example.com', password: 'wrong'),
        isFalse);
    expect(error(), 'Wrong email or password.');

    expect(await vm.logIn(email: 'ERICA@example.com', password: 'abcd1234'),
        isTrue);
    expect(repo.currentUser, isNotNull);
  });

  test('log in checks that the email looks right', () async {
    expect(await vm.logIn(email: 'abc', password: 'x'), isFalse);
    expect(error(), isNotNull);
  });

  test('password reset checks the email', () async {
    expect(await vm.sendPasswordReset(''), isFalse);
    expect(await vm.sendPasswordReset('erica@example.com'), isTrue);
  });

  test('log out clears the user', () async {
    await signUp();
    await vm.logOut();
    expect(repo.currentUser, isNull);
  });
}
