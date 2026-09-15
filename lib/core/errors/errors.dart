enum FailureActions {
  display,
  workAround,
}

class Failure {
  final String message;
  final FailureActions failureAction;

  Failure({
    this.failureAction = FailureActions.display,
    required this.message,
  });
}