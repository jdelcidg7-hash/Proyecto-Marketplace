import 'package:flutter/material.dart';

class CatalogoPantalla extends StatefulWidget {
  final String rol;
  const CatalogoPantalla({super.key, required this.rol});

  @override
  State<CatalogoPantalla> createState() => _CatalogoPantallaState();
}

class _CatalogoPantallaState extends State<CatalogoPantalla> {
  String _categoriaSeleccionada = "Todos";
  final List<String> _categorias = ["Todos", "Tecnologia", "Ropa", "Libros", "Comida", "Servicios", "Otros"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Catálogo")),
      body: Column(
        children: [
          // Barra de Filtros
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: _categorias.map((cat) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: _categoriaSeleccionada == cat,
                  onSelected: (selected) {
                    setState(() { _categoriaSeleccionada = cat; });
                  },
                ),
              )).toList(),
            ),
          ),
          // Lista de Productos
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                return Card(
                  child: Column(
                    children: [
                      const Expanded(child: Icon(Icons.shopping_bag, size: 50, color: Colors.blue)),
                      Text("Producto ${index + 1}"),
                      if (widget.rol == 'Administrador')
                        TextButton(onPressed: () {}, child: const Text("Editar")),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}