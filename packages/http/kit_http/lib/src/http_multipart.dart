/// A `multipart/form-data` body.
class HttpMultipart {
  /// Creates a body of [fields] and [files]; a field name may repeat.
  const HttpMultipart({this.fields = const [], this.files = const []});

  /// The text fields, in order.
  final List<MapEntry<String, String>> fields;

  /// The files, in order.
  final List<HttpFile> files;
}

/// One file in an [HttpMultipart], sent under [field].
sealed class HttpFile {
  const HttpFile(this.field, {this.filename});

  /// The form field the backend reads the file from.
  final String field;

  /// The file name sent with the file.
  final String? filename;
}

/// A file already in memory; works on every platform, web included.
final class HttpBytesFile extends HttpFile {
  /// Creates a file of [bytes] under [field].
  const HttpBytesFile(super.field, this.bytes, {super.filename});

  /// The file content.
  final List<int> bytes;
}

/// A file read from disk when the request is sent; not available on web.
final class HttpPathFile extends HttpFile {
  /// Creates a file read from [path] under [field].
  const HttpPathFile(super.field, this.path, {super.filename});

  /// The file system path.
  final String path;
}
