import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/auth/session_cubit.dart';

class LoginState extends Equatable {
  const LoginState({this.loading = false, this.error});

  final bool loading;
  final ApiException? error;

  @override
  List<Object?> get props => <Object?>[loading, error];
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._session) : super(const LoginState());

  final SessionCubit _session;

  Future<void> submit({required String email, required String password}) async {
    emit(const LoginState(loading: true));
    final error = await _session.signIn(email: email.trim(), password: password);
    if (isClosed) return;
    emit(LoginState(loading: false, error: error));
  }
}
