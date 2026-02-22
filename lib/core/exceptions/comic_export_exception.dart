class ComicExportException {
  final String message;

  ComicExportException(this.message);

  @override
  String toString() {
    return "ComicExportException: $message";
  }
}
