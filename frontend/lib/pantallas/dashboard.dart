import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'vender.dart';
import 'carritop.dart'; 
import 'pedidos.dart'; 

class Dashboard extends StatefulWidget {
  final String rol;
  const Dashboard({super.key, required this.rol});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  List productos = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProductos();
  }

  Future<void> fetchProductos() async {
    final url = Uri.parse('http://127.0.0.1:5000/productos');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          productos = json.decode(utf8.decode(response.bodyBytes));
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error al conectar: $e");
      setState(() => isLoading = false);
    }
  }

  Future<void> _procesarCompra(Map<String, dynamic> producto) async {
    final url = Uri.parse('http://127.0.0.1:5000/pedidos');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "id_producto": producto['id_producto'],
          "id_comprador": 1,
          "cantidad": 1,
        }),
      );

      if (response.statusCode == 201 && mounted) {
        Carritop.agregar(producto);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("¡Producto agregado al carrito!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print("Error al comprar: $e");
    }
  }

  Future<void> _eliminarProducto(int id) async {
    final url = Uri.parse('http://127.0.0.1:5000/eliminar-producto/$id');
    try {
      final response = await http.delete(url);
      if (response.statusCode == 200) {
        fetchProductos();
      }
    } catch (e) {
      print("Error al eliminar: $e");
    }
  }

  Future<void> _editarProducto(Map<String, dynamic> item) async {
    print("Editar producto: ${item['id_producto']}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('InnovaJKSoft'),
        backgroundColor: Colors.blue.shade800,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue.shade800),
              child: Text('Bienvenido ${widget.rol}',
                  style: const TextStyle(color: Colors.white, fontSize: 18)),
            ),
            ListTile(
                leading: const Icon(Icons.sell),
                title: const Text('Vender'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const Vender()))
                      .then((value) => fetchProductos());
                }),
            ListTile(
              leading: const Icon(Icons.shopping_cart),
              title: const Text('Carrito'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const Carritop()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.list_alt),
              title: const Text('Mis Pedidos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MisPedidos()));
              },
            ),
            ListTile(leading: const Icon(Icons.person), title: const Text('Mi Cuenta'), onTap: () {}),
            ListTile(leading: const Icon(Icons.support_agent), title: const Text('Soporte'), onTap: () {}),
            const Divider(),
            ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Cerrar Sesión'),
                onTap: () => Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false)),
          ],
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.65,
              ),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final item = productos[index];
                return Card(
                  child: Column(
                    children: [
                      Expanded(child: Icon(Icons.inventory_2, size: 50, color: Colors.blue.shade200)),
                      Text(item['titulo'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(item['descripcion'] ?? '', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                      Text("\$${item['precio']}"),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.yellow,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () => _procesarCompra(item),
                              child: const Text("Comprar"),
                            ),
                            if (widget.rol == 'Administrador')
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      onPressed: () => _editarProducto(item)),
                                  IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => _eliminarProducto(item['id_producto'])),
                                ],
                              ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
    );
  }
}