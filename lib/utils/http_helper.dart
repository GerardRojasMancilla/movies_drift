import 'package:movies_drift/models/movie.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

/// Clase auxiliar para consultar el endpoint de películas desde la API.
/// Centraliza las peticiones de red y será llamada desde lib/UI/movie_list.dart.
class HttpHelper {
  // URL base del servicio de películas.
  final String urlBase = 'https://api.themoviedb.org/3/movie';

  // Ruta del endpoint para obtener próximas películas ('upcoming').
  final String urlUpcoming = '/upcoming?';

  // Parámetro de autenticación/clave de API requerido por el servicio.
  final String urlKey = 'api_key=3cae426b920b29ed2fb1c0749f258325';

  // Prefijo del parámetro de paginación para pedir distintas páginas de resultados.
  final String urlPage = '&page=';

  /// Solicita a la API las películas correspondientes a una [page] (ej. '1', '2', ...)
  /// y devuelve una lista tipada de objetos [Movie].
  /// Se llamará en lib/UI/movie_list.dart al iniciar y al cargar más elementos.
  Future<List<Movie>> getUpcoming(String page) async {
    // Construye la URL completa concatenando base, ruta, api_key y número de página que se pide en 
    // el string page y eso se complementa con el $.
    final String upcoming = '$urlBase$urlUpcoming$urlKey$urlPage$page';

    // Envía la petición HTTP GET de forma asíncrona ('await' espera la respuesta del servidor).
    //Uri.parse(upcoming): convierte ese texto en un objeto Uri válido que http.get(...) necesita.
    final http.Response result = await http.get(Uri.parse(upcoming));

    // Verifica si el servidor respondió con estado 200 (OK).
    if (result.statusCode == HttpStatus.ok) {
      // Convierte el cuerpo de la respuesta (String JSON) en un mapa de Dart.
      //result.body: es el texto crudo (String) que devolvió la API (un JSON).
      //Se usa decode pq decodifica de json a dart
      final Map<String, dynamic> jsonResponse = json.decode(result.body) as Map<String, dynamic>;

      // Extrae la clave 'results', que contiene la lista de películas en formato JSON.
      // Si viniera null, usa una lista vacía [] para evitar errores de tipo.
      //le digo a moviesMap que sera un tipo de Lista que sus valores son dinamicos
      //entonces se usa nameVariable['clave'] asi es como se accede a la info
      final List<dynamic> moviesMap = (jsonResponse['results'] as List<dynamic>?) ?? [];

      // Recorre cada elemento del JSON, lo convierte a Movie con Movie.fromJson(...)
      // y devuelve el resultado como List<Movie>.
      //El método .map() sirve para transformar cada elemento de una colección en otro elemento.
      //item solo es nombre que se le da al elemento actual
      // => es lo mismo que decir (item){return Movie.fromJson}
      // se le pone as pq es una credencial que da el dato correcto
      // pero ojo me devuelve un Iterable pero lo que neceisto es una lista que se pide en <List<Movies>>
      return moviesMap.map((item) => Movie.fromJson(item as Map<String, dynamic>)).toList();
    } else {
      // Si el código HTTP no es 200 (por ejemplo 401, 404 o 500), lanza una excepción
      // para que la vista (UI) pueda capturarla y mostrar un mensaje o manejar el fallo.
      throw Exception('Failed to load movies (${result.statusCode})');
    }
  }
}