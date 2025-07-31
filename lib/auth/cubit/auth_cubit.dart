// ignore_for_file: prefer_const_constructors

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:student_prtec/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  //! supabase instance client
  final SupabaseClient supabase = Supabase.instance.client;

  //! login Function
  Future login(final String email, final String password) async {
    emit(LoginLoading());
    try {
      await SupabaseConfig.supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      emit(LoginSuccess());
    } on AuthException catch (e) {
      emit(LoginFailure(e.message));
    } catch (e) {
      emit(LoginFailure(e.toString()));
    }
  }

  //! sign up Function
  Future signup(
    final String name,
    final String email,
    final String password,
  ) async {
    emit(SignUpLoading());
    try {
      await supabase.auth.signUp(email: email, password: password);
      addDataUser(name: name, email: email);
      emit(SignUpSuccess());
    } on AuthException catch (e) {
      emit(SignUpFailure(e.message));
    } catch (e) {
      emit(SignUpFailure(e.toString()));
    }
  }

  //! Add data for user
  Future addDataUser({required String name, required String email}) async {
    emit(AddDataUserLoading());
    try {
      await supabase.from('users').upsert({
        "user_id": supabase.auth.currentUser!.id,
        "name": name,
        "email": email,
      });
      emit(AddDataUserSuccess());
    } catch (e) {
      emit(AddDataUserFailure(e.toString()));
    }
  }
}
