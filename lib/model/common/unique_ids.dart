// Throws on the first repeated id, e.g. what = 'card id'.
void requireUniqueIds(Iterable<String> ids, String what) {
  final seen = <String>{};
  for (final id in ids) {
    if (!seen.add(id)) throw ArgumentError('Duplicate $what $id');
  }
}
