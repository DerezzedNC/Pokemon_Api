part of 'card_detail_bloc.dart';

enum CardDetailStatus { initial, loading, success, failure }

final class CardDetailState extends Equatable {
  const CardDetailState({
    this.status = CardDetailStatus.initial,
    this.card,
    this.error,
  });

  final CardDetailStatus status;
  final PokemonCardDetail? card;
  final String? error;

  CardDetailState copyWith({
    CardDetailStatus? status,
    PokemonCardDetail? card,
    String? error,
  }) {
    return CardDetailState(
      status: status ?? this.status,
      card: card ?? this.card,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, card, error];
}