/// Data models mirroring the backend JSON shapes.
///
/// Hand-written fromJson keeps the app dependency-light (no codegen).
library;

class UserModel {
  final String id;
  final String email;
  final String name;

  const UserModel({required this.id, required this.email, required this.name});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id'] as String,
        email: j['email'] as String,
        name: j['name'] as String,
      );
}

class TarotCard {
  final int id;
  final String nameEn;
  final String nameTh;
  final String uprightMeaning;
  final String reversedMeaning;
  final String imageKey;

  const TarotCard({
    required this.id,
    required this.nameEn,
    required this.nameTh,
    required this.uprightMeaning,
    required this.reversedMeaning,
    required this.imageKey,
  });

  factory TarotCard.fromJson(Map<String, dynamic> j) => TarotCard(
        id: j['id'] as int,
        nameEn: j['name_en'] as String? ?? '',
        nameTh: j['name_th'] as String? ?? '',
        uprightMeaning: j['upright_meaning'] as String? ?? '',
        reversedMeaning: j['reversed_meaning'] as String? ?? '',
        imageKey: j['image_key'] as String? ?? '',
      );
}

class DrawnCard {
  final TarotCard card;
  final int position;
  final bool isReversed;

  const DrawnCard({
    required this.card,
    required this.position,
    required this.isReversed,
  });

  factory DrawnCard.fromJson(Map<String, dynamic> j) => DrawnCard(
        card: TarotCard.fromJson(j['card'] as Map<String, dynamic>),
        position: j['position'] as int,
        isReversed: j['is_reversed'] as bool? ?? false,
      );

  String get meaning => isReversed ? card.reversedMeaning : card.uprightMeaning;
}

class Reading {
  final String id;
  final String question;
  final String category;
  final List<DrawnCard> cards;
  final String overallReading;
  final String opportunities;
  final String risks;
  final String advice;
  final String luckyColor;
  final String luckyNumber;
  final String createdAt;

  const Reading({
    required this.id,
    required this.question,
    required this.category,
    required this.cards,
    required this.overallReading,
    required this.opportunities,
    required this.risks,
    required this.advice,
    required this.luckyColor,
    required this.luckyNumber,
    required this.createdAt,
  });

  factory Reading.fromJson(Map<String, dynamic> j) => Reading(
        id: j['id'] as String,
        question: j['question'] as String? ?? '',
        category: j['category'] as String? ?? '',
        cards: ((j['cards'] as List?) ?? [])
            .map((e) => DrawnCard.fromJson(e as Map<String, dynamic>))
            .toList(),
        overallReading: j['overall_reading'] as String? ?? '',
        opportunities: j['opportunities'] as String? ?? '',
        risks: j['risks'] as String? ?? '',
        advice: j['advice'] as String? ?? '',
        luckyColor: j['lucky_color'] as String? ?? '',
        luckyNumber: j['lucky_number'] as String? ?? '',
        createdAt: j['created_at'] as String? ?? '',
      );
}

class DailyCard {
  final String date;
  final TarotCard card;
  final bool isReversed;
  final String message;
  final String luckyColor;
  final String luckyNumber;

  const DailyCard({
    required this.date,
    required this.card,
    required this.isReversed,
    required this.message,
    required this.luckyColor,
    required this.luckyNumber,
  });

  factory DailyCard.fromJson(Map<String, dynamic> j) => DailyCard(
        date: j['date'] as String? ?? '',
        card: TarotCard.fromJson(j['card'] as Map<String, dynamic>),
        isReversed: j['is_reversed'] as bool? ?? false,
        message: j['message'] as String? ?? '',
        luckyColor: j['lucky_color'] as String? ?? '',
        luckyNumber: j['lucky_number'] as String? ?? '',
      );
}
