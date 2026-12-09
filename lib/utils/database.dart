import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:movies_drift/models/movie.dart';

// comando dart run build_runner build --delete-conflicting-outputs

//Debe ir esto si o si o sino el comando no sabe a donde aplicarlo 
part 'database.g.dart';

// Define la tabla 'movies' en SQLite usando Drift.
// Solo se insertarán aquí las películas que el usuario marque como favoritas,
// de modo que la presencia de una película en esta tabla indica que es favorita.
// Será usada por AppDatabase (en lib/utils/database.dart) y build_runner generará
// el código asociado en lib/utils/database.g.dart.
class Movies extends Table {

  //Si se tiene que autoincrementar 
  /*IntColumn get id => integer().autoIncrement()();*/


  // Columna entera para el ID de la película proveniente del JSON de la API.
  // El primer () llama a integer() y el segundo () construye/cierra la definición de la columna.
  IntColumn get id => integer()();

  // Columna de texto para el título de la película.
  // No lleva .nullable() porque toda película válida debería tener título.
  TextColumn get title => text()();

  // Columna decimal (REAL en SQLite, equivalente a double en Dart) para la popularidad.
  // Lleva .nullable() porque la API puede enviar este campo vacío/nulo en algún registro.
  RealColumn get popularity => real().nullable()();

  // Columna de texto para la ruta relativa del póster (luego se concatena con la URL base en la UI).
  // Es .nullable() por si la API no devuelve póster para alguna película.
  TextColumn get posterPath => text().nullable()();

  // Columna de texto para la sinopsis o resumen de la película.
  // Es .nullable() por si viene nula desde la API.
  TextColumn get overview => text().nullable()();

  // Columna de texto para la fecha de estreno (ej. "2026-05-15").
  // Es .nullable() porque puede no venir informada en algún elemento del JSON.
  TextColumn get releaseDate => text().nullable()();

  // Columna booleana que indica si la película es favorita.
  // .withDefault(const Constant(true)) asigna 'true' por defecto si no se especifica al insertar,
  // ya que se tomó la decisión de guardar en esta tabla únicamente películas favoritas.
  BoolColumn get isFavorite => boolean().withDefault(const Constant(true))();

  // Define 'id' como la clave primaria (primary key) de la tabla para evitar películas duplicadas.
  // No se usa .autoIncrement() porque el 'id' ya viene dado por la API en el JSON;
  // @override reemplaza la definición por defecto de Table y Set<Column> devuelve el conjunto de columnas clave.
  @override
  Set<Column> get primaryKey => {id};
}

//perezosa (lazy), es decir, solo cuando alguien realmente la necesita
//openConection() preparar y abrir el archivo físico de tu base de datos SQLite en el teléfono 

LazyDatabase openConection() {
  return LazyDatabase(() async {
    // Capturar la ruta de documentos de la app.
    //Pide al sistema operativo (Android / iOS) la carpeta de documentos privada de tu app (viene del paquete path_provider).
    final dbFolder = await getApplicationDocumentsDirectory();

    // Unir la ruta con el archivo de base de datos SQLite
    //osea se encaraga de solo unir lo que tiene dbFolder con el nombre de la base de datos
    // AQUI ES DONDE SE PONE EL NOMBRE DE LA BASE DE DATOS
    final file = File(p.join(dbFolder.path, 'movies_db.sqlite'));

    // Devolver la base de datos nativa.
    return NativeDatabase(file);
  });
}
//Aqui le dice que tablas toma como referencia a la base de datos si hubiera mas 
// tablas seria [Movies, Products, ...]
@DriftDatabase(tables: [Movies])  
//AppDatabase es el nombre de mi clase de base de datos la cual se instancia en UI
// se extiende del _$AppDatabase que se genera automaticamente
//la crea build_runner dentro de database.g.dart a partir de @DriftDatabase(tables: [Movies]).
// Al heredar de ella, tu AppDatabase ya trae listos métodos internos de Drift 
//como select(...), into(...), delete(...) y update(...).
class AppDatabase extends _$AppDatabase {
  //AppDatabase(): es el constructor sin parámetros de tu clase. 
  //Cuando en otro archivo escribes final db = AppDatabase();, se ejecuta este constructor.
  AppDatabase() : super(openConection());
  //"usa esta conexión (openConection()) para abrir y administrar mi base de datos SQLite" . 
  //Sin pasarle esa conexión a super(...), Drift no sabría dónde ni cómo abrir la base de datos.

