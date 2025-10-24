import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokemon/pokemon_cards/bloc/pokemon_card_bloc.dart';

class FilterDrawer extends StatelessWidget {
  const FilterDrawer({super.key});

  static const List<String> pokemonTypes = [
    'Colorless',
    'Darkness',
    'Dragon',
    'Fairy',
    'Fighting',
    'Fire',
    'Grass',
    'Lightning',
    'Metal',
    'Psychic',
    'Water',
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: BlocBuilder<PokemonCardBloc, PokemonCardState>(
        builder: (context, state) {
          return Column(
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(
                  color: Color(0xFF13B9FF),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Filtros',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Selecciona los tipos de Pokémon',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Tipos seleccionados: ${state.activeFilters.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          if (state.activeFilters.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                context
                                    .read<PokemonCardBloc>()
                                    .add(const FilterChanged({}));
                              },
                              child: const Text('Limpiar'),
                            ),
                        ],
                      ),
                    ),
                    const Divider(),
                    ...pokemonTypes.map((type) {
                      final isSelected = state.activeFilters.contains(type);
                      return CheckboxListTile(
                        title: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: _getTypeColor(type),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(type),
                          ],
                        ),
                        value: isSelected,
                        onChanged: (bool? value) {
                          final newFilters = Set<String>.from(state.activeFilters);
                          if (value == true) {
                            newFilters.add(type);
                          } else {
                            newFilters.remove(type);
                          }
                          context
                              .read<PokemonCardBloc>()
                              .add(FilterChanged(newFilters));
                        },
                        activeColor: _getTypeColor(type),
                      );
                    }),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.close),
                    label: const Text('Cerrar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF13B9FF),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return Colors.red;
      case 'water':
        return Colors.blue;
      case 'grass':
        return Colors.green;
      case 'lightning':
        return Colors.yellow;
      case 'psychic':
        return Colors.purple;
      case 'fighting':
        return Colors.orange;
      case 'darkness':
        return Colors.grey[800]!;
      case 'metal':
        return Colors.blueGrey;
      case 'dragon':
        return Colors.indigo;
      case 'fairy':
        return Colors.pink;
      case 'colorless':
        return Colors.brown;
      default:
        return Colors.grey;
    }
  }
}