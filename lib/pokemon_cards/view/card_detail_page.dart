import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokemon/pokemon_cards/bloc/card_detail_bloc.dart';
import 'package:pokemon/pokemon_cards/data/repositories/pokemon_card_repository_impl.dart';
import 'package:pokemon/pokemon_cards/view/card_detail_view.dart';

class CardDetailPage extends StatelessWidget {
  const CardDetailPage({required this.cardId, super.key});

  final String cardId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CardDetailBloc(
        pokemonCardRepository: PokemonCardRepositoryImpl(),
      )..add(CardDetailRequested(cardId)),
      child: const CardDetailView(),
    );
  }
}