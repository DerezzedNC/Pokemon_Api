import 'package:equatable/equatable.dart';

class PokemonCardDetail extends Equatable {
  const PokemonCardDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.hp,
    this.supertype,
    this.types,
    this.attacks,
    this.weaknesses,
    this.resistances,
    this.retreatCost,
    this.convertedRetreatCost,
    this.set,
    this.number,
    this.artist,
    this.rarity,
    this.flavorText,
    this.nationalPokedexNumbers,
  });

  final String id;
  final String name;
  final String imageUrl;
  final String? hp;
  final String? supertype;
  final List<String>? types;
  final List<Attack>? attacks;
  final List<Weakness>? weaknesses;
  final List<Resistance>? resistances;
  final List<String>? retreatCost;
  final int? convertedRetreatCost;
  final CardSet? set;
  final String? number;
  final String? artist;
  final String? rarity;
  final String? flavorText;
  final List<int>? nationalPokedexNumbers;

  @override
  List<Object?> get props => [
        id,
        name,
        imageUrl,
        hp,
        supertype,
        types,
        attacks,
        weaknesses,
        resistances,
        retreatCost,
        convertedRetreatCost,
        set,
        number,
        artist,
        rarity,
        flavorText,
        nationalPokedexNumbers,
      ];
}

class Attack extends Equatable {
  const Attack({
    required this.name,
    this.cost,
    this.convertedEnergyCost,
    this.damage,
    this.text,
  });

  final String name;
  final List<String>? cost;
  final int? convertedEnergyCost;
  final String? damage;
  final String? text;

  @override
  List<Object?> get props => [name, cost, convertedEnergyCost, damage, text];
}

class Weakness extends Equatable {
  const Weakness({
    required this.type,
    required this.value,
  });

  final String type;
  final String value;

  @override
  List<Object?> get props => [type, value];
}

class Resistance extends Equatable {
  const Resistance({
    required this.type,
    required this.value,
  });

  final String type;
  final String value;

  @override
  List<Object?> get props => [type, value];
}

class CardSet extends Equatable {
  const CardSet({
    required this.id,
    required this.name,
    this.series,
    this.printedTotal,
    this.total,
    this.legalities,
    this.ptcgoCode,
    this.releaseDate,
    this.updatedAt,
    this.images,
  });

  final String id;
  final String name;
  final String? series;
  final int? printedTotal;
  final int? total;
  final Map<String, String>? legalities;
  final String? ptcgoCode;
  final String? releaseDate;
  final String? updatedAt;
  final SetImages? images;

  @override
  List<Object?> get props => [
        id,
        name,
        series,
        printedTotal,
        total,
        legalities,
        ptcgoCode,
        releaseDate,
        updatedAt,
        images,
      ];
}

class SetImages extends Equatable {
  const SetImages({
    required this.symbol,
    required this.logo,
  });

  final String symbol;
  final String logo;

  @override
  List<Object?> get props => [symbol, logo];
}