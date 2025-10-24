import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokemon/pokemon_cards/domain/repositories/pokemon_card_repository.dart';
import 'package:stream_transform/stream_transform.dart';

part 'pokemon_card_event.dart';
part 'pokemon_card_state.dart';

const _throttleDuration = Duration(milliseconds: 100);

EventTransformer<E> throttleDroppable<E>(Duration duration) {
  return (events, mapper) {
    return droppable<E>().call(events.throttle(duration), mapper);
  };
}

class PokemonCardBloc extends Bloc<PokemonCardEvent, PokemonCardState> {
  PokemonCardBloc({required PokemonCardRepository pokemonCardRepository})
      : _pokemonCardRepository = pokemonCardRepository,
        super(const PokemonCardState()) {
    on<CardsFetched>(
      _onCardsFetched,
      transformer: throttleDroppable(_throttleDuration),
    );
    on<CardsRefreshed>(_onCardsRefreshed);
    on<CardsSearched>(_onCardsSearched);
    on<FilterChanged>(_onFilterChanged);
  }

  final PokemonCardRepository _pokemonCardRepository;
  int _currentPage = 1;

  Future<void> _onCardsFetched(
    CardsFetched event,
    Emitter<PokemonCardState> emit,
  ) async {
    if (state.hasReachedMax) return;
    try {
      if (state.status == PokemonCardStatus.initial) {
        final cards = await _pokemonCardRepository.getCardsWithFilters(
          page: _currentPage,
          searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
          typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
        );
        _currentPage++;
        return emit(state.copyWith(
          status: PokemonCardStatus.success,
          cards: cards,
          hasReachedMax: false,
        ));
      }

      final cards = await _pokemonCardRepository.getCardsWithFilters(
        page: _currentPage,
        searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
      );
      _currentPage++;
      if (cards.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(state.copyWith(
          status: PokemonCardStatus.success,
          cards: List.of(state.cards)..addAll(cards),
          hasReachedMax: false,
        ));
      }
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onCardsRefreshed(
    CardsRefreshed event,
    Emitter<PokemonCardState> emit,
  ) async {
    // Resetear el estado para el refresh
    _currentPage = 1;
    emit(PokemonCardState(
      searchQuery: state.searchQuery,
      activeFilters: state.activeFilters,
    ));
    
    try {
      final cards = await _pokemonCardRepository.getCardsWithFilters(
        page: _currentPage,
        searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
      );
      _currentPage++;
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: cards,
        hasReachedMax: false,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onCardsSearched(
    CardsSearched event,
    Emitter<PokemonCardState> emit,
  ) async {
    // Resetear el estado para la búsqueda
    _currentPage = 1;
    emit(state.copyWith(
      status: PokemonCardStatus.initial,
      cards: [],
      hasReachedMax: false,
      searchQuery: event.query,
    ));
    
    try {
      final cards = await _pokemonCardRepository.getCardsWithFilters(
        page: _currentPage,
        searchQuery: event.query.isNotEmpty ? event.query : null,
        typeFilters: state.activeFilters.isNotEmpty ? state.activeFilters : null,
      );
      _currentPage++;
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: cards,
        hasReachedMax: false,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<PokemonCardState> emit,
  ) async {
    // Resetear el estado para los filtros
    _currentPage = 1;
    emit(state.copyWith(
      status: PokemonCardStatus.initial,
      cards: [],
      hasReachedMax: false,
      activeFilters: event.newFilters,
    ));
    
    try {
      final cards = await _pokemonCardRepository.getCardsWithFilters(
        page: _currentPage,
        searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
        typeFilters: event.newFilters.isNotEmpty ? event.newFilters : null,
      );
      _currentPage++;
      emit(state.copyWith(
        status: PokemonCardStatus.success,
        cards: cards,
        hasReachedMax: false,
      ));
    } catch (_) {
      emit(state.copyWith(status: PokemonCardStatus.failure));
    }
  }
}