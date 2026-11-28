import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SignUpStep {
  name('Name'),
  email('Register'),
  password('Password'),
  username('Username');

  const SignUpStep(this.label);

  final String label;

  bool get isFirst => index == 0;
  bool get isLast => index == SignUpStep.values.length - 1;
  SignUpStep? get next => isLast ? null : SignUpStep.values[index + 1];
  SignUpStep? get previous => isFirst ? null : SignUpStep.values[index - 1];
}

@immutable
class SignUpFlowState {
  const SignUpFlowState({
    this.step = SignUpStep.name,
    this.isBack = false,
    this.isSubmitted = false,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.password = '',
    this.username = '',
  });

  final SignUpStep step;

  /// True when the last move was backwards (drives the slide direction).
  final bool isBack;

  /// True once the backend accepted the sign-up (verification email sent).
  final bool isSubmitted;

  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String username;

  String get fullName => '$firstName $lastName'.trim();

  SignUpFlowState copyWith({
    SignUpStep? step,
    bool? isBack,
    bool? isSubmitted,
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? username,
  }) {
    return SignUpFlowState(
      step: step ?? this.step,
      isBack: isBack ?? this.isBack,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      username: username ?? this.username,
    );
  }
}

class SignUpFlowController extends Notifier<SignUpFlowState> {
  @override
  SignUpFlowState build() => const SignUpFlowState();

  void saveName({required String firstName, required String lastName}) =>
      _saveAndAdvance(state.copyWith(firstName: firstName, lastName: lastName));

  void saveEmail(String email) => _saveAndAdvance(state.copyWith(email: email));

  void savePassword(String password) =>
      _saveAndAdvance(state.copyWith(password: password));

  /// Last step: stores the username without moving on; the step then submits.
  void saveUsername(String username) =>
      state = state.copyWith(username: username);

  /// Also drops the password from memory once it is no longer needed.
  void markSubmitted() =>
      state = state.copyWith(isSubmitted: true, password: '');

  void goBack() {
    final previous = state.step.previous;
    if (previous == null) return;
    state = state.copyWith(step: previous, isBack: true);
  }

  void _saveAndAdvance(SignUpFlowState draft) {
    state = draft.copyWith(step: draft.step.next ?? draft.step, isBack: false);
  }
}

final signUpFlowProvider =
    NotifierProvider.autoDispose<SignUpFlowController, SignUpFlowState>(
      SignUpFlowController.new,
    );
