import 'package:flutter/material.dart';

import 'package:movies_drift/UI/movie_detail.dart';
import 'package:movies_drift/models/movie.dart';
import 'package:movies_drift/utils/database.dart';

class FavoriteList extends StatefulWidget {
  final AppDatabase db;

  const FavoriteList({
    super.key,
    required this.db,
  });

  @override
  State<FavoriteList> createState() => _FavoriteListState();
}

class _FavoriteListState extends State<FavoriteList> {
  final String _imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  List<Movie> _favorites = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final List<Movie> favs = await widget.db.getListMovies();
    if (!mounted) return;
    setState(() {
      _favorites = favs;
      _loading = false;
    });
  }

  Future<void> _removeFavorite(int index) async {
    final Movie movie = _favorites[index];
    setState(() {
      _favorites.removeAt(index);
    });
    if (movie.id != null) {
      await widget.db.deleteMovieById(movie.id!);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${movie.title ?? 'Película'} eliminada de favoritos')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Devuelve directamente el cuerpo (sin Scaffold ni AppBar).
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_favorites.isEmpty) {
      return const Center(child: Text('No tienes películas favoritas'));
    }

    return ListView.builder(
      itemCount: _favorites.length,
      itemBuilder: (context, index) {
        final Movie movie = _favorites[index];
        final String posterUrl = '$_imageBaseUrl${movie.posterPath ?? ''}';

        return Dismissible(
          key: ValueKey(movie.id ?? index),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => _removeFavorite(index),
          child: Card(
            child: ListTile(
              leading: movie.posterPath != null
                  ? Image.network(
                      posterUrl,
                      width: 50,
                      height: 75,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.movie),
                    )
                  : const Icon(Icons.movie),
              title: Text(movie.title ?? ''),
              subtitle: Text(
                movie.overview ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => MovieDetail(
                      movie: movie,
                      db: widget.db,
                    ),
                  ),
                ).then((_) => _loadFavorites());
              },
            ),
          ),
        );
      },
    );
  }
}