import 'package:dio/dio.dart';
import 'package:pokemon/pokemon_cards/data/models/pokemon_card_model.dart';
import 'package:pokemon/pokemon_cards/data/models/pokemon_card_detail_model.dart';
import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card.dart';
import 'package:pokemon/pokemon_cards/domain/entities/pokemon_card_detail.dart';
import 'package:pokemon/pokemon_cards/domain/repositories/pokemon_card_repository.dart';

class PokemonCardRepositoryImpl implements PokemonCardRepository {
  PokemonCardRepositoryImpl({Dio? dio}) : _dio = dio ?? _createDio();

  final Dio _dio;
  final String _baseUrl = 'https://api.pokemontcg.io/v2';

  static Dio _createDio() {
    final dio = Dio();
    
    // Configurar timeouts más largos para la API lenta
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 60);
    dio.options.sendTimeout = const Duration(seconds: 30);
    
    // Configurar headers
    dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Agregar interceptor para logging (opcional, útil para debug)
    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      logPrint: (object) {
        print('API Call: $object');
      },
    ));

    // Interceptor para retry automático en caso de errores temporales
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          if (error.response?.statusCode == 429) {
            // Rate limiting - esperar y reintentar
            print('Rate limited, retrying in 2 seconds...');
            Future.delayed(const Duration(seconds: 2), () {
              handler.resolve(error.response!);
            });
          } else {
            handler.next(error);
          }
        },
      ),
    );

    return dio;
  }

  @override
  Future<List<PokemonCard>> getCards({
    required int page,
    int pageSize = 10, // Reducido de 20 a 10 para cargas más rápidas
  }) async {
    try {
      print('Fetching cards: page $page, pageSize $pageSize');
      
      final response = await _dio.get(
        '$_baseUrl/cards',
        queryParameters: {
          'page': page,
          'pageSize': pageSize,
          'orderBy': 'name',
          'select': 'id,name,images,hp,supertype', // Solo los campos que usamos
        },
      );

      print('Response status: ${response.statusCode}');

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        print('Received ${results.length} cards');
        
        final cards = results
          .map((cardData) =>
                PokemonCardModel.fromJson(cardData as Map<String, dynamic>)
                  .toEntity())
          .toList();
        return cards;
      } else {
        throw Exception('API returned status ${response.statusCode}: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioException: ${e.type} - ${e.message}');
      String errorMessage;
      
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          errorMessage = 'Timeout de conexión. Verifica tu internet.';
          break;
        case DioExceptionType.receiveTimeout:
          errorMessage = 'Timeout al recibir datos. La API está lenta.';
          break;
        case DioExceptionType.sendTimeout:
          errorMessage = 'Timeout al enviar datos.';
          break;
        case DioExceptionType.connectionError:
          errorMessage = 'Error de conexión. Verifica tu internet.';
          break;
        case DioExceptionType.badResponse:
          errorMessage = 'Error del servidor: ${e.response?.statusCode}';
          break;
        default:
          errorMessage = 'Error de red: ${e.message}';
      }
      
      throw Exception(errorMessage);
    } catch (e) {
      print('Unknown error: $e');
      throw Exception('Error inesperado: $e');
    }
  }

  @override
  Future<List<PokemonCard>> searchCards({
    required String name,
    required int page,
    int pageSize = 10, // Reducido para búsquedas más rápidas
  }) async {
    try {
      print('Searching cards: name="$name", page $page');
      
      final response = await _dio.get(
        '$_baseUrl/cards',
        queryParameters: {
          'q': 'name:$name*',
          'page': page,
          'pageSize': pageSize,
          'orderBy': 'name',
          'select': 'id,name,images,hp,supertype', // Solo los campos que usamos
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        print('Found ${results.length} cards matching "$name"');
        
        final cards = results
            .map((cardData) =>
                PokemonCardModel.fromJson(cardData as Map<String, dynamic>)
                    .toEntity())
            .toList();
        return cards;
      } else {
        throw Exception('API returned status ${response.statusCode}: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioException in search: ${e.type} - ${e.message}');
      String errorMessage;
      
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          errorMessage = 'Timeout de conexión durante búsqueda.';
          break;
        case DioExceptionType.receiveTimeout:
          errorMessage = 'Timeout al buscar. Intenta de nuevo.';
          break;
        default:
          errorMessage = 'Error al buscar: ${e.message}';
      }
      
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Error inesperado en búsqueda: $e');
    }
  }

  @override
  Future<List<PokemonCard>> getCardsWithFilters({
    required int page,
    int pageSize = 10, // Reducido para filtros más rápidos
    String? searchQuery,
    Set<String>? typeFilters,
  }) async {
    try {
      // Construir la query
      List<String> queries = [];
      
      if (searchQuery != null && searchQuery.isNotEmpty) {
        // Permitir búsqueda tanto exacta como parcial
        final trimmedQuery = searchQuery.trim();
        if (trimmedQuery.isNotEmpty) {
          // Si contiene espacios o es más específico, buscar exacto
          if (trimmedQuery.contains(' ') || trimmedQuery.length > 8) {
            queries.add('name:"$trimmedQuery"');
          } else {
            // Para búsquedas cortas, usar wildcard
            queries.add('name:$trimmedQuery*');
          }
          print('Search query: $trimmedQuery');
        }
      }
      
      if (typeFilters != null && typeFilters.isNotEmpty) {
        // La API de Pokémon TCG espera los tipos con formato específico
        // Cada tipo debe ser una búsqueda separada
        final typeQueries = typeFilters.map((type) => 'types:"$type"').toList();
        if (typeQueries.length == 1) {
          queries.add(typeQueries.first);
        } else {
          queries.add('(${typeQueries.join(' OR ')})');
        }
        print('Type filter query: ${typeQueries.join(' OR ')}');
      }
      
      final Map<String, dynamic> queryParameters = {
        'page': page,
        'pageSize': pageSize,
        'orderBy': 'name',
        'select': 'id,name,images,hp,supertype', // Solo los campos que usamos
      };
      
      if (queries.isNotEmpty) {
        queryParameters['q'] = queries.join(' AND ');
        print('Filtering with query: ${queryParameters['q']}');
      }

      print('Getting filtered cards: page $page, filters: ${queries.join(" AND ")}');

      final response = await _dio.get(
        '$_baseUrl/cards',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 && response.data != null) {
        final results = response.data['data'] as List;
        print('Filtered results: ${results.length} cards');
        
        final cards = results
            .map((cardData) =>
                PokemonCardModel.fromJson(cardData as Map<String, dynamic>)
                    .toEntity())
            .toList();
        return cards;
      } else {
        throw Exception('API returned status ${response.statusCode}: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioException in filtered search: ${e.type} - ${e.message}');
      String errorMessage;
      
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          errorMessage = 'Timeout de conexión con filtros.';
          break;
        case DioExceptionType.receiveTimeout:
          errorMessage = 'Timeout al aplicar filtros. Intenta de nuevo.';
          break;
        default:
          errorMessage = 'Error con filtros: ${e.message}';
      }
      
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Error inesperado con filtros: $e');
    }
  }

  @override
  Future<PokemonCardDetail> getCardById(String id) async {
    try {
      print('Fetching card details for ID: $id');
      
      // Optimizar la carga con select para reducir el payload
      final response = await _dio.get(
        '$_baseUrl/cards/$id',
        queryParameters: {
          'select': 'id,name,images,hp,supertype,subtypes,types,attacks,weaknesses,resistances,retreatCost,convertedRetreatCost,set,number,artist,rarity,flavorText,nationalPokedexNumbers,legalities,regulationMark,tcgplayer'
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final cardData = response.data['data'] as Map<String, dynamic>;
        print('Successfully loaded details for card: ${cardData['name']}');
        return PokemonCardDetailModel.fromJson(cardData).toEntity();
      } else {
        throw Exception('API returned status ${response.statusCode}: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      print('DioException loading card details: ${e.type} - ${e.message}');
      String errorMessage;
      
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          errorMessage = 'Timeout cargando detalles.';
          break;
        case DioExceptionType.receiveTimeout:
          errorMessage = 'Timeout al cargar carta. Intenta de nuevo.';
          break;
        case DioExceptionType.badResponse:
          if (e.response?.statusCode == 404) {
            errorMessage = 'Carta no encontrada.';
          } else {
            errorMessage = 'Error del servidor: ${e.response?.statusCode}';
          }
          break;
        default:
          errorMessage = 'Error cargando detalles: ${e.message}';
      }
      
      throw Exception(errorMessage);
    } catch (e) {
      throw Exception('Error inesperado cargando detalles: $e');
    }
  }
}