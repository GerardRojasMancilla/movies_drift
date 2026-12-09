//Esos paquete se agreagnar para que trabaje bien drift 
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' as drift; // Permite usar drift.Value(...) al crear MoviesCompanion.
//estos se pone pq junta el http con el db
import 'package:movies_drift/models/movie.dart';
import 'package:movies_drift/utils/database.dart';
import 'package:movies_drift/utils/http_helper.dart';

//esto se pone pq trabajara con otra pantalla que en este caso es detalles
import 'package:movies_drift/UI/movie_detail.dart';

class MovieList extends StatefulWidget {
  final AppDatabase db;

  const MovieList({
    super.key,
    required this.db,
  });

  @override
  State<MovieList> createState() => _MovieListState();
}


/// Pantalla principal que carga las películas desde la API y muestra cada fila.
/// Se llama como pantalla inicial en lib/main.dart.
class _MovieListState extends State<MovieList> {

  // Instancia del helper HTTP para consultar la API de películas.
  final HttpHelper _helper = HttpHelper();
  // Instancia de la base de datos local con Drift para gestionar favoritos.
  //SE COMENTO PQ AHORA HOME SCREEN SERA ELE EJCUTOR PRINCIPAL DE TODO
  //final AppDatabase _db = AppDatabase();  

  //// Lista de películas cargadas desde la API.
  List<Movie> _movies = [];

  // Página actual para consultar en la API.
  int _page = 1;

  // Indica si aún está cargando.
  bool _loading = true;

  @override
  void initState(){
    super.initState();
    // Carga la primera página de películas al abrir la pantalla.
    _loadMovies();
  }

  //Obtiene las películas de la API y actualiza el estado de la pantalla.
  // Se llama desde initState() al iniciar MovieList.
  Future<void> _loadMovies() async {
    //aqui es donde se hizo una instacia con _helper donde se uso el getUpcoming de la clase 
    //donde me retorna los datos en una lista
    //fetched es traido
    final List<Movie> fetched = await _helper.getUpcoming(_page.toString());
    // Verifica si el widget sigue montado en el árbol de widgets antes de tocar el estado;
    // si el usuario ya salió de la pantalla mientras cargaba, 'return' evita llamar a setState en un widget muerto.
    if (!mounted) return;

    // Notifica a Flutter que cambiaron los datos para que vuelva a ejecutar build() y pinte la lista.
    setState(() {
      _movies = fetched;
      _loading = false;
    });  
  }

  @override
  //El metodo build(BuildContext context) es el que dibuja toda la interfaz visual de la pantalla MovieList
  // por ello cada vez que inicia o cada vez que llamas a setState(...).
  Widget build(BuildContext context) {
    // Operador ternario (condición ? siEsTrue : siEsFalse):
    // Si _loading es true, muestra una ruedita de carga centrada;
    // si _loading es false, dibuja la lista dinámica con ListView.builder.
    return _loading ? const Center(child: CircularProgressIndicator())
      : 
      //si _loading es false entonces ejecuta esto
      ListView.builder(
        // Indica cuántos elementos en total tendrá la lista desplazable.
        itemCount: _movies.length,
        // Función que Flutter ejecuta solo para los elementos visibles en pantalla,
        // entregando la posición actual en 'index' (0, 1, 2, ...).
        itemBuilder: (BuildContext context, int index){
          // Crea y devuelve un widget del MovieRow pasándole la película de esa posición
          // y la referencia de la base de datos Drift (_db) para manejar sus favoritos.
          //MovieRow(...): llama al constructor de tu widget MovieRow (una fila/tarjeta por película).
          //esa línea construye e instancia el widget MovieRow
          return MovieRow(movie: _movies[index], db: widget.db);

          //return ...: le entrega ese widget MovieRow ya armado a ListView.builder para que lo pinte en pantalla.
        }
      );
  }
}


/// Fila de película: muestra póster, título, sinopsis breve y botón de favorito.
/// Es llamada desde ListView.builder en _MovieListState.
class MovieRow extends StatefulWidget {
  
