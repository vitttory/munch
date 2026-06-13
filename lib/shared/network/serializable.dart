import 'constants.dart';

/// Defines a contract for a data object that can be serialized to JSON.
abstract class Serializable {
  /// Serialize the object to JSON.
  Json toJson();
}
