import 'package:dio_project/state/signup_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignUpNotifier extends Notifier<SignUpState> {
  @override
  SignUpState build() => const SignUpState();

  void updateName(String val) => state = state.copyWith(name: val);
  void updateEmail(String val) => state = state.copyWith(email: val);
  void updatePassword(String val) => state = state.copyWith(password: val);
  void updateConfirmPassword(String val) => state = state.copyWith(confirmPassword: val);

  void toggleTerms(bool? val) => state = state.copyWith(acceptedTerms: val ?? false);
  void toggleObscurePassword() => state = state.copyWith(obscurePassword: !state.obscurePassword);
  void toggleObscureConfirmPassword() => state = state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword);

  void setLoading(bool val) => state = state.copyWith(isLoading: val);
  void reset() => state = const SignUpState();
}

final signUpFormProvider = NotifierProvider.autoDispose<SignUpNotifier, SignUpState>(
  SignUpNotifier.new,
);