  // Datos inmutables que este widget recibe desde afuera al crearse.
  final Movie movie;
  final AppDatabase db;

  // Constructor constante con parámetros nombrados obligatorios ('required').
  // Se llama desde ListView.builder en MovieList: MovieRow(movie: _movies[index], db: widget.db).
  const MovieRow({
    super.key,
    required this.movie,
    required this.db,
  });

  @override
  State<MovieRow> createState() => _MovieRowState();
}

class _MovieRowState extends State<MovieRow> {

  // URL base de imágenes (ajustar según el enunciado o API del examen).
  // Prefijo de URL de imágenes para completar 'posterPath' (ajustar según la API del examen).
  final String _imageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  // Estado local que indica si esta película está guardada en favoritos (inicia en false por defecto).
  bool _favorite = false;

  @override
  void initState() {
    super.initState();
    // Dispara la consulta a Drift para saber si esta película ya estaba guardada como favorita.
    _checkFavorite();
  }

  // Consulta en la base de datos Drift si existe la película por su 'id' y actualiza la UI.
  // Se llama desde initState() y al volver desde MovieDetail.
  Future<void> _checkFavorite() async {
    // Si la película no tiene 'id', no se puede buscar en la tabla 'movies' y sale sin hacer nada.
    if (widget.movie.id == null) return;
    // aqui la palabra widget propio de dart 
    //Pregunta a Drift ('isMovieFavorite') si el id existe en la tabla de favoritos ('await' espera la respuesta).
    //El ! en Dart se llama null assertion operator.
    //Confío en que id NO es null aqui
    final bool fav = await widget.db.isMovieFavorite(widget.movie.id!);
    // Guarda de seguridad: si la fila ya fue desmontada mientras esperaba a Drift, no llama a setState.
    if (!mounted) return;
    // Actualiza '_favorite' y 'widget.movie.isFavorite' y redibuja el ícono de favorito de esta fila.
    setState(() {
      //(estado local del widget de la fila): es la variable 
      //booleana privada de _MovieRowState que decide en su build()
      // si el botón de favorito se ve activo/marcado
      _favorite = fav;
      //(propiedad del modelo Movie): actualiza el campo isFavorite dentro del objeto Movie que esta fila recibió.
      widget.movie.isFavorite = fav;
    });
  }

  /// Convierte un objeto Movie en MoviesCompanion para insertarlo/actualizarlo en Drift.
  /// MoviesCompanion Esto viene del archivo .g.dart
  /// función auxiliar que transforma tu modelo de Dart Movie en un objeto MoviesCompanion,
  ///  que es el formato que Drift necesita para insertar o actualizar un registro en la tabla Movies.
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

