import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 

class Carritop extends StatefulWidget {
  static List<Map<String, dynamic>> items = [];

  static void agregar(Map<String, dynamic> producto) {
    items.add(producto);
  }

  const Carritop({super.key});

  @override
  State<Carritop> createState() => _CarritopState();
}

class _CarritopState extends State<Carritop> {
  // Nueva función para enviar los pedidos
  Future<void> _enviarPedido() async {
    final url = Uri.parse('http://127.0.0.1:5000/finalizar-pedido');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({"productos": Carritop.items}),
      );

      if (response.statusCode == 200 && mounted) {
        setState(() {
          Carritop.items.clear();
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Pedido confirmado con éxito")),
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mi Carrito"),
        backgroundColor: Colors.blue.shade800,
      ),
      body: Carritop.items.isEmpty
          ? const Center(child: Text("Tu carrito está vacío"))
          : ListView.builder(
              itemCount: Carritop.items.length,
              itemBuilder: (context, index) {
                final producto = Carritop.items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.shopping_bag, color: Colors.blue),
                    title: Text(producto['titulo'] ?? 'Sin nombre'),
                    subtitle: Text("\$${producto['precio'] ?? '0'}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          Carritop.items.removeAt(index);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
      // --- BOTÓN AGREGADO AQUÍ ---
      bottomNavigationBar: Carritop.items.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800),
                onPressed: _enviarPedido,
                child: const Text("Confirmar Pedido", style: TextStyle(color: Colors.white)),
              ),
            ),
    );
  }
}