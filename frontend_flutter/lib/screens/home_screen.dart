import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import '../services/soap_service.dart';
import 'auth_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> items = [];
  bool loading = true;
  String status = '', priority = '';

  Future<void> load() async {
    setState(() => loading = true);
    try {
      items = await ApiService.tasks(
        statut: status,
        priorite: priority,
      );
    } catch (e) {
      if (mounted) msg(e.toString());
    }
    if (mounted) setState(() => loading = false);
  }

  void msg(String s) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.replaceFirst('Exception: ', ''))),
    );
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  int get done => items.where((t) => t.statut == 'TERMINEE').length;

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove('token');
    await p.remove('name');
    ApiService.token = null;

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthScreen()),
      (_) => false,
    );
  }

  Future<void> editor([Task? task]) async {
    final title = TextEditingController(text: task?.titre ?? '');
    final desc = TextEditingController(text: task?.description ?? '');

    String p = task?.priorite ?? 'MOYENNE';
    DateTime date = DateTime.tryParse(task?.dateEcheance ?? '') ??
        DateTime.now().add(const Duration(days: 3));

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: Text(task == null ? 'Nouvelle tâche' : 'Modifier la tâche'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: title,
                    decoration: const InputDecoration(labelText: 'Titre'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: desc,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: p,
                    decoration: const InputDecoration(labelText: 'Priorité'),
                    items: const [
                      DropdownMenuItem(value: 'HAUTE', child: Text('Haute')),
                      DropdownMenuItem(
                          value: 'MOYENNE', child: Text('Moyenne')),
                      DropdownMenuItem(value: 'BASSE', child: Text('Basse')),
                    ],
                    onChanged: (v) => setD(() => p = v ?? 'MOYENNE'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Date d’échéance'),
                    subtitle: Text(
                      '${date.day.toString().padLeft(2, '0')}/'
                      '${date.month.toString().padLeft(2, '0')}/'
                      '${date.year}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: date,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (d != null) setD(() => date = d);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (title.text.trim().isEmpty) {
                  msg('Le titre est obligatoire');
                  return;
                }

                try {
                  await ApiService.saveTask({
                    'titre': title.text.trim(),
                    'description': desc.text.trim(),
                    'priorite': p,
                    'dateEcheance': '${date.year.toString().padLeft(4, '0')}-'
                        '${date.month.toString().padLeft(2, '0')}-'
                        '${date.day.toString().padLeft(2, '0')}',
                  }, id: task?.id);

                  if (ctx.mounted) Navigator.pop(ctx);
                  await load();
                } catch (e) {
                  msg(e.toString());
                }
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    title.dispose();
    desc.dispose();
  }

  Color priorityColor(String p) => p == 'HAUTE'
      ? const Color(0xFFC66B83)
      : p == 'MOYENNE'
          ? const Color(0xFFB58B48)
          : const Color(0xFF659487);

  Future<void> urgency(Task t) async {
    try {
      final result = await SoapService.urgence(
        t.priorite,
        t.dateEcheance,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Analyse SOAP · Niveau d’urgence'),
          content: Text(result),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        ),
      );
    } catch (e) {
      msg('Service SOAP : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'TaskFlow',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF514568),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editor(),
        backgroundColor: const Color(0xFF8B78B8),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tâche'),
      ),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
          children: [
            Text(
              'Bonjour ${ApiService.userName} 👋',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                color: Color(0xFF514568),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Voici ton espace de productivité.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _stat('Total', items.length, Icons.checklist_rounded,
                    const Color(0xFFEDE8F7)),
                const SizedBox(width: 10),
                _stat(
                    'Terminées', done, Icons.task_alt, const Color(0xFFE6F1EC)),
                const SizedBox(width: 10),
                _stat('À faire', items.length - done, Icons.schedule_rounded,
                    const Color(0xFFF8E9EE)),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Mes tâches',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF514568),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _filter(
                    'Tous', status == '', () => setState(() => status = '')),
                _filter('En attente', status == 'EN_ATTENTE',
                    () => setState(() => status = 'EN_ATTENTE')),
                _filter('Terminées', status == 'TERMINEE',
                    () => setState(() => status = 'TERMINEE')),
              ],
            ),
            const SizedBox(height: 9),
            DropdownButtonFormField<String>(
              value: priority.isEmpty ? null : priority,
              decoration:
                  const InputDecoration(labelText: 'Filtrer par priorité'),
              items: const [
                DropdownMenuItem(value: 'HAUTE', child: Text('Haute')),
                DropdownMenuItem(value: 'MOYENNE', child: Text('Moyenne')),
                DropdownMenuItem(value: 'BASSE', child: Text('Basse')),
              ],
              onChanged: (v) {
                setState(() => priority = v ?? '');
                load();
              },
            ),
            const SizedBox(height: 15),
            if (loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (items.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.event_note_rounded,
                      size: 42,
                      color: Color(0xFFB7A9CE),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Aucune tâche pour le moment',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Ajoute ta première tâche avec le bouton +',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              )
            else
              ...items.map((t) => Card(
                    margin: const EdgeInsets.only(bottom: 11),
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  t.titre,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    decoration: t.statut == 'TERMINEE'
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) async {
                                  if (v == 'edit') {
                                    editor(t);
                                  }
                                  if (v == 'delete') {
                                    try {
                                      await ApiService.delete(t.id);
                                      await load();
                                    } catch (e) {
                                      msg(e.toString());
                                    }
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Modifier'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Supprimer'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (t.description.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 3, bottom: 8),
                              child: Text(
                                t.description,
                                style: const TextStyle(color: Colors.black54),
                              ),
                            ),
                          Row(
                            children: [
                              _pill(t.priorite, priorityColor(t.priorite)),
                              const SizedBox(width: 7),
                              _pill(
                                t.statut == 'TERMINEE'
                                    ? 'Terminée'
                                    : 'En attente',
                                t.statut == 'TERMINEE'
                                    ? const Color(0xFF659487)
                                    : const Color(0xFF8B78B8),
                              ),
                              const Spacer(),
                              Text(
                                t.dateEcheance,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () => urgency(t),
                                icon: const Icon(
                                  Icons.auto_awesome,
                                  size: 17,
                                ),
                                label: const Text('Analyser urgence'),
                              ),
                              const Spacer(),
                              if (t.statut != 'TERMINEE')
                                TextButton.icon(
                                  onPressed: () async {
                                    try {
                                      await ApiService.complete(t.id);
                                      await load();
                                    } catch (e) {
                                      msg(e.toString());
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.check_circle_outline,
                                    size: 17,
                                  ),
                                  label: const Text('Terminer'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, int n, IconData icon, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF65577C)),
            const SizedBox(height: 9),
            Text(
              '$n',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filter(String s, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(s),
      selected: selected,
      onSelected: (_) {
        onTap();
        load();
      },
      selectedColor: const Color(0xFFEDE8F7),
    );
  }

  Widget _pill(String s, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        s,
        style: TextStyle(
          color: c,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
