import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models.dart';
import 'game_engine.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A192F), Color(0xFF112240)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('default_club.png', width: 110, height: 110),
                const SizedBox(height: 20),
                const Text(
                  'مدرب الكرة الذكي',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                const Text(
                  'نسخة الدوري المصري الممتاز (20 نادياً)',
                  style: TextStyle(fontSize: 16, color: Colors.amber),
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('بدء مسيرة تدريبية جديدة', style: TextStyle(fontSize: 18)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ClubSelectionScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ClubSelectionScreen extends StatelessWidget {
  const ClubSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('اختر ناديك في الدوري المصري')),
      body: ListView.builder(
        itemCount: gp.clubs.length,
        itemBuilder: (context, index) {
          final club = gp.clubs[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: club.color,
                child: Text(club.shortName, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              title: Text(club.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('الميزانية: ${(club.budget / 1000000).toStringAsFixed(1)} مليون | التقييم: ${club.reputation}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                gp.selectClub(club);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final club = gp.userClub!;

    final tabs = [
      _OverviewTab(club: club),
      const _SquadTab(),
      const _TacticsTab(),
      const _StandingsTab(),
      const _TransfersTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('${club.name} - الأسبوع ${gp.currentWeek}'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Text(
                '${(club.budget / 1000000).toStringAsFixed(1)}M \$',
                style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: tabs[_tabIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.amber,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'التشكيلة'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_soccer), label: 'التكتيك'),
          BottomNavigationBarItem(icon: Icon(Icons.leaderboard), label: 'الترتيب'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'الانتقالات'),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final Club club;
  const _OverviewTab({required this.club});

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final nextMatch = gp.fixtures.firstWhere(
      (f) => f.week == gp.currentWeek && (f.homeClubId == club.id || f.awayClubId == club.id),
      orElse: () => gp.fixtures.last,
    );
    final home = gp.clubs.firstWhere((c) => c.id == nextMatch.homeClubId);
    final away = gp.clubs.firstWhere((c) => c.id == nextMatch.awayClubId);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('المباراة القادمة (الجولة ${gp.currentWeek})', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text(home.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Text('VS', style: TextStyle(fontSize: 20, color: Colors.redAccent)),
                      Text(away.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    icon: const Icon(Icons.sports),
                    label: const Text('لعب مباراة الجولة'),
                    onPressed: () {
                      final res = gp.simulateWeek();
                      if (res.isNotEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.first)));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.stadium, color: Colors.amber),
              title: Text('الملعب: ${club.stadium}'),
              subtitle: Text('الخطة الحالية: ${gp.formation} | الأسلوب: ${gp.tacticStyle}'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SquadTab extends StatelessWidget {
  const _SquadTab();

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final squad = gp.getClubPlayers(gp.userClub!.id);

    return ListView.builder(
      itemCount: squad.length,
      itemBuilder: (context, index) {
        final p = squad[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: const AssetImage('default_player.png'),
            child: Align(
              alignment: Alignment.bottomRight,
              child: Container(
                padding: const EdgeInsets.all(2),
                color: Colors.black87,
                child: Text('${p.overall}', style: const TextStyle(fontSize: 10, color: Colors.amber)),
              ),
            ),
          ),
          title: Text(p.name),
          subtitle: Text('المركز: ${p.position} | العمر: ${p.age} سنة'),
          trailing: Text('${(p.value / 1000).toStringAsFixed(0)}K \$'),
        );
      },
    );
  }
}

class _TacticsTab extends StatelessWidget {
  const _TacticsTab();

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final formations = ['4-3-3', '4-2-3-1', '3-5-2', '4-4-2', '5-3-2'];
    final styles = ['دفاعي', 'متوازن', 'هجومي', 'ضغط عالي'];

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('اختر التشكيل:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: formations.map((f) {
              return ChoiceChip(
                label: Text(f),
                selected: gp.formation == f,
                onSelected: (_) => gp.updateTactics(f, gp.tacticStyle),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text('أسلوب اللعب:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: styles.map((s) {
              return ChoiceChip(
                label: Text(s),
                selected: gp.tacticStyle == s,
                onSelected: (_) => gp.updateTactics(gp.formation, s),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _StandingsTab extends StatelessWidget {
  const _StandingsTab();

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final table = gp.getStandings();

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: DataTable(
        columnSpacing: 14,
        columns: const [
          DataColumn(label: Text('#')),
          DataColumn(label: Text('النادي')),
          DataColumn(label: Text('لعب')),
          DataColumn(label: Text('فاز')),
          DataColumn(label: Text('تعادل')),
          DataColumn(label: Text('خسر')),
          DataColumn(label: Text('نقاط')),
        ],
        rows: List.generate(table.length, (i) {
          final c = table[i];
          final isUser = c.id == gp.userClub?.id;
          return DataRow(
            color: isUser ? WidgetStateProperty.all(Colors.amber.withOpacity(0.15)) : null,
            cells: [
              DataCell(Text('${i + 1}')),
              DataCell(Text(c.name, style: TextStyle(fontWeight: isUser ? FontWeight.bold : FontWeight.normal))),
              DataCell(Text('${c.played}')),
              DataCell(Text('${c.won}')),
              DataCell(Text('${c.drawn}')),
              DataCell(Text('${c.lost}')),
              DataCell(Text('${c.points}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber))),
            ],
          );
        }),
      ),
    );
  }
}

class _TransfersTab extends StatelessWidget {
  const _TransfersTab();

  @override
  Widget build(BuildContext context) {
    final gp = context.watch<GameProvider>();
    final market = gp.players.where((p) => p.clubId != gp.userClub!.id).take(40).toList();

    return ListView.builder(
      itemCount: market.length,
      itemBuilder: (context, index) {
        final p = market[index];
        final seller = gp.clubs.firstWhere((c) => c.id == p.clubId);
        return ListTile(
          title: Text('${p.name} (${p.position} - ${p.overall})'),
          subtitle: Text('النادي: ${seller.name} | السعر: ${(p.value / 1000000).toStringAsFixed(2)}M \$'),
          trailing: ElevatedButton(
            onPressed: () {
              final ok = gp.buyPlayer(p);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(ok ? 'تم التعاقد مع ${p.name} بنجاح!' : 'الميزانية غير كافية')),
              );
            },
            child: const Text('شراء'),
          ),
        );
      },
    );
  }
}
