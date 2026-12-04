import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models.dart';

class GameProvider extends ChangeNotifier {
  List<Club> clubs = [];
  List<Player> players = [];
  List<MatchFixture> fixtures = [];
  Club? userClub;
  int currentWeek = 1;
  String tacticStyle = 'متوازن';
  String formation = '4-3-3';
  bool isLoaded = false;

  Future<void> initDatabase() async {
    if (isLoaded) return;
    final clubsStr = await rootBundle.loadString('clubs.json');
    final playersStr = await rootBundle.loadString('players.json');

    final List<dynamic> cJson = json.decode(clubsStr);
    final List<dynamic> pJson = json.decode(playersStr);

    clubs = cJson.map((e) => Club.fromJson(e)).toList();
    players = pJson.map((e) => Player.fromJson(e)).toList();
    _generateSchedule();
    isLoaded = true;
    notifyListeners();
  }

  void selectClub(Club club) {
    userClub = club;
    notifyListeners();
  }

  void updateTactics(String newFormation, String newStyle) {
    formation = newFormation;
    tacticStyle = newStyle;
    notifyListeners();
  }

  List<Player> getClubPlayers(int clubId) {
    return players.where((p) => p.clubId == clubId).toList();
  }

  List<Club> getStandings() {
    final sorted = List<Club>.from(clubs);
    sorted.sort((a, b) {
      if (b.points != a.points) return b.points.compareTo(a.points);
      if (b.goalDifference != a.goalDifference) {
        return b.goalDifference.compareTo(a.goalDifference);
      }
      return b.goalsFor.compareTo(a.goalsFor);
    });
    return sorted;
  }

  void _generateSchedule() {
    fixtures.clear();
    final ids = clubs.map((c) => c.id).toList();
    int n = ids.length;
    List<int> list = List.from(ids);

    for (int round = 0; round < n - 1; round++) {
      for (int i = 0; i < n ~/ 2; i++) {
        int home = list[i];
        int away = list[n - 1 - i];
        fixtures.add(MatchFixture(week: round + 1, homeClubId: home, awayClubId: away));
        fixtures.add(MatchFixture(week: round + n, homeClubId: away, awayClubId: home));
      }
      int last = list.removeLast();
      list.insert(1, last);
    }
  }

  List<String> simulateWeek() {
    final rng = Random();
    List<String> events = [];
    final weekMatches = fixtures.where((m) => m.week == currentWeek && !m.isPlayed).toList();

    for (var match in weekMatches) {
      final home = clubs.firstWhere((c) => c.id == match.homeClubId);
      final away = clubs.firstWhere((c) => c.id == match.awayClubId);

      double homeStr = _calculateStrength(home, isHome: true);
      double awayStr = _calculateStrength(away, isHome: false);

      int hGoals = max(0, ((homeStr - awayStr) / 12 + rng.nextDouble() * 2.6).floor());
      int aGoals = max(0, ((awayStr - homeStr) / 14 + rng.nextDouble() * 2.3).floor());

      match.homeGoals = hGoals;
      match.awayGoals = aGoals;
      match.isPlayed = true;

      home.played++;
      away.played++;
      home.goalsFor += hGoals;
      home.goalsAgainst += aGoals;
      away.goalsFor += aGoals;
      away.goalsAgainst += hGoals;

      if (hGoals > aGoals) {
        home.won++;
        home.points += 3;
        away.lost++;
      } else if (aGoals > hGoals) {
        away.won++;
        away.points += 3;
        home.lost++;
      } else {
        home.drawn++;
        away.drawn++;
        home.points += 1;
        away.points += 1;
      }

      if (userClub != null && (home.id == userClub!.id || away.id == userClub!.id)) {
        events.add('نتيجة مباراتك: ${home.name} $hGoals - $aGoals ${away.name}');
      }
    }

    if (currentWeek < (clubs.length - 1) * 2) {
      currentWeek++;
    }
    notifyListeners();
    return events;
  }

  double _calculateStrength(Club club, {required bool isHome}) {
    final squad = getClubPlayers(club.id);
    if (squad.isEmpty) return club.reputation.toDouble();
    double avg = squad.map((p) => p.overall).reduce((a, b) => a + b) / squad.length;
    if (isHome) avg += 3.0;
    if (userClub?.id == club.id && tacticStyle == 'هجومي') avg += 2.0;
    return avg;
  }

  bool buyPlayer(Player player) {
    if (userClub == null || userClub!.budget < player.value) return false;
    userClub!.budget -= player.value;
    player.clubId = userClub!.id;
    notifyListeners();
    return true;
  }
}