  // SE PONE LA VERSION A LA CUAL ESTA LA BD, si se agrega o quita cosas se vuelve a actualizar
  @override
  int get schemaVersion => 1;


  //------------------HASTA AQUI SE PUEDE ESCRIBIR Y DE AHI GENERAR EL .G.DART CON EL COMANDO---------

  
  // Obtener todas las películas guardadas en la BD local.
  //Esto es la parte del READ 
  //Ahora esto se usa para cuando el usuario va a una zona especifica donde quiere ver 
  //las peliculas que tiene guardadas en favoritos
  Future<List<Movie>> getListMovies() async {
    //select aqui le dice consultar los regristos de la tabla movies
    //ese movies va en minuscula pq el .g lo crea
    // el select es equivalente a SELECT * FROM movies
    // se pone le .get para ejecutar la sonsulta y retornar los valores
    final rows = await select(movies).get();
    //map() de una lista (el que estás viendo)
    //Por cada elemento de la lista, ejecuta esta función y devuelve algo nuevo
    return rows.map(
          (row) => Movie(
            id: row.id,
            title: row.title,
            popularity: row.popularity,
            posterPath: row.posterPath,
            overview: row.overview,
            releaseDate: row.releaseDate,
            isFavorite: row.isFavorite,
          ),
//convierte el resultado de .map(...) en una List<Movie> real, que es lo que promete devolver getListMovies().
    ).toList();
  }

  // Insertar o actualizar una película en la BD local.
  //Se usa pq al momento de presionar el boton o icono de eso se tiene 
  //que insertar en los favoritos
  //Se usa int para implementar mediante ese valor
  //Se implementa el MoviesCompanion a raiz de class Movies extends Table
  // y MoviesCompanion una clase pensada específicamente para escribir o actualizar datos en la tabla Movies.
  Future<int> insertMovie(MoviesCompanion movieCompanion) async {
    //into es en que tabla voy a meter la informacion que es en movies
    //donde el .g.dart creo ese movies equivalente a INSERT INTO movies
    // insertOnConflictUpdate(movieCompanion) método que ejecuta
    // la escritura tomando los valores empaquetados en movieCompanion
    //donde si no existe id inserta la nueva pelicula pero si ya existe solo actualiuza el registro
    // en vez de lanzar un error por clave duplicada
    return await into(movies).insertOnConflictUpdate(movieCompanion);
  }

  // Eliminar una película por su id. de la tabla
  //recibe el id entero de la película a borrar (movieId), es asíncrono (async) y
  // promete devolver en el futuro un int (la cantidad de filas eliminadas en SQLite)
  Future<int> deleteMovieById(int movieId) async {
    //delete es equivalente a DELETE FROM movies
    //.. es el operador de cascada en Dart. Permite encadenar un filtro where(...) después de delete(movies).
    //Aquí tbl representa cada fila/tabla en la consulta, tbl.id es la columna id de Movies, 
    //y .equals(movieId) comprueba si coincide con el ID recibido.
    //.go(): ejecuta realmente la sentencia DELETE en la base de datos. 
    //Sin .go(), la consulta solo queda armada y no borra nada.
    return await (delete(movies)..where((tbl) => tbl.id.equals(movieId))).go();
  }

  // Verificar si una película está guardada en favoritos.
  //recibe el id entero de una película (movieId), es asíncrono (async) 
  //y devuelve en el futuro un booleano (true si está en favoritos, false si no).
  Future<bool> isMovieFavorite(int movieId) async {
    //select(movies): consulta la tabla movies
    final row = await (select(movies)
    //usando cascada (..), filtra la consulta para buscar solo la fila cuya columna id sea igual a movieId.
          ..where((tbl) => tbl.id.equals(movieId)))
          //Si encuentra 1 fila con ese id, devuelve ese registro (row).
          // Si no encuentra ninguna fila, en vez de lanzar un error por no hallar resultados, devuelve null.
        .getSingleOrNull();
    return row != null;
  }
}
