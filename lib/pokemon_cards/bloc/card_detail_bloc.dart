import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card_detail.dart';
import 'package:pokemon/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

part 'card_detail_event.dart';
part 'card_detail_state.dart';

class CardDetailBloc extends Bloc<CardDetailEvent, CardDetailState> {
  CardDetailBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const CardDetailState()) {
    on<CardDetailRequested>(_onCardDetailRequested);
  }

  final PokemonCardRepository _pokemonCardRepository;

  Future<void> _onCardDetailRequested(
    CardDetailRequested event,
    Emitter<CardDetailState> emit,
  ) async {
    emit(state.copyWith(status: CardDetailStatus.loading));
    
    try {
      final cardDetail = await _pokemonCardRepository.getCardById(event.cardId);
      emit(state.copyWith(
        status: CardDetailStatus.success,
        card: cardDetail,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: CardDetailStatus.failure,
        error: error.toString(),
      ));
    }
  }
}