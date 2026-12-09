/// Modelo que representa una película de la API y su estado local de favorito.
/// Sirve para transportar los datos tipados entre la capa de red (utils/http_helper.dart),
/// la base de datos local con Drift (utils/database.dart) y las vistas (UI/movie_list.dart y UI/movie_detail.dart).
class Movie {
  // Identificador único de la película en la API; ayuda a ubicar y gestionar favoritos en Drift.
  int? id;

  // Título de la película que se mostrará en la lista y en el detalle.
  String? title;

  // Nivel de popularidad recibido desde la API.
  double? popularity;

  // Ruta relativa del póster; luego en la UI se completa con la URL base de imágenes.
  String? posterPath;

  // Sinopsis o descripción de la película.
  String? overview;

  // Fecha de lanzamiento de la película.
  String? releaseDate;

  // Indica si la película está guardada en favoritos; no es 'final' porque cambia
  // dinámicamente al pulsar el ícono de favorito en la interfaz.
  bool isFavorite;

  // Constructor principal de Movie con parámetros nombrados opcionales.
  // Por defecto 'isFavorite' vale false hasta comprobar su estado en la base de datos.
  Movie({
    this.id,
    this.title,
    this.popularity,
    this.posterPath,
    this.overview,
    this.releaseDate,
    this.isFavorite = false,
  });

  // Constructor 'factory' que crea una instancia de Movie a partir de un JSON decodificado.
  // Será llamado en utils/http_helper.dart al recorrer la lista 'results' de la respuesta HTTP.
  // osea que en lo que es utils llama a este fromJson pero claro necesita su parametro correcto
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      // Se castea primero a 'num?' y luego a '.toInt()' para evitar errores si llega un número con decimales.
      id: (json['id'] as num?)?.toInt(),
      title: json['title']?.toString(),
      // Se castea a 'num?' y luego a '.toDouble()' para evitar fallos si el JSON envía un entero (ej. 10 en vez de 10.0).
      popularity: (json['popularity'] as num?)?.toDouble(),
      posterPath: json['poster_path']?.toString(),
      overview: json['overview']?.toString(),
      releaseDate: json['release_date']?.toString(),
      // Si el JSON trae 'isFavorite' se respeta; si viene null, se asigna false por defecto.
      isFavorite: (json['isFavorite'] as bool?) ?? false,
    );
  }

  // Convierte este objeto Movie en un mapa clave-valor compatible con formato JSON.
  // Es útil si en algún momento necesitas serializar el objeto a JSON (por ejemplo, para envío o caché).
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['popularity'] = popularity;
    data['poster_path'] = posterPath;
    data['id'] = id;
    data['title'] = title;
    data['overview'] = overview;
    data['release_date'] = releaseDate;
    data['isFavorite'] = isFavorite;
    return data;
  }
}