  /// Guarda o elimina la película en Drift al pulsar el ícono de favorito.
  Future<void> _onFavoritePressed() async {
    // Guarda de seguridad: si la película no tiene 'id', no se puede borrar ni guardar en Drift.
    if (widget.movie.id == null) return;
    // Si '_favorite' es true, significa que ya estaba guardada y ahora se quiere quitar de favoritos.
    if (_favorite) {
      await widget.db.deleteMovieById(widget.movie.id!);
    } else {
      // Si '_favorite' es false, convierte 'widget.movie' a 'MoviesCompanion' y la inserta en Drift.
      await widget.db.insertMovie(_toCompanion(widget.movie));
    }

    // Actualiza el estado local y del modelo para que la UI redibuje el ícono de inmediato.
    setState(() {
      // Invierte el booleano ('!'): si era true pasa a false, y si era false pasa a true.
      _favorite = !_favorite;
      // Mantiene sincronizado el campo 'isFavorite' del objeto 'Movie'.
      widget.movie.isFavorite = _favorite;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Arma la URL completa de la imagen concatenando la base con posterPath (o '' si es null).
    final String posterUrl = '$_imageBaseUrl${widget.movie.posterPath ?? ''}';

    // Envuelve la fila en un Card para darle borde/elevación visual tipo tarjeta.
    return Card(
      // ListTile organiza una fila estándar con izquierda (leading), centro y derecha (trailing).
      child: ListTile(
        // 'leading': widget a la izquierda (póster de la película o ícono de respaldo).
        //Aqui hay uso del ampersan
        leading: widget.movie.posterPath != null
        // Si hay ruta de imagen, descarga y muestra la foto desde internet.
            ? Image.network(
                posterUrl,
                width: 50,
                height: 75,
                // 'BoxFit.cover' llena el recuadro 50x75 recortando lo que sobre sin deformar.
                fit: BoxFit.cover,
                // Si falla la descarga de la imagen (sin red o URL rota), muestra un ícono de película.
                errorBuilder: (_, __, ___) => const Icon(Icons.movie),
              )
            // Si 'posterPath' es null, muestra directamente el ícono de película.
            : const Icon(Icons.movie),
        // 'title': título principal de la película (o '' si viene null).
        title: Text(widget.movie.title ?? ''),
        //'subtitle': sinopsis de la película, limitada a 2 líneas con '...' si es más larga.
        subtitle: Text(
          widget.movie.overview ?? '',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        // 'trailing': botón a la derecha de la fila para marcar/desmarcar favorito.
        trailing: IconButton(
          icon: Icon(
            Icons.favorite,
            color: _favorite ? Colors.red : Colors.grey,
          ),
          onPressed: _onFavoritePressed,
        ),
        // 'onTap': qué pasa al tocar cualquier otra parte de la fila.  
        onTap: () {
          // Empuja ('push') la pantalla MovieDetail encima de MovieList en la pila de navegación.
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MovieDetail(
                movie: widget.movie,
                db: widget.db,
              ),
            ),
            // '.then((_) => _checkFavorite())' corre cuando regresas de MovieDetail,
            // por si cambiaste el favorito allá dentro y hay que refrescar el ícono aquí.
            //cuando termine de cerrarse MovieDetail, ejecuta _checkFavorite()
          ).then((_) => _checkFavorite());
        },
      ),
    );
  }
}





/*

- MovieList es la pantalla principal: se abre desde main.dart (home: const MovieList()).
 Ella misma crea _helper = HttpHelper() y _db = AppDatabase() y carga _movies.


- MovieRow es una sola fila de la lista: se crea muchas veces dentro de ListView.builder 
(una por cada película). Cada fila necesita saber qué película le toca pintar (movie) 
y qué base de datos usar (db) para consultar o guardar favoritos.


-MovieRow tiene variables dentro de su constructor (required this.movie, required this.db)
porque es un widget hijo reutilizable que no sabe por sí solo qué película mostrar ni cómo hablar 
con la base de datos si no se lo pasan desde afuera (MovieList).

-ListTile es un widget prearmado de Material Design pensado para una fila horizontal 
con zonas fijas: izquierda (leading), centro (title y subtitle) y derecha (trailing).


*/


/*
Si requiere que sea vertical en el _MovieRowState que pasaria as er _MovieColumnState

@override
Widget build(BuildContext context) {
  final String posterUrl = '$_imageBaseUrl${widget.movie.posterPath ?? ''}';

  return Card(
    child: InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MovieDetail(
              movie: widget.movie,
              db: widget.db,
            ),
          ),
        ).then((_) => _checkFavorite());
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        // 'Column' apila los elementos uno debajo del otro (en vertical).
        child: Column(
          // Alinea los hijos a la izquierda (o usa CrossAxisAlignment.stretch para que ocupen todo el ancho).
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Arriba: imagen (puedes hacerla más ancha si va en vertical).
            if (widget.movie.posterPath != null)
              Image.network(
                posterUrl,
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.movie, size: 60),
              )
            else
              const Icon(Icons.movie, size: 60),

            const SizedBox(height: 8),

            // 2. Debajo de la imagen: título + botón de favorito en una fila pequeña (Row).
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.movie.title ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.favorite,
                    color: _favorite ? Colors.red : Colors.grey,
                  ),
                  onPressed: _onFavoritePressed,
                ),
              ],
            ),

            // 3. Debajo del título: sinopsis.
            Text(
              widget.movie.overview ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}

 */