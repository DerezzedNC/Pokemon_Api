import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pokemon/pokemon_cards/bloc/pokemon_card_bloc.dart';
import 'package:pokemon/pokemon_cards/widgets/bottom_loader.dart';
import 'package:pokemon/pokemon_cards/widgets/card_list_item.dart';
import 'package:pokemon/pokemon_cards/widgets/filter_drawer.dart';
import 'package:pokemon/pokemon_cards/widgets/pokemon_loading_indicator.dart';

class CardsView extends StatefulWidget {
  const CardsView({super.key});

  @override
  State<CardsView> createState() => _CardsViewState();
}

class _CardsViewState extends State<CardsView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.catching_pokemon,
                color: Color(0xFFCC0000),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'PokéCard Dex',
              style: GoogleFonts.nunito(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          BlocBuilder<PokemonCardBloc, PokemonCardState>(
            builder: (context, state) {
              if (state.activeFilters.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Center(
                    child: Badge(
                      label: Text('${state.activeFilters.length}'),
                      backgroundColor: const Color(0xFFFFCC00),
                      textColor: const Color(0xFF2C2C2C),
                      child: IconButton(
                        icon: const Icon(Icons.filter_list),
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                      ),
                    ),
                  ),
                );
              } else {
                return Container();
              }
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFCC0000),
                  const Color(0xFFCC0000).withOpacity(0.8),
                ],
              ),
            ),
            child: TextField(
              controller: _searchController,
              style: GoogleFonts.nunito(
                fontSize: 16,
                color: const Color(0xFF2C2C2C),
              ),
              decoration: InputDecoration(
                hintText: 'Buscar Pokémon... ¿Quizás Pikachu?',
                hintStyle: GoogleFonts.nunito(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: const Icon(
                    Icons.search,
                    color: Color(0xFFCC0000),
                  ),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear,
                          color: Color(0xFFCC0000),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          context.read<PokemonCardBloc>().add(const CardsSearched(''));
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide(
                    color: const Color(0xFFFFCC00).withOpacity(0.5),
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: const BorderSide(
                    color: Color(0xFFFFCC00),
                    width: 3,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              ),
              onChanged: (query) {
                setState(() {}); // Para actualizar el suffixIcon
              },
              onSubmitted: (query) {
                context.read<PokemonCardBloc>().add(CardsSearched(query));
              },
            ),
          ),
        ),
      ),
      drawer: const FilterDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF0F8FF), // Azul muy claro
              Color(0xFFFFF8DC), // Beige muy claro
              Color(0xFFF0F8FF), // Azul muy claro de nuevo
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: BlocBuilder<PokemonCardBloc, PokemonCardState>(
          builder: (context, state) {
            switch (state.status) {
              case PokemonCardStatus.failure:
                return RefreshIndicator(
                  color: const Color(0xFFCC0000),
                  onRefresh: () async {
                    context.read<PokemonCardBloc>().add(CardsRefreshed());
                  },
                  child: ListView(
                    children: [
                      const SizedBox(height: 100),
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.catching_pokemon,
                                size: 64,
                                color: Color(0xFFCC0000),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '¡Oops! Error al cargar',
                              style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2C2C2C),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                'Los Pokémon están jugando al escondite...\nIntenta de nuevo en un momento.',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.nunito(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              '⬇️ Desliza hacia abajo para reintentar',
                              style: GoogleFonts.nunito(
                                color: const Color(0xFFCC0000),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<PokemonCardBloc>().add(CardsRefreshed());
                          },
                          icon: const Icon(Icons.refresh),
                          label: Text(
                            'Intentar de nuevo',
                            style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                );
              case PokemonCardStatus.success:
                if (state.cards.isEmpty) {
                  return RefreshIndicator(
                    color: const Color(0xFFCC0000),
                    onRefresh: () async {
                      context.read<PokemonCardBloc>().add(CardsRefreshed());
                    },
                    child: ListView(
                      children: [
                        const SizedBox(height: 200),
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFCC00).withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.search_off,
                                  size: 48,
                                  color: Color(0xFFCC0000),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No hay Pokémon aquí...',
                                style: GoogleFonts.nunito(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF2C2C2C),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Intenta con otros filtros o búsqueda',
                                style: GoogleFonts.nunito(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  color: const Color(0xFFCC0000),
                  onRefresh: () async {
                    context.read<PokemonCardBloc>().add(CardsRefreshed());
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: state.hasReachedMax
                        ? state.cards.length
                        : state.cards.length + 1,
                    itemBuilder: (BuildContext context, int index) {
                      return index >= state.cards.length
                          ? const BottomLoader()
                          : CardListItem(card: state.cards[index]);
                    },
                  ),
                );
              case PokemonCardStatus.initial:
                return const PokemonLoadingIndicator(
                  message: 'Cargando cartas Pokémon...',
                  subtitle: 'Esto puede tomar hasta 30 segundos',
                );
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<PokemonCardBloc>().add(CardsFetched());
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    return currentScroll >= (maxScroll * 0.9);
  }
}