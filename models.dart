import 'package:flutter/material.dart';

class Club {
  final int id;
  final String name;
  final String shortName;
  final String primaryColor;
  final String secondaryColor;
  int budget;
  final String stadium;
  final int reputation;
  int played = 0;
  int won = 0;
  int drawn = 0;
  int lost = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;
  int points = 0;

  Club({
    required this.id,
    required this.name,
    required this.shortName,
    required this.primaryColor,
    required this.secondaryColor,
    required this.budget,
    required this.stadium,
    required this.reputation,
  });

  factory Club.fromJson(Map<String, dynamic> json) {
    return Club(
      id: json['id'],
      name: json['name'],
      shortName: json['short_name'] ?? 'CLB',
      primaryColor: json['primary_color'] ?? '#1976D2',
      secondaryColor: json['secondary_color'] ?? '#FFFFFF',
      budget: json['budget'] ?? 10000000,
      stadium: json['stadium'] ?? 'الملعب الرئيسي',
      reputation: json['reputation'] ?? 75,
    );
  }

  Color get color {
    try {
      return Color(int.parse(primaryColor.replaceFirst('#', '0xFF')));
    } catch (_) {
      return Colors.blue;
    }
  }

  int get goalDifference => goalsFor - goalsAgainst;
}

class Player {
  final int id;
  int clubId;
  String name;
  final String position;
  final int age;
  int overall;
  final int potential;
  int value;
  int wage;
  int stamina;
  int morale;

  Player({
    required this.id,
    required this.clubId,
    required this.name,
    required this.position,
    required this.age,
    required this.overall,
    required this.potential,
    required this.value,
    required this.wage,
    this.stamina = 95,
    this.morale = 85,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'],
      clubId: json['club_id'],
      name: json['name'],
      position: json['position'],
      age: json['age'],
      overall: json['overall'],
      potential: json['potential'] ?? json['overall'],
      value: json['value'] ?? 500000,
      wage: json['wage'] ?? 5000,
      stamina: json['stamina'] ?? 95,
      morale: json['morale'] ?? 85,
    );
  }
}

class MatchFixture {
  final int week;
  final int homeClubId;
  final int awayClubId;
  int? homeGoals;
  int? awayGoals;
  bool isPlayed;

  MatchFixture({
    required this.week,
    required this.homeClubId,
    required this.awayClubId,
    this.homeGoals,
    this.awayGoals,
    this.isPlayed = false,
  });
}
