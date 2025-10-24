import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card_detail.dart';

abstract class PokemonCardRepository {
  Future<List<PokemonCard>> getCards({required int page, int pageSize = 10});
  Future<List<PokemonCard>> searchCards({required String name, required int page, int pageSize = 10});
  Future<List<PokemonCard>> getCardsWithFilters({
    required int page,
    int pageSize = 10,
    String? searchQuery,
    Set<String>? typeFilters,
  });
  Future<PokemonCardDetail> getCardById(String id);
}