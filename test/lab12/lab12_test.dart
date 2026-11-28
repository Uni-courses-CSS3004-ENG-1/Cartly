import 'package:cartly/labs/lab12/auth/auth_cubit.dart';
import 'package:cartly/labs/lab12/auth/auth_state.dart';
import 'package:cartly/labs/lab12/cart/cart_bloc.dart';
import 'package:cartly/labs/lab12/cart/cart_event.dart';
import 'package:cartly/main.dart';
import 'package:cartly/services/storage_service.dart';
import 'package:cartly/shop/data/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

void main() {
  group('AuthCubit', () {
    test('starts in AuthInitial', () {
      expect(AuthCubit().state, const AuthInitial());
    });

    test('correct login emits Loading then Success', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      final states = cubit.stream.take(2).toList();
      await cubit.login('student@narxoz.kz', '123456');

      expect(await states, [
        const AuthLoading(),
        const AuthSuccess(username: 'student', email: 'student@narxoz.kz'),
      ]);
    });

    test('wrong password emits Loading then Error', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      final states = cubit.stream.take(2).toList();
      await cubit.login('student@narxoz.kz', 'nope');

      expect(await states, [
        const AuthLoading(),
        const AuthError('Wrong email or password'),
      ]);
    });

    test('empty fields give an error', () async {
      final cubit = AuthCubit(delay: Duration.zero);
      await cubit.login('', '');
      expect(cubit.state, isA<AuthError>());
    });

    test('Equatable: same data means equal states', () {
      expect(const AuthError('x'), const AuthError('x'));
      expect(const AuthError('x'), isNot(const AuthError('y')));
    });
  });

  group('CartBloc', () {
    final phone = catalog[0];
    final laptop = catalog[1];

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('add, add same, remove and clear', () async {
      final bloc = CartBloc();

      bloc.add(AddProductEvent(phone));
      bloc.add(AddProductEvent(phone));
      bloc.add(AddProductEvent(laptop));
      await settle();
      expect(bloc.state.count, 3);
      expect(bloc.state.items, hasLength(2));
      expect(
        bloc.state.totalPrice,
        closeTo(phone.price * 2 + laptop.price, 0.001),
      );

      bloc.add(RemoveProductEvent(phone.id));
      await settle();
      expect(bloc.state.count, 1);
      expect(bloc.state.totalPrice, closeTo(laptop.price, 0.001));

      bloc.add(const ClearCartEvent());
      await settle();
      expect(bloc.state.items, isEmpty);
      expect(bloc.state.totalPrice, 0);
    });
  });

  testWidgets('login, add to cart, badge updates, remove from cart', (
    tester,
  ) async {
    usePhoneScreen(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(VaultApp(storage: await StorageService.init()));
    await openLab(tester, 'lab12Tile');

    await tester.enterText(
      find.byKey(const Key('lab12Email')),
      'student@narxoz.kz',
    );
    await tester.enterText(find.byKey(const Key('lab12Password')), 'wrong');
    await tester.tap(find.byKey(const Key('lab12LoginButton')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Wrong email or password'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('lab12Password')), '123456');
    await tester.tap(find.byKey(const Key('lab12LoginButton')));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Catalog'), findsOneWidget);

    final phone = catalog.first;
    await tester.tap(find.byKey(Key('add_${phone.id}')));
    await tester.tap(find.byKey(Key('add_${phone.id}')));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lab12CartButton')));
    await tester.pumpAndSettle();
    expect(find.text(phone.title), findsOneWidget);

    await tester.tap(find.byKey(Key('remove_${phone.id}')));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
