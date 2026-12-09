import 'package:drift/drift.dart' as drift; // Para usar drift.Value(...) al crear MoviesCompanion.
import 'package:flutter/material.dart'; // Widgets básicos de Flutter.

import 'package:movies_drift/models/movie.dart'; // Modelo Movie.
import 'package:movies_drift/utils/database.dart'; // Base de datos Drift.

/// Pantalla de detalle de una película seleccionada.
/// Se llama desde onTap en MovieRow (lib/UI/movie_list.dart).
class MovieDetail extends StatefulWidget {
  // Datos inmutables que este widget recibe desde afuera al crearse.
  final Movie movie;
  final AppDatabase db;
  // Constructor con parámetros requeridos: al navegar aquí desde MovieRow, siempre se pasan ambos.
  const MovieDetail({
    super.key,
    required this.movie,
    required this.db,
  });

  @override
  State<MovieDetail> createState() => _MovieDetailState();
}

class _MovieDetailState extends State<MovieDetail> {
  // URL base de imágenes (ajustar según el enunciado o API del examen).
  final String _imageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  // Estado local del favorito.
  // 'late' indica a Dart que '_favorite' se inicializará antes de usarse (en initState),
  // aunque al declarar la variable aún no tenga un valor asignado.
  late bool _favorite;

  @override
  void initState() {
    super.initState();
    // Toma el valor inicial que ya traía 'widget.movie.isFavorite' para tener un estado inmediato.
    _favorite = widget.movie.isFavorite;
    // Consulta de forma asíncrona en Drift si realmente está guardada en la tabla 'movies'.
    _checkFavorite();
  }

  /// Consulta en Drift el estado actual de favorito de la película.
  Future<void> _checkFavorite() async {
    if (widget.movie.id == null) return;
    final bool fav = await widget.db.isMovieFavorite(widget.movie.id!);
    if (!mounted) return;
    setState(() {
      _favorite = fav;
      widget.movie.isFavorite = fav;
    });
  }

  /// Convierte Movie a MoviesCompanion para guardar en Drift.
  MoviesCompanion _toCompanion(Movie movie) {
    return MoviesCompanion(
      id: drift.Value(movie.id!),
      title: drift.Value(movie.title ?? ''),
      popularity: drift.Value(movie.popularity),
      posterPath: drift.Value(movie.posterPath),
      overview: drift.Value(movie.overview),
      releaseDate: drift.Value(movie.releaseDate),
      isFavorite: const drift.Value(true),
    );
  }

  /// Inserta o elimina de favoritos en Drift.
  Future<void> _toggleFavorite() async {
    if (widget.movie.id == null) return;

    if (_favorite) {
      await widget.db.deleteMovieById(widget.movie.id!);
    } else {
      await widget.db.insertMovie(_toCompanion(widget.movie));
    }

    setState(() {
      _favorite = !_favorite;
      // Se usa 'widget.' porque 'movie' está declarada en la clase MovieDetail (StatefulWidget) y no localmente dentro de _MovieDetailState.
      widget.movie.isFavorite = _favorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String posterUrl = '$_imageBaseUrl${widget.movie.posterPath ?? ''}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title ?? 'Detalle'),
        //actions es una propiedad que recibe una lista de widgets (List<Widget>?)
        // y los coloca en la esquina superior derecha de la barra superior (justo después del title).
        actions: [
          //botón con forma de ícono, listo para recibir un toque.
          IconButton(
            icon: Icon(
              Icons.favorite,
              color: _favorite ? Colors.red : Colors.grey,
            ),
            //llama a la funcion de arriba 
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      // SingleChildScrollView es por si la ifnormacion es muy extensa solo se hace scroll
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.movie.posterPath != null)
              Center(
                child: Image.network(
                  posterUrl,
                  height: 260,
                  fit: BoxFit.cover,
                  // por si hay algun error me devuelv el icono generico de movie
                  errorBuilder: (_, __, ___) => const Icon(Icons.movie, size: 120),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              widget.movie.title ?? '',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Estreno: ${widget.movie.releaseDate ?? ''}'),
            Text('Popularidad: ${widget.movie.popularity ?? 0}'),
            const SizedBox(height: 12),
            Text(widget.movie.overview ?? ''),
          ],
        ),
      ),
    );
  }
}