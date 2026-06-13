/// Thrown when a storage key has no value.
class MissingElementException implements Exception {
  const MissingElementException(this.elementName);

  final String elementName;

  @override
  String toString() => 'The $elementName element is missing';
}
