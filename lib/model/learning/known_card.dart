// A card the learner swiped right ("I know this").
class KnownCard {
  final String pointId;
  final String cardId;
  final DateTime knownAt;

  const KnownCard({
    required this.pointId,
    required this.cardId,
    required this.knownAt,
  });
}
