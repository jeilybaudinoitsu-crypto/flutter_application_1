import 'package:flutter/material.dart';

// La función principal que inicia la aplicación Flutter.
void main() {
  runApp(const MyApp());
}

// MyApp es el widget raíz de nuestra aplicación. Es un StatelessWidget porque
// su configuración principal (como el tema) no cambia durante la ejecución.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Título de la aplicación, utilizado por el sistema operativo.
      title: 'Lista de Tareas',
      // Desactivamos la etiqueta de "Debug" en la esquina superior derecha.
      debugShowCheckedModeBanner: false,
      // Definimos el tema global de la aplicación, enfocándonos en colores morados.
      theme: ThemeData(
        // ColorScheme.fromSeed genera una paleta de colores coherente a partir de un color base.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true, // Habilitamos los diseños de Material Design 3.
        // Personalizamos el tema de la AppBar globalmente.
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        // Personalizamos el botón flotante globalmente.
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white,
        ),
      ),
      // Establecemos la pantalla principal de la aplicación.
      home: const TodoListScreen(),
    );
  }
}

// Una clase simple para representar una tarea individual.
class TodoItem {
  String title; // El texto descriptivo de la tarea.
  bool isDone;  // Indica si la tarea ha sido completada o no.

  TodoItem({required this.title, this.isDone = false});
}

// La pantalla principal que muestra la lista de tareas. Es un StatefulWidget
// porque necesita mantener y actualizar su propio estado (la lista de tareas).
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

// La clase que contiene el estado para TodoListScreen.
class _TodoListScreenState extends State<TodoListScreen> {
  // Esta es nuestra lista de tareas. Es la fuente de la verdad para nuestra UI.
  final List<TodoItem> _todos = [];
  
  // Controlador para el campo de texto, nos permite leer lo que el usuario escribe.
  final TextEditingController _textFieldController = TextEditingController();

  // Función para agregar una nueva tarea a la lista.
  void _addTodoItem(String title) {
    // Si el texto está vacío, no hacemos nada.
    if (title.trim().isEmpty) return; 

    // setState es crucial. Le dice a Flutter que el estado ha cambiado y
    // que la UI debe ser redibujada para reflejar este cambio.
    setState(() {
      _todos.add(TodoItem(title: title.trim()));
    });
    // Limpiamos el campo de texto después de agregar la tarea.
    _textFieldController.clear();
  }

  // Función para alternar el estado de completado de una tarea.
  void _toggleTodoItem(int index) {
    setState(() {
      // Invertimos el valor actual de isDone.
      _todos[index].isDone = !_todos[index].isDone;
    });
  }

  // Función para eliminar una tarea de la lista.
  void _deleteTodoItem(int index) {
    setState(() {
      _todos.removeAt(index);
    });
  }

  // Función que muestra un cuadro de diálogo para ingresar una nueva tarea.
  Future<void> _displayDialog(BuildContext context) async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar nueva tarea', style: TextStyle(color: Colors.deepPurple)),
          content: TextField(
            controller: _textFieldController,
            decoration: const InputDecoration(
              hintText: "Ej. Comprar leche",
              // Decoración enfocada en tonos morados
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.deepPurple),
              ),
            ),
            // Esto permite que al presionar "Enter" en el teclado también se agregue la tarea
            onSubmitted: (value) {
                _addTodoItem(value);
                Navigator.of(context).pop();
            },
          ),
          actions: <Widget>[
            // Botón para cancelar
            TextButton(
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
              onPressed: () {
                Navigator.of(context).pop(); // Cierra el diálogo
                _textFieldController.clear(); // Limpia el texto
              },
            ),
            // Botón para agregar
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('Agregar'),
              onPressed: () {
                _addTodoItem(_textFieldController.text);
                Navigator.of(context).pop(); // Cierra el diálogo después de agregar
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tareas'),
      ),
      // El cuerpo principal es una lista que construye elementos bajo demanda.
      body: _todos.isEmpty 
          // Si la lista está vacía, mostramos un mensaje amigable.
          ? const Center(
              child: Text(
                '¡No tienes tareas pendientes!\nPresiona el botón + para agregar una.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          // Si hay tareas, mostramos un ListView.
          : ListView.builder(
              itemCount: _todos.length, // El número de elementos en la lista.
              itemBuilder: (context, index) {
                final todo = _todos[index];
                
                // Construimos un ListTile para cada tarea.
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  elevation: 2,
                  child: ListTile(
                    // Un checkbox a la izquierda para marcar/desmarcar
                    leading: Checkbox(
                      value: todo.isDone,
                      onChanged: (bool? value) {
                        _toggleTodoItem(index);
                      },
                      activeColor: Colors.deepPurple, // Color del checkbox marcado
                    ),
                    // El título de la tarea, tachado y gris si está completada.
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        decoration: todo.isDone ? TextDecoration.lineThrough : null,
                        color: todo.isDone ? Colors.grey : Colors.black87,
                      ),
                    ),
                    // Un botón de papelera a la derecha para eliminar la tarea.
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () {
                        _deleteTodoItem(index);
                      },
                    ),
                  ),
                );
              },
            ),
      // El botón flotante en la esquina inferior derecha.
      floatingActionButton: FloatingActionButton(
        onPressed: () => _displayDialog(context),
        tooltip: 'Agregar Tarea',
        child: const Icon(Icons.add),
      ),
    );
  }
}