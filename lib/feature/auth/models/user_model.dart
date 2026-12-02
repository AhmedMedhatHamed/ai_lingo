import 'package:ai_lingo/feature/home/model/history_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String language;
  final String level;
  final Timestamp createdAt;
  final int currentStreak;
  final Timestamp? lastActive;
  final List<HistoryModel> history;
  final List<String> savedWords;
  final Map<String, String> wordProgress;
  final double progressPercentage;
  final int completedConversations;
  final int completedScenarios;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.language,
    required this.level,
    required this.createdAt,
    this.currentStreak = 0,
    this.lastActive,
    this.history = const [],
    this.savedWords = const [],
    this.wordProgress = const {},
    this.progressPercentage = 0,
    this.completedConversations = 0,
    this.completedScenarios = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'language': language,
      'level': level,
      'createdAt': createdAt,
      'currentStreak': currentStreak,
      'lastActive': lastActive,
      'history': history.map((historyModel) => historyModel.toMap()).toList(),
      'savedWords': savedWords,
      'wordProgress': wordProgress,
      'progressPercentage': progressPercentage,
      'completedConversations': completedConversations,
      'completedScenarios': completedScenarios,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      language: map['language'] ?? 'English',
      level: map['level'] ?? 'Beginner',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      currentStreak: map['currentStreak'] ?? 0,
      lastActive: map['lastActive'],
      history: (map['history'] as List<dynamic>? ?? [])
          .map((historyMap) => HistoryModel.fromMap(historyMap))
          .toList(),
      savedWords: List<String>.from(map['savedWords'] ?? []),
      wordProgress: Map<String, String>.from(map['wordProgress'] ?? {}),
      progressPercentage: map['progressPercentage'] ?? 0.0,
      completedConversations: map['completedConversations'] ?? 0,
      completedScenarios: map['completedScenarios'] ?? 0,
    );
  }
}
