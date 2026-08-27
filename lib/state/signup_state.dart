class SignUpState {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;
  final bool acceptedTerms;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool isLoading;

  const SignUpState({
    this.name = '',
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.acceptedTerms = false,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.isLoading = false,
  });

  bool get isNameValid => name.trim().isNotEmpty;
  bool get isEmailValid => email.contains('@') && email.contains('.');
  bool get isPasswordValid => password.length >= 6;
  bool get doPasswordsMatch =>
      password == confirmPassword && password.isNotEmpty;


  bool get isFormValid =>
      isNameValid &&
      isEmailValid &&
      isPasswordValid &&
      doPasswordsMatch &&
      acceptedTerms;

  SignUpState copyWith({
    String? name,
    String? email,
    String? password,
    String? confirmPassword,
    bool? acceptedTerms,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    bool? isLoading,
  }) {
    return SignUpState(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword: obscureConfirmPassword ?? this.obscureConfirmPassword,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
