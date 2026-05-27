import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class MisPedidos extends StatefulWidget {
  const MisPedidos({super.key});

  @override
  State<MisPedidos> createState() => _MisPedidosState();
}

class _MisPedidosState extends State<MisPedidos> {
  List pedidos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPedidos();
  }

  Future<void> fetchPedidos() async {
    // Usamos el ID 1 como ejemplo
    final url = Uri.parse('http://127.0.0.1:5000/mis-pedidos/1');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          pedidos = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Pedidos"),
        backgroundColor: Colors.blue.shade800,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : pedidos.isEmpty
              ? const Center(child: Text("Aún no has realizado pedidos"))
              : ListView.builder(
                  itemCount: pedidos.length,
                  itemBuilder: (context, index) {
                    final pedido = pedidos[index];
                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long, color: Colors.blue),
                        title: Text("Pedido #${pedido['id_pedido']}"),
                        subtitle: Text("Fecha: ${pedido['fecha']}\nProductos: ${pedido['items']}"),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text("\$${pedido['total']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                            Text(pedido['estado'], style: const TextStyle(color: Colors.orange, fontSize: 10)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}