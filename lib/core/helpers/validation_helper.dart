enum Validation {
  /// Email Validation as per RFC2822 standards. and not empty
  email,

  /// validates URLs that optionally start with http/https/ftp and not empty
  url,

  /// allows all input except an empty string
  realNumber,

  /// allows all input except an empty string
  money,

  /// allows all input except an empty string
  notEmpty,
  custom;

  const Validation();

  /// returns true when [t] is valid else returns false.
  static bool checkUrl(String? t) =>
      t != null && RegExp(_urlValidationPattern).hasMatch(t);

  /// returns true when [t] is valid else returns false.
  static bool checkRealNumber(String? t) =>
      t != null && RegExp(_realNumberValidationPattern).hasMatch(t);

  /// returns true when [t] is valid else returns false.
  static bool checkEmail(String? t) =>
      t != null && RegExp(_emailValidationPattern).hasMatch(t);

  /// returns true when [t] is valid else returns false.
  static bool checkNotEmpty(String? t) =>
      t != null && t.replaceAll(' ', '').isNotEmpty;

  /// returns true when [t] is valid else returns false.
  static bool checkMinChars(String? t, int minNumberOfChars) =>
      t != null && t.replaceAll(' ', '').length > minNumberOfChars;

  /// returns true when [t] is valid else returns false.
  static bool checkMoney(String? t) =>
      t != null && RegExp(_moneyRealValidationPattern).hasMatch(t);

  /// returns [null] when valid else returns [message].
  static String? validateUrl(String? value, {String message = 'Invalid Url'}) =>
      checkUrl(value) ? null : message;

  /// returns [null] when valid else returns [message].
  static String? validateRealNumber(
    String? value, {
    String message = 'Invalid number',
  }) => checkRealNumber(value) ? null : message;

  /// returns [null] when valid else returns [message].
  static String? validateEmail(
    String? value, {
    String message = 'Invalid Email Address',
  }) => checkEmail(value) ? null : message;

  /// returns [null] when valid else returns [message].
  static String? validateNotEmpty(
    String? value, {
    String message = 'Can Not be Empty',
  }) => checkNotEmpty(value) ? null : message;

  /// returns [null] when valid else returns [message].
  static String? validateMinChars(
    String? value,
    int minNumberOfChars, {
    String? message,
  }) => checkMinChars(value, minNumberOfChars) ? null : message;

  /// returns [null] when valid else returns [message].
  static String? validateMoney(
    String? value, {
    String message = 'Invalid amount',
  }) => checkMoney(value) ? null : message;

  static const String _emailValidationPattern =
      r"[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)"
      r'*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?';

  static const String _moneyRealValidationPattern =
      r'^(0|[1-9]\d*)(\.\d{1,3})?$';

  static const String _urlValidationPattern =
      r'^((https?|ftp):\/\/)?(www\.)?([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}(\/[^\s?#]*)?(\?[^\s#]*)?(#[^\s]*)?$';

  static const String _realNumberValidationPattern = r'^\d+\.?\d*$';
}
