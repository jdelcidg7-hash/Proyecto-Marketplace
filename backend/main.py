from flask import Flask, jsonify, request
from flask_cors import CORS
from database import obtener_conexion

app = Flask(__name__)
CORS(app)

@app.route('/')
def inicio():
    return jsonify({
        "proyecto": "InnovaJKSoft",
        "estado": "Backend corriendo con éxito"
    })

# ==========================================
# 1. RUTA DE REGISTRO 
# ==========================================
@app.route('/registro', methods=['POST'])
def registrar_usuario():
    datos = request.get_json()
    nombre = datos.get('nombre_completo')
    correo = datos.get('correo_personal')
    password = datos.get('password_hash')
    telefono = datos.get('telefono', None)
    rol = datos.get('rol', 'Comprador')
    
    if not nombre or not correo or not password:
        return jsonify({"error": "Faltan campos obligatorios"}), 400
        
    conexion = obtener_conexion()
    if not conexion:
        return jsonify({"error": "Error de conexión"}), 500
        
    try:
        cursor = conexion.cursor()
        sql = """
            INSERT INTO usuarios (nombre_completo, correo_personal, password_hash, telefono, rol)
            VALUES (%s, %s, %s, %s, %s) RETURNING id_usuario, rol, fecha_registro;
        """
        cursor.execute(sql, (nombre, correo, password, telefono, rol))
        nuevo_usuario = cursor.fetchone()
        conexion.commit()
        cursor.close()
        conexion.close()
        return jsonify({
            "mensaje": "¡Usuario creado con éxito!",
            "id_usuario": nuevo_usuario[0],
            "rol_asignado": nuevo_usuario[1],
            "fecha_registro": nuevo_usuario[2]
        }), 201
    except Exception as e:
        conexion.rollback()
        return jsonify({"error": "Error al registrar", "detalle": str(e)}), 400

# ==========================================
# 2. RUTA DE LOGIN
# ==========================================
@app.route('/login', methods=['POST'])
def login():
    datos = request.get_json()
    correo = datos.get('correo_personal')
    password = datos.get('password_hash')
    
    if not correo or not password:
        return jsonify({"error": "Por favor, ingresa correo y contraseña"}), 400
        
    conexion = obtener_conexion()
    if not conexion:
        return jsonify({"error": "Error de conexión"}), 500
        
    try:
        cursor = conexion.cursor()
        sql = "SELECT id_usuario, nombre_completo, password_hash, rol FROM usuarios WHERE correo_personal = %s;"
        cursor.execute(sql, (correo,))
        usuario = cursor.fetchone()
        cursor.close()
        conexion.close()
        
        if not usuario:
            return jsonify({"error": "El correo no está registrado"}), 404
            
        if usuario[2] == password:
            return jsonify({
                "mensaje": "¡Inicio de sesión exitoso!",
                "usuario": {
                    "id_usuario": usuario[0],
                    "nombre_completo": usuario[1],
                    "correo_personal": correo,
                    "rol": usuario[3]
                }
            }), 200
        else:
            return jsonify({"error": "Contraseña incorrecta"}), 401
    except Exception as e:
        return jsonify({"error": "Error en el servidor", "detalle": str(e)}), 500

# ==========================================
# 3. RUTA PARA VENDER
# ==========================================
@app.route('/vender', methods=['POST'])
def vender():
    datos = request.get_json()
    titulo = datos.get('titulo')
    descripcion = datos.get('descripcion', '')
    precio = datos.get('precio')
    stock = datos.get('stock', 1)
    id_vendedor = datos.get('id_vendedor')
    id_categoria = datos.get('id_categoria')
    url_imagen = datos.get('url_imagen', None)
    
    if not titulo or precio is None or not id_vendedor or not id_categoria:
        return jsonify({"error": "Faltan campos obligatorios"}), 400
        
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        sql = """
            INSERT INTO productos (titulo, descripcion, precio, stock, id_vendedor, id_categoria, url_imagen)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
            RETURNING id_producto;
        """
        cursor.execute(sql, (titulo, descripcion, precio, stock, id_vendedor, id_categoria, url_imagen))
        nuevo_producto = cursor.fetchone()
        conexion.commit()
        cursor.close()
        conexion.close()
        return jsonify({"mensaje": "¡Venta registrada con éxito!", "id_producto": nuevo_producto[0]}), 201
    except Exception as e:
        conexion.rollback()
        return jsonify({"error": "No se pudo registrar la venta", "detalle": str(e)}), 400

# ==========================================
# 4. RUTA LISTAR PRODUCTOS (GET)
# ==========================================
@app.route('/productos', methods=['GET'])
def listar_productos():
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        sql = """
            SELECT p.id_producto, p.titulo, p.descripcion, p.precio, p.stock, 
                   p.url_imagen, c.nombre_categoria, u.nombre_completo as vendedor
            FROM productos p
            JOIN categorias c ON p.id_categoria = c.id_categoria
            JOIN usuarios u ON p.id_vendedor = u.id_usuario
            WHERE p.activo = TRUE
            ORDER BY p.fecha_publicacion DESC;
        """
        cursor.execute(sql)
        productos_bd = cursor.fetchall()
        lista_productos = [{
            "id_producto": p[0], "titulo": p[1], "descripcion": p[2],
            "precio": float(p[3]), "stock": p[4], "url_imagen": p[5],
            "categoria": p[6], "vendedor": p[7]
        } for p in productos_bd]
        cursor.close()
        conexion.close()
        return jsonify(lista_productos), 200
    except Exception as e:
        return jsonify({"error": "Error al obtener productos", "detalle": str(e)}), 500

