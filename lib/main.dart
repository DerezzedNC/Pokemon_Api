import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pokemon/pokemon_cards/view/cards_page.dart';
import 'package:pokemon/pokemon_cards/view/card_detail_page.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final GoRouter _router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const CardsPage(),
      ),
      GoRoute(
        path: '/card/:id',
        builder: (context, state) {
          final cardId = state.pathParameters['id']!;
          return CardDetailPage(cardId: cardId);
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PokéCard Dex',
      theme: ThemeData(
        // Fuente kawaii principal
        textTheme: GoogleFonts.nunitoTextTheme(
          Theme.of(context).textTheme,
        ),
        fontFamily: GoogleFonts.nunito().fontFamily,
        
        // Colores principales de Pokémon
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFCC0000), // Rojo Pokébola
          primary: const Color(0xFFCC0000),
          secondary: const Color(0xFFFFCC00), // Amarillo Pikachu
          surface: const Color(0xFFF8F8F8),
          background: const Color(0xFFF0F8FF),
        ),
        
        // AppBar estilo Pokémon
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFFCC0000), // Rojo Pokébola
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: Colors.black26,
          titleTextStyle: GoogleFonts.nunito(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        
        // Cards con bordes redondeados
        cardTheme: const CardThemeData(
          elevation: 6,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        
        // Botones estilo Pokémon
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFCC00),
            foregroundColor: const Color(0xFF2C2C2C),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: GoogleFonts.nunito(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
      routerConfig: _router,
    );
  }
}

