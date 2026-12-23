import '../failure.dart';

typedef Json = Map<String, dynamic>;

/// A missing or wrongly typed field becomes a [ServerFailure].
extension JsonReader on Json {
  T _read<T>(String key) {
    final value = this[key];
    if (value is T) return value;
    throw const ServerFailure();
  }

  Json object(String key) => _read<Json>(key);
  String string(String key) => _read<String>(key);
  double number(String key) => _read<num>(key).toDouble();

  DateTime date(String key) =>
      DateTime.tryParse(string(key))?.toLocal() ??
      (throw const ServerFailure());

  /// Strict, so an unknown state never silently looks safe.
  T choice<T extends Enum>(String key, List<T> values) =>
      values.asNameMap()[string(key)] ?? (throw const ServerFailure());
}