# ==========================================
# 5. RUTA PARA CONFIRMAR PEDIDO (Finalizar)
# ==========================================
@app.route('/finalizar-pedido', methods=['POST'])
def finalizar_pedido():
    datos = request.get_json()
    productos = datos.get('productos', [])
    if not productos:
        return jsonify({"error": "El carrito está vacío"}), 400

    total = sum(float(p['precio']) for p in productos)
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        cursor.execute("INSERT INTO pedidos (id_comprador, total) VALUES (%s, %s) RETURNING id_pedido;", (1, total))
        id_pedido = cursor.fetchone()[0]
        for p in productos:
            cursor.execute("""
                INSERT INTO detalle_pedidos (id_pedido, id_producto, cantidad, precio_unitario)
                VALUES (%s, %s, %s, %s);
            """, (id_pedido, p['id_producto'], 1, p['precio']))
            cursor.execute("UPDATE productos SET stock = stock - 1 WHERE id_producto = %s;", (p['id_producto'],))
        
        conexion.commit()
        cursor.close()
        conexion.close()
        return jsonify({"mensaje": "Pedido realizado con éxito", "id_pedido": id_pedido}), 200
    except Exception as e:
        conexion.rollback()
        print(str(e))
        return jsonify({"error": "Error al procesar el pedido", "detalle": str(e)}), 500

# ==========================================
# 6. RUTA CATEGORÍAS (GET)
# ==========================================
@app.route('/categorias', methods=['GET'])
def obtener_categorias():
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        cursor.execute("SELECT id_categoria, nombre_categoria FROM categorias ORDER BY nombre_categoria ASC;")
        categorias_bd = cursor.fetchall()
        lista_categorias = [{"id": c[0], "nombre": c[1]} for c in categorias_bd]
        cursor.close()
        conexion.close()
        return jsonify(lista_categorias), 200
    except Exception as e:
        return jsonify({"error": "Error al obtener categorías", "detalle": str(e)}), 500

# ==========================================
# 7. RUTA HISTORIAL DE PEDIDOS (GET)
# ==========================================
@app.route('/mis-pedidos/<int:id_usuario>', methods=['GET'])
def obtener_pedidos(id_usuario):
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        sql = """
            SELECT p.id_pedido, p.fecha_pedido, p.total, p.estado,
                   (SELECT COUNT(*) FROM detalle_pedidos dp WHERE dp.id_pedido = p.id_pedido) as total_items
            FROM pedidos p
            WHERE p.id_comprador = %s
            ORDER BY p.fecha_pedido DESC;
        """
        cursor.execute(sql, (id_usuario,))
        pedidos_bd = cursor.fetchall()
        
        historial = [{
            "id_pedido": p[0],
            "fecha": p[1].strftime("%d/%m/%Y %H:%M"),
            "total": float(p[2]),
            "estado": p[3],
            "items": p[4]
        } for p in pedidos_bd]
        
        cursor.close()
        conexion.close()
        return jsonify(historial), 200
    except Exception as e:
        return jsonify({"error": "Error al obtener historial", "detalle": str(e)}), 500

# ==========================================
# 8. RUTA PEDIDOS (POST)
# ==========================================
@app.route('/pedidos', methods=['POST'])
def crear_pedido():
    return jsonify({"mensaje": "Solicitud recibida"}), 201
# ==========================================
# 8. RUTA ELIMINAR PRODUCTO
# ==========================================
@app.route('/eliminar-producto/<int:id_producto>', methods=['DELETE'])
def eliminar_producto(id_producto):
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        cursor.execute("UPDATE productos SET activo = FALSE WHERE id_producto = %s;", (id_producto,))
        conexion.commit()
        cursor.close()
        conexion.close()
        return jsonify({"mensaje": "Producto eliminado"}), 200
    except Exception as e:
        return jsonify({"error": "Error al eliminar", "detalle": str(e)}), 500

# ==========================================
# 9. RUTA EDITAR PRODUCTO
# ==========================================
@app.route('/editar-producto/<int:id_producto>', methods=['PUT'])
def editar_producto(id_producto):
    datos = request.get_json()
    conexion = obtener_conexion()
    try:
        cursor = conexion.cursor()
        sql = "UPDATE productos SET titulo = %s, precio = %s, stock = %s WHERE id_producto = %s;"
        cursor.execute(sql, (datos['titulo'], datos['precio'], datos['stock'], id_producto))
        conexion.commit()
        cursor.close()
        conexion.close()
        return jsonify({"mensaje": "Producto actualizado"}), 200
    except Exception as e:
        return jsonify({"error": "Error al editar", "detalle": str(e)}), 500

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)