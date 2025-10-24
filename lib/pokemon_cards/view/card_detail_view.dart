import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:pokemon/pokemon_cards/bloc/card_detail_bloc.dart';
import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card_detail.dart';

class CardDetailView extends StatelessWidget {
  const CardDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFCC0000), // Rojo Pokébola
              Color(0xFFF0F8FF), // Azul muy claro
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar personalizado con botón de atrás
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () => context.go('/'),
                        icon: const Icon(
                          Icons.arrow_back_ios_rounded,
                          color: Color(0xFFCC0000),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Detalles de la Carta',
                        style: GoogleFonts.nunito(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.catching_pokemon,
                        color: Color(0xFFCC0000),
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),
              // Contenido principal
              Expanded(
                child: BlocBuilder<CardDetailBloc, CardDetailState>(
                  builder: (context, state) {
                    switch (state.status) {
                      case CardDetailStatus.initial:
                      case CardDetailStatus.loading:
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: const CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFFCC0000),
                                  ),
                                  strokeWidth: 3,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Cargando información...',
                                style: GoogleFonts.nunito(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF2C2C2C),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '¡El Pokémon está preparándose!',
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        );
                      case CardDetailStatus.failure:
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.catching_pokemon,
                                    size: 48,
                                    color: Color(0xFFCC0000),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '¡Oops! Error al cargar',
                                  style: GoogleFonts.nunito(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2C2C2C),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.error ?? 'El Pokémon se escondió...',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.nunito(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton.icon(
                                  onPressed: () => context.go('/'),
                                  icon: const Icon(Icons.arrow_back),
                                  label: Text(
                                    'Volver al inicio',
                                    style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      case CardDetailStatus.success:
                        final card = state.card!;
                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildCardImage(card),
                              const SizedBox(height: 20),
                              _buildBasicInfo(context, card),
                              const SizedBox(height: 16),
                              _buildStats(context, card),
                              if (card.attacks?.isNotEmpty == true) ...[
                                const SizedBox(height: 16),
                                _buildAttacks(context, card),
                              ],
                              if (card.weaknesses?.isNotEmpty == true || card.resistances?.isNotEmpty == true) ...[
                                const SizedBox(height: 16),
                                _buildWeaknessesAndResistances(context, card),
                              ],
                              if (card.set != null) ...[
                                const SizedBox(height: 16),
                                _buildSetInfo(context, card),
                              ],
                              const SizedBox(height: 40), // Espacio extra al final
                            ],
                          ),
                        );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardImage(PokemonCardDetail card) {
    return Center(
      child: Hero(
        tag: 'pokemon-${card.id}',
        child: Container(
          constraints: const BoxConstraints(maxHeight: 450),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: CachedNetworkImage(
              imageUrl: card.imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) => Container(
                height: 450,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFFCC0000),
                    ),
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                height: 450,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.catching_pokemon,
                        size: 64,
                        color: Color(0xFFCC0000),
                      ),
                      SizedBox(height: 8),
                      Text('Imagen no disponible'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfo(BuildContext context, PokemonCardDetail card) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            const Color(0xFFF8F8FF).withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFFFCC00).withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.name,
            style: GoogleFonts.nunito(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF2C2C2C),
            ),
          ),
          const SizedBox(height: 12),
          if (card.types?.isNotEmpty == true)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: card.types!
                  .map((type) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getTypeColor(type),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getTypeColor(type).withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          type,
                          style: GoogleFonts.nunito(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          if (card.flavorText != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F8FF).withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFCC0000).withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Text(
                card.flavorText!,
                style: GoogleFonts.nunito(
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF2C2C2C),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context, PokemonCardDetail card) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem('HP', card.hp ?? 'N/A'),
                ),
                Expanded(
                  child: _buildStatItem('Supertipo', card.supertype ?? 'N/A'),
                ),
                Expanded(
                  child: _buildStatItem('Rareza', card.rarity ?? 'N/A'),
                ),
              ],
            ),
            if (card.retreatCost?.isNotEmpty == true) ...[
              const SizedBox(height: 8),
              _buildStatItem('Costo de Retirada', card.retreatCost!.join(', ')),
            ],
            if (card.artist != null) ...[
              const SizedBox(height: 8),
              _buildStatItem('Artista', card.artist!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAttacks(BuildContext context, PokemonCardDetail card) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ataques',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...card.attacks!.map((attack) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              attack.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          if (attack.damage != null)
                            Text(
                              attack.damage!,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.red,
                              ),
                            ),
                        ],
                      ),
                      if (attack.cost?.isNotEmpty == true) ...[
                        const SizedBox(height: 4),
                        Text('Costo: ${attack.cost!.join(', ')}'),
                      ],
                      if (attack.text != null) ...[
                        const SizedBox(height: 4),
                        Text(attack.text!),
                      ],
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildWeaknessesAndResistances(BuildContext context, PokemonCardDetail card) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Debilidades y Resistencias',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (card.weaknesses?.isNotEmpty == true) ...[
              Text(
                'Debilidades:',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: card.weaknesses!
                    .map((weakness) => Chip(
                          label: Text('${weakness.type} ${weakness.value}'),
                          backgroundColor: Colors.red[100],
                        ))
                    .toList(),
              ),
            ],
            if (card.resistances?.isNotEmpty == true) ...[
              if (card.weaknesses?.isNotEmpty == true) const SizedBox(height: 12),
              Text(
                'Resistencias:',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: card.resistances!
                    .map((resistance) => Chip(
                          label: Text('${resistance.type} ${resistance.value}'),
                          backgroundColor: Colors.green[100],
                        ))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSetInfo(BuildContext context, PokemonCardDetail card) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información del Set',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildStatItem('Set', card.set!.name),
            if (card.set!.series != null) ...[
              const SizedBox(height: 8),
              _buildStatItem('Serie', card.set!.series!),
            ],
            if (card.number != null) ...[
              const SizedBox(height: 8),
              _buildStatItem('Número', card.number!),
            ],
            if (card.set!.releaseDate != null) ...[
              const SizedBox(height: 8),
              _buildStatItem('Fecha de Lanzamiento', card.set!.releaseDate!),
            ],
          ],
        ),
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'fire':
        return const Color(0xFFE74C3C);
      case 'water':
        return const Color(0xFF3498DB);
      case 'grass':
        return const Color(0xFF27AE60);
      case 'lightning':
      case 'electric':
        return const Color(0xFFF1C40F);
      case 'psychic':
        return const Color(0xFF9B59B6);
      case 'fighting':
        return const Color(0xFFE67E22);
      case 'darkness':
      case 'dark':
        return const Color(0xFF34495E);
      case 'metal':
      case 'steel':
        return const Color(0xFF95A5A6);
      case 'dragon':
        return const Color(0xFF8E44AD);
      case 'fairy':
        return const Color(0xFFE91E63);
      case 'colorless':
      case 'normal':
        return const Color(0xFF7F8C8D);
      default:
        return const Color(0xFFBDC3C7);
    }
  }
}