/// HTTP methods supported by the reusable network layer.
enum MyRequestMethod {
  /// `GET`
  get('GET', isIdempotent: true),

  /// `POST`
  post('POST', isIdempotent: false),

  /// `PUT`
  put('PUT', isIdempotent: true),

  /// `PATCH`
  patch('PATCH', isIdempotent: false),

  /// `DELETE`
  delete('DELETE', isIdempotent: true),

  /// `HEAD`
  head('HEAD', isIdempotent: true);

  const MyRequestMethod(this.value, {required this.isIdempotent});

  /// Canonical uppercase HTTP method name.
  final String value;

  /// Whether sending the request twice has the same effect as sending it
  /// once, which makes it safe to retry.
  final bool isIdempotent;
}
