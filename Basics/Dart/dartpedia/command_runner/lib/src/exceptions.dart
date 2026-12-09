class ArgumentException extends FormatException {
  /// the command that was parsed before discovering the error
  ///
  /// this will be empty if the error was on the root parser.
  final String? command;

  /// the name of the argument that was being parsed when the error was discovered.
  final String? argumentName;

  ArgumentException(
    super.message, [
    this.command,
    this.argumentName,
    super.source,
    super.offset,
  ]);

  @override
  String toString() {
    return 'ArgumentException: $message';
  }
}
