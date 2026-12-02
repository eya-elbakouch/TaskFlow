class Task {
  final String id, titre, description, priorite, statut, dateEcheance;
  Task({required this.id, required this.titre, required this.description, required this.priorite,
    required this.statut, required this.dateEcheance});
  factory Task.fromJson(Map<String, dynamic> j) => Task(
    id: j['id'] ?? '', titre: j['titre'] ?? '', description: j['description'] ?? '',
    priorite: j['priorite'] ?? 'MOYENNE', statut: j['statut'] ?? 'EN_ATTENTE',
    dateEcheance: (j['dateEcheance'] ?? '').toString().split('T').first);
  Map<String,dynamic> toJson() => {'titre':titre,'description':description,'priorite':priorite,'dateEcheance':dateEcheance};
}
