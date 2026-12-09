// Importa el paquete principal de Flutter para usar widgets de Material Design (Scaffold, AppBar, Botones, etc.).
import 'package:flutter/material.dart';

// Importa la pantalla FavoriteList donde se muestran y borran las películas guardadas en favoritos.
import 'package:movies_drift/UI/favorite_list.dart';

// Importa la pantalla MovieList (y MovieRow) donde se cargan y muestran las películas desde la API.
import 'package:movies_drift/UI/movie_list.dart';

// Importa la clase AppDatabase para manejar la base de datos local SQLite con Drift.
import 'package:movies_drift/utils/database.dart';

// Declara HomeScreen como un StatefulWidget (un widget que puede cambiar su apariencia/estado en pantalla).
class HomeScreen extends StatefulWidget {
  // Constructor constante de HomeScreen; 'super.key' pasa la clave opcional al widget padre.
  const HomeScreen({super.key});

  // Crea y devuelve el objeto State (_HomeScreenState) que guardará los datos cambiantes de esta pantalla.
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Clase privada que guarda el estado interno y dibuja la interfaz de HomeScreen.
class _HomeScreenState extends State<HomeScreen> {
  // Crea UNA SOLA instancia de AppDatabase para toda la app y la guarda en '_db'.
  // 'final' significa que la referencia a esta base de datos no se reasignará por otra distinta.
  final AppDatabase _db = AppDatabase();

  // Variable booleana que decide si se muestra la portada de branding inicial (true) o ya entramos a una lista (false).
  bool _showHomeBranding = true;

  // Variable entera que guarda qué pestaña está activa: 0 significa 'Mostrar' y 1 significa 'Favoritos'.
  int _selectedIndex = 0;

  // Método auxiliar que arma y devuelve la vista de portada (imagen/ícono de branding + botones Mostrar y Favoritos).
  Widget _buildBrandingView() {
    // 'Center' centra a su hijo tanto horizontal como verticalmente dentro del espacio disponible.
    return Center(
      // 'Padding' agrega un margen interior de 24 píxeles en los cuatro lados para que no pegue a los bordes.
      child: Padding(
        padding: const EdgeInsets.all(24),
        // 'Column' apila sus hijos uno debajo de otro en dirección vertical.
        child: Column(
          // Alinea los hijos de la columna centrados en el eje vertical.
          mainAxisAlignment: MainAxisAlignment.center,
          // Lista de widgets que irán apilados dentro de la Column.
          children: [
            // Muestra un ícono grande de cine como imagen de branding inicial (puedes cambiarlo por Image.asset si tienes archivo PNG).
            const Icon(
              // Nombre del ícono predefinido en Material Icons.
              Icons.movie_filter,
              // Tamaño del ícono en píxeles lógicos.
              size: 110,
              // Color morado profundo para el ícono.
              color: Colors.deepPurple,
            ),
            // 'SizedBox' crea un espacio vacío vertical de 16 píxeles entre el ícono y el título.
            const SizedBox(height: 16),
            // Widget de texto que muestra el nombre de la aplicación en la portada.
            const Text(
              // Texto visible en pantalla.
              'Movies Drift',
              // Estilo visual del texto: tamaño 26 y negrita ('FontWeight.bold').
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            // Espacio vacío vertical de 28 píxeles antes del primer botón.
            const SizedBox(height: 28),
            // Botón elevado (con relleno y sombra) que lleva a la sección 'Mostrar'.
            ElevatedButton.icon(
              // Ícono que aparece a la izquierda del texto dentro del botón.
              icon: const Icon(Icons.movie),
              // Etiqueta de texto que dice 'Mostrar'.
              label: const Text('Mostrar'),
              // Función que se ejecuta cuando el usuario toca este botón.
              onPressed: () {
                // 'setState' avisa a Flutter que cambió el estado para volver a dibujar la pantalla.
                setState(() {
                  // Oculta la portada de branding porque el usuario ya eligió entrar a una sección.
                  _showHomeBranding = false;
                  // Selecciona el índice 0, que corresponde a 'Mostrar' (MovieList).
                  _selectedIndex = 0;
                });
              },
            ),
            // Espacio vacío vertical de 12 píxeles entre el botón 'Mostrar' y el botón 'Favoritos'.
            const SizedBox(height: 12),
            // Botón con borde (sin relleno sólido) que lleva a la sección 'Favoritos'.
            OutlinedButton.icon(
              // Ícono de corazón que acompaña al texto del botón.
              icon: const Icon(Icons.favorite),
              // Etiqueta de texto que dice 'Favoritos'.
              label: const Text('Favoritos'),
              // Función que se ejecuta cuando el usuario toca este botón.
              onPressed: () {
                // Pide a Flutter que redibuje la pantalla con los nuevos valores de estado.
                setState(() {
                  // Oculta la portada de branding para mostrar la sección elegida.
                  _showHomeBranding = false;
                  // Selecciona el índice 1, que corresponde a 'Favoritos' (FavoriteList).
                  _selectedIndex = 1;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // Método 'build' obligatorio en todo State: describe cómo se ve este widget en este momento.
  @override
  Widget build(BuildContext context) {
    // 'Scaffold' da la estructura base de una pantalla Material (barra superior, cuerpo y barra inferior).
    return Scaffold(
      // Barra superior de la pantalla.
      appBar: AppBar(
        // Título de la barra superior: si estamos en branding dice 'Inicio'; si no, 'Mostrar' o 'Favoritos'.
        title: Text(
          // Primera condición: ¿estamos mostrando la portada de branding?
          _showHomeBranding
              // Si es true, el título de la barra superior es 'Inicio'.
              ? 'Inicio'
              // Si es false, revisamos '_selectedIndex': si es 0 dice 'Mostrar', si no dice 'Favoritos'.
              : (_selectedIndex == 0 ? 'Mostrar' : 'Favoritos'),
        ),
      ),
      // Cuerpo principal de la pantalla (el área entre el AppBar y el fondo/barra inferior).
      body: _showHomeBranding
          // Si '_showHomeBranding' es true, dibuja la portada de branding con los dos botones.
          ? _buildBrandingView()
          // Si '_showHomeBranding' es false, revisa '_selectedIndex':
          : (_selectedIndex == 0
              // Si '_selectedIndex == 0', crea MovieList y le pasa la única base de datos '_db'.
              ? MovieList(db: _db)
              // Si '_selectedIndex != 0' (es 1), crea FavoriteList y también le pasa '_db'.
              : FavoriteList(
                  // 'ValueKey' con el índice ayuda a que se refresque al cambiar a esta pestaña.
                  key: ValueKey('fav_$_selectedIndex'),
                  // Pasa la misma instancia de base de datos '_db' para leer/borrar favoritos.
                  db: _db,
                )),
      // Barra de navegación inferior: si '_showHomeBranding' es true ponemos 'null' para ocultarla y evitar duplicar botones.
      bottomNavigationBar: _showHomeBranding
          // Al valer 'null', Flutter no dibuja ninguna barra inferior mientras estás en la portada 'Inicio'.
          ? null
          // Cuando ya saliste de la portada ('_showHomeBranding' es false), dibuja la barra inferior.
          : BottomNavigationBar(
              // Marca visualmente como activa la pestaña indicada por '_selectedIndex' (0 o 1).
              currentIndex: _selectedIndex,
              // Se ejecuta cuando el usuario toca un ícono/etiqueta de la barra inferior, recibiendo su 'index'.
              onTap: (int index) {
                // Actualiza el estado para cambiar de pestaña y redibujar el 'body'.
                setState(() {
                  // Asegura que la portada de branding siga oculta.
                  _showHomeBranding = false;
                  // Guarda la nueva pestaña tocada (0 para Mostrar, 1 para Favoritos).
                  _selectedIndex = index;
                });
              },
              // Lista de elementos (pestañas) que aparecen en la barra inferior.
              items: const [
                // Primera pestaña (índice 0): Mostrar.
                BottomNavigationBarItem(
                  // Ícono de película para esta pestaña.
                  icon: Icon(Icons.movie),
                  // Texto debajo del ícono.
                  label: 'Mostrar',
                ),
                // Segunda pestaña (índice 1): Favoritos.
                BottomNavigationBarItem(
                  // Ícono de corazón para esta pestaña.
                  icon: Icon(Icons.favorite),
                  // Texto debajo del ícono.
                  label: 'Favoritos',
                ),
              ],
            ),
    );
  }
}