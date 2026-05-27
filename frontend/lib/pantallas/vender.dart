import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class Vender extends StatefulWidget {
  const Vender({super.key});

  @override
  State<Vender> createState() => _VenderState();
}

class _VenderState extends State<Vender> {
  final _titulo = TextEditingController();
  final _descripcion = TextEditingController();
  final _precio = TextEditingController();
  final _stock = TextEditingController();

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: const UnderlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(vertical: 10),
    );
  }

  Future<void> _ejecutarVenta() async {
    final url = Uri.parse('http://127.0.0.1:5000/vender');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "titulo": _titulo.text,
          "descripcion": _descripcion.text,
          "precio": _precio.text,
          "stock": _stock.text,
          "id_vendedor": 1,
          "id_categoria": 1, 
          "url_imagen": null,
        }),
      );

      if (response.statusCode == 201) {
        Navigator.pop(context);
      }
    } catch (e) {
      print("Error al vender: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ingrese su producto a vender"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _titulo, decoration: _inputDecoration('Título')),
                    TextField(controller: _descripcion, decoration: _inputDecoration('Descripción')),
                    TextField(controller: _precio, decoration: _inputDecoration('Precio'), keyboardType: TextInputType.number),
                    TextField(controller: _stock, decoration: _inputDecoration('Stock'), keyboardType: TextInputType.number),
                    
                    const SizedBox(height: 30),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _ejecutarVenta,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade800,
                          padding: const EdgeInsets.symmetric(vertical: 15)
                        ),
                        child: const Text("Publicar Producto", style: TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}