import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card_detail.dart';

class PokemonCardDetailModel {
  const PokemonCardDetailModel({
    required this.id,
    required this.name,
    required this.images,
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

  factory PokemonCardDetailModel.fromJson(Map<String, dynamic> json) {
    return PokemonCardDetailModel(
      id: json['id'] as String,
      name: json['name'] as String,
      images: CardImagesModel.fromJson(json['images'] as Map<String, dynamic>),
      hp: json['hp'] as String?,
      supertype: json['supertype'] as String?,
      types: (json['types'] as List<dynamic>?)?.cast<String>(),
      attacks: (json['attacks'] as List<dynamic>?)
          ?.map((attack) => AttackModel.fromJson(attack as Map<String, dynamic>))
          .toList(),
      weaknesses: (json['weaknesses'] as List<dynamic>?)
          ?.map((weakness) => WeaknessModel.fromJson(weakness as Map<String, dynamic>))
          .toList(),
      resistances: (json['resistances'] as List<dynamic>?)
          ?.map((resistance) => ResistanceModel.fromJson(resistance as Map<String, dynamic>))
          .toList(),
      retreatCost: (json['retreatCost'] as List<dynamic>?)?.cast<String>(),
      convertedRetreatCost: json['convertedRetreatCost'] as int?,
      set: json['set'] != null ? CardSetModel.fromJson(json['set'] as Map<String, dynamic>) : null,
      number: json['number'] as String?,
      artist: json['artist'] as String?,
      rarity: json['rarity'] as String?,
      flavorText: json['flavorText'] as String?,
      nationalPokedexNumbers: (json['nationalPokedexNumbers'] as List<dynamic>?)?.cast<int>(),
    );
  }

  final String id;
  final String name;
  final CardImagesModel images;
  final String? hp;
  final String? supertype;
  final List<String>? types;
  final List<AttackModel>? attacks;
  final List<WeaknessModel>? weaknesses;
  final List<ResistanceModel>? resistances;
  final List<String>? retreatCost;
  final int? convertedRetreatCost;
  final CardSetModel? set;
  final String? number;
  final String? artist;
  final String? rarity;
  final String? flavorText;
  final List<int>? nationalPokedexNumbers;

  PokemonCardDetail toEntity() {
    return PokemonCardDetail(
      id: id,
      name: name,
      imageUrl: images.large,
      hp: hp,
      supertype: supertype,
      types: types,
      attacks: attacks?.map((attack) => attack.toEntity()).toList(),
      weaknesses: weaknesses?.map((weakness) => weakness.toEntity()).toList(),
      resistances: resistances?.map((resistance) => resistance.toEntity()).toList(),
      retreatCost: retreatCost,
      convertedRetreatCost: convertedRetreatCost,
      set: set?.toEntity(),
      number: number,
      artist: artist,
      rarity: rarity,
      flavorText: flavorText,
      nationalPokedexNumbers: nationalPokedexNumbers,
    );
  }
}

class CardImagesModel {
  const CardImagesModel({required this.small, required this.large});

  factory CardImagesModel.fromJson(Map<String, dynamic> json) {
    return CardImagesModel(
      small: json['small'] as String,
      large: json['large'] as String,
    );
  }

  final String small;
  final String large;
}

class AttackModel {
  const AttackModel({
    required this.name,
    this.cost,
    this.convertedEnergyCost,
    this.damage,
    this.text,
  });

  factory AttackModel.fromJson(Map<String, dynamic> json) {
    return AttackModel(
      name: json['name'] as String,
      cost: (json['cost'] as List<dynamic>?)?.cast<String>(),
      convertedEnergyCost: json['convertedEnergyCost'] as int?,
      damage: json['damage'] as String?,
      text: json['text'] as String?,
    );
  }

  final String name;
  final List<String>? cost;
  final int? convertedEnergyCost;
  final String? damage;
  final String? text;

  Attack toEntity() {
    return Attack(
      name: name,
      cost: cost,
      convertedEnergyCost: convertedEnergyCost,
      damage: damage,
      text: text,
    );
  }
}

class WeaknessModel {
  const WeaknessModel({
    required this.type,
    required this.value,
  });

  factory WeaknessModel.fromJson(Map<String, dynamic> json) {
    return WeaknessModel(
      type: json['type'] as String,
      value: json['value'] as String,
    );
  }

  final String type;
  final String value;

  Weakness toEntity() {
    return Weakness(type: type, value: value);
  }
}

class ResistanceModel {
  const ResistanceModel({
    required this.type,
    required this.value,
  });

  factory ResistanceModel.fromJson(Map<String, dynamic> json) {
    return ResistanceModel(
      type: json['type'] as String,
      value: json['value'] as String,
    );
  }

  final String type;
  final String value;

  Resistance toEntity() {
    return Resistance(type: type, value: value);
  }
}

class CardSetModel {
  const CardSetModel({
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

  factory CardSetModel.fromJson(Map<String, dynamic> json) {
    return CardSetModel(
      id: json['id'] as String,
      name: json['name'] as String,
      series: json['series'] as String?,
      printedTotal: json['printedTotal'] as int?,
      total: json['total'] as int?,
      legalities: (json['legalities'] as Map<String, dynamic>?)?.cast<String, String>(),
      ptcgoCode: json['ptcgoCode'] as String?,
      releaseDate: json['releaseDate'] as String?,
      updatedAt: json['updatedAt'] as String?,
      images: json['images'] != null 
          ? SetImagesModel.fromJson(json['images'] as Map<String, dynamic>) 
          : null,
    );
  }

  final String id;
  final String name;
  final String? series;
  final int? printedTotal;
  final int? total;
  final Map<String, String>? legalities;
  final String? ptcgoCode;
  final String? releaseDate;
  final String? updatedAt;
  final SetImagesModel? images;

  CardSet toEntity() {
    return CardSet(
      id: id,
      name: name,
      series: series,
      printedTotal: printedTotal,
      total: total,
      legalities: legalities,
      ptcgoCode: ptcgoCode,
      releaseDate: releaseDate,
      updatedAt: updatedAt,
      images: images?.toEntity(),
    );
  }
}

class SetImagesModel {
  const SetImagesModel({
    required this.symbol,
    required this.logo,
  });

  factory SetImagesModel.fromJson(Map<String, dynamic> json) {
    return SetImagesModel(
      symbol: json['symbol'] as String,
      logo: json['logo'] as String,
    );
  }

  final String symbol;
  final String logo;

  SetImages toEntity() {
    return SetImages(symbol: symbol, logo: logo);
  }
}