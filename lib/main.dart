import 'package:flutter/material.dart'; // Importa los widgets y temas de Material Design en Flutter.

import 'UI/home_screen.dart'; // Importa la pantalla principal MovieList para cargarla al iniciar la app.

/// Punto de entrada principal de la aplicación.
/// Es lo primero que ejecuta Dart/Flutter al arrancar el proyecto.
void main() {
  // Inicia el árbol de widgets de Flutter pasando la aplicación raíz MyApp.
  runApp(const MyApp());
}

/// Widget raíz de la aplicación.
/// Configura MaterialApp (título, tema visual) y define qué pantalla se abre primero.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Título general de la aplicación.
      title: 'Movies Drift',
      // Configuración visual básica con Material 3.
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Pantalla inicial que se muestra al abrir la app: llama a MovieList (en lib/UI/movie_list.dart).
      home: const HomeScreen(),
    );
  }
}