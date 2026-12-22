import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:careerflow_mobile/features/auth/presentation/auth_cubit.dart';
import 'package:careerflow_mobile/features/auth/presentation/pages/login_page.dart';

class FakeAuthCubit extends Cubit<AuthState> implements AuthCubit {
  FakeAuthCubit() : super(const AuthState());

  @override
  Future<void> login({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> restoreSession() async {}

  @override
  Future<void> logout() async {}
}

void main() {
  testWidgets('CareerFlow AI login screen loads', (WidgetTester tester) async {
    final authCubit = FakeAuthCubit();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AuthCubit>.value(
          value: authCubit,
          child: const LoginPage(),
        ),
      ),
    );

    expect(find.text('careerflow.ai'), findsOneWidget);
    expect(find.text('Welcome back! Sign in to continue.'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text("Don't have an account? Create one"), findsOneWidget);

    await authCubit.close();
  });
}
