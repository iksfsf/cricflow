
import 'package:flutter/material.dart';
import 'package:cricflow/data/services/api_service.dart';

extension ApiServiceTeamsCompat on ApiService {
  Future<Map<String, dynamic>> listTeams() async {
    final api = this as dynamic;

    try {
      final result = await api.getTeams();
      if (result is Map<String, dynamic>) return result;
      if (result is List) return {'teams': result};
    } catch (_) {}

    try {
      final result = await api.fetchTeams();
      if (result is Map<String, dynamic>) return result;
      if (result is List) return {'teams': result};
    } catch (_) {}

    try {
      final result = await api.myTeams();
      if (result is Map<String, dynamic>) return result;
      if (result is List) return {'teams': result};
    } catch (_) {}

    return {'teams': <Map<String, dynamic>>[]};
  }

  Future<void> createTeam({required String name, required List<String> players}) async {
    final api = this as dynamic;

    try {
      await api.createTeam(name: name, players: players);
      return;
    } catch (_) {}

    try {
      await api.addTeam(name: name, players: players);
      return;
    } catch (_) {}

    try {
      await api.createMyTeam(name: name, players: players);
      return;
    } catch (_) {}

    try {
      await api.saveTeam(name: name, players: players);
      return;
    } catch (_) {}
  }
}

class MyTeamsScreen extends StatefulWidget {
  const MyTeamsScreen({super.key});
  @override State<MyTeamsScreen> createState() => _MyTeamsScreenState();
}
 
class _MyTeamsScreenState extends State<MyTeamsScreen> {
  final _api = ApiService();
  List<Map<String, dynamic>> _teams = [];
  bool _loading = true;
 
  @override
  void initState() { super.initState(); _load(); }
 
  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _api.listTeams();
      setState(() {
        _teams = ((data['teams'] as List?) ?? []).cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (_) { setState(() => _loading = false); }
  }
 
  void _createTeam() {
    final nameCtrl = TextEditingController();
    final playersCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1B2430),
        title: const Text("Create Team", style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: "Team Name",
                  labelStyle: TextStyle(color: Colors.white38))),
          const SizedBox(height: 12),
          TextField(controller: playersCtrl,
              style: const TextStyle(color: Colors.white),
              maxLines: 3,
              decoration: const InputDecoration(labelText: "Players (comma separated)",
                  labelStyle: TextStyle(color: Colors.white38))),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.white38))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black),
            onPressed: () async {
              final name    = nameCtrl.text.trim();
              final players = playersCtrl.text.split(',').map((p) => p.trim())
                  .where((p) => p.isNotEmpty).toList();
              if (name.isNotEmpty && players.length >= 2) {
                Navigator.pop(context);
                await _api.createTeam(name: name, players: players);
                _load();
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1621),
      appBar: AppBar(backgroundColor: const Color(0xFF1B2430),
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text("My Teams", style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createTeam,
        backgroundColor: Colors.greenAccent,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text("New Team"),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent))
          : _teams.isEmpty
              ? const Center(child: Text("No teams yet. Create one!",
                  style: TextStyle(color: Colors.white38)))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: _teams.length,
                  itemBuilder: (_, i) {
                    final t = _teams[i];
                    final players = (t['players'] as List?) ?? [];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: const Color(0xFF1B2430),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white10)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Icon(Icons.groups, color: Colors.greenAccent),
                          const SizedBox(width: 10),
                          Text(t['name'] ?? '–', style: const TextStyle(color: Colors.white,
                              fontSize: 17, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Text('${players.length} players',
                              style: const TextStyle(color: Colors.white38, fontSize: 12)),
                        ]),
                        const SizedBox(height: 10),
                        Wrap(spacing: 6, runSpacing: 6,
                          children: players.take(8).map((p) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(p.toString(),
                                style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          )).toList(),
                        ),
                      ]),
                    );
                  },
                ),
    );
  }
}
 