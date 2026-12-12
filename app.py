"""Sistema Papelería LULU - Aplicación web (Flask + Oracle).
Cada usuario inicia sesión con SU usuario de Oracle (violeta, Leonel, Luis,
Kimberly, Ingrid); así los privilegios GRANT/roles del script SQL son los que
realmente controlan lo que puede hacer en el sistema."""
import os, re, math, secrets, functools, datetime
import oracledb
from werkzeug.exceptions import HTTPException
from flask import Flask, render_template, request, redirect, url_for, session, flash

app = Flask(__name__)
app.secret_key = os.getenv("SECRET_KEY", "lulu-clave-de-desarrollo")
DSN = os.getenv("DB_DSN", "localhost:1521/XE")      # host:puerto/servicio
S = os.getenv("DB_SCHEMA", "SYSTEM")                 # dueño de las tablas
SESIONES = {}                                        # token -> (usuario, contraseña) solo en el servidor


def col(name, label, tipo="text", fk=None, pk=False, req=True, maxlen=None, minv=None, maxv=None,
        entero=False, patron=None, msg=None):
    return dict(name=name, label=label, tipo=tipo, fk=fk, pk=pk, req=req, maxlen=maxlen,
                minv=minv, maxv=maxv, entero=entero, patron=patron, msg=msg)

NOMBRE_RE = r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ' .\-]+"
TEL_RE = r"\d{10}"
HORARIO_RE = r"([01]\d|2[0-3]):[0-5]\d - ([01]\d|2[0-3]):[0-5]\d"
EMAIL_RE = r"[^@\s]+@[^@\s]+\.[^@\s]+"
M_NOMBRE = "Solo se permiten letras y espacios."
M_TEL = "Debe tener exactamente 10 dígitos."
M_MAIL = "Formato inválido (ejemplo: nombre@dominio.com)."
M_HORARIO = "Formato HH:MM - HH:MM (ejemplo: 08:00 - 16:00)."

MODULOS = {
 "productos": dict(titulo="Productos", tabla="PRODUCTO", pk="id_producto", cols=[
    col("id_producto", "ID", "number", pk=True),
    col("nombre", "Nombre", maxlen=120),
    col("precio", "Precio", "number", minv=0.01, maxv=99999.99),
    col("cantidad_disponible", "Stock", "number", minv=0, maxv=100000, entero=True),
    col("id_categoria", "Categoría", "number", fk=("CATEGORIA", "id_categoria", "nombre"), minv=1, entero=True)]),
 "categorias": dict(titulo="Categorías", tabla="CATEGORIA", pk="id_categoria", cols=[
    col("id_categoria", "ID", "number", pk=True), col("nombre", "Nombre", maxlen=80)]),
 "clientes": dict(titulo="Clientes", tabla="CLIENTE", pk="id_cliente", cols=[
    col("id_cliente", "ID", "number", pk=True),
    col("nombre", "Nombre", maxlen=80, patron=NOMBRE_RE, msg=M_NOMBRE),
    col("ap_patc", "Ap. paterno", maxlen=80, patron=NOMBRE_RE, msg=M_NOMBRE),
    col("ap_matc", "Ap. materno", req=False, maxlen=80, patron=NOMBRE_RE, msg=M_NOMBRE),
    col("telefono", "Teléfono", req=False, maxlen=10, patron=TEL_RE, msg=M_TEL),
    col("correo", "Correo", "email", req=False, maxlen=120, patron=EMAIL_RE, msg=M_MAIL)]),
 "proveedores": dict(titulo="Proveedores", tabla="PROVEEDOR", pk="id_proveedor", cols=[
    col("id_proveedor", "ID", "number", pk=True), col("nombre", "Nombre", maxlen=120),
    col("telefono", "Teléfono", req=False, maxlen=10, patron=TEL_RE, msg=M_TEL),
    col("direccion", "Dirección", req=False, maxlen=200),
    col("correo", "Correo", "email", req=False, maxlen=120, patron=EMAIL_RE, msg=M_MAIL)]),
 "empleados": dict(titulo="Empleados", tabla="EMPLEADO", pk="id_empleado", cols=[
    col("id_empleado", "ID", "number", pk=True),
    col("nombre", "Nombre", maxlen=80, patron=NOMBRE_RE, msg=M_NOMBRE),
    col("ap_pate", "Ap. paterno", maxlen=80, patron=NOMBRE_RE, msg=M_NOMBRE),
    col("ap_mate", "Ap. materno", req=False, maxlen=80, patron=NOMBRE_RE, msg=M_NOMBRE),
    col("telefono", "Teléfono", req=False, maxlen=10, patron=TEL_RE, msg=M_TEL),
    col("puesto", "Puesto", maxlen=60),
    col("horario", "Horario", req=False, maxlen=80, patron=HORARIO_RE, msg=M_HORARIO)]),
}

# Perfil de cada usuario de Oracle (lo que ve en el menú; Oracle valida los permisos reales)
PERFILES = {
 "VIOLETA":  ("Administración", ["productos", "categorias", "clientes", "proveedores", "empleados", "compras", "reportes"], True),
 "LEONEL":   ("Ventas",         ["compras", "clientes", "productos", "reportes"], True),
 "LUIS":     ("Inventario",     ["productos", "categorias", "reportes"], False),
 "KIMBERLY": ("Proveedores",    ["proveedores", "productos", "categorias", "reportes"], False),
 "INGRID":   ("Auditoría",      ["compras", "productos", "clientes", "reportes"], False),
}
REPORTES = [
 ("Resumen de compras", "vw_resumen_compras", ["VIOLETA"]),
 ("Ventas por cliente", "vw_ventas_clientes", ["LEONEL"]),
 ("Inventario por categoría", "vw_inventario_productos", ["LUIS"]),
 ("Proveedores y sus productos", "vw_proveedores_productos", ["KIMBERLY"]),
 ("Auditoría de ventas por método de pago", "vw_auditoria_ventas", ["INGRID"]),
 ("Bitácora de cambios de stock (trigger)", "auditoria_stock", ["VIOLETA", "LUIS", "INGRID"]),
]
ETIQUETAS = {**{k: v["titulo"] for k, v in MODULOS.items()}, "compras": "Compras", "reportes": "Reportes"}


# ---------- Conexión / utilidades ----------
def usuario():
    s = SESIONES.get(session.get("sid"))
    return s[0] if s else None

def conectar():
    u, p = SESIONES[session["sid"]]
    return oracledb.connect(user=u, password=p, dsn=DSN)

def consultar(sql, params=None):
    with conectar() as con:
        cur = con.cursor()
        cur.execute(sql, params or {})
        cols = [d[0].lower() for d in cur.description]
        return [dict(zip(cols, r)) for r in cur.fetchall()]

def ejecutar(sql, params=None):
    with conectar() as con:
        con.cursor().execute(sql, params or {})
        con.commit()

def login_required(f):
    @functools.wraps(f)
    def w(*a, **k):
        if not usuario():
            return redirect(url_for("login"))
        return f(*a, **k)
    return w

def permiso_modulo(mod):
    return mod in PERFILES[usuario().upper()][1]

def num(v):
    v = (v or "").strip()
    if v == "":
        return None
    return int(v) if v.lstrip("-").isdigit() else float(v)

def validar(m, form):
    """Valida en el servidor los datos de un formulario según las reglas de cada columna."""
    datos, errores = {}, []
    for c in m["cols"]:
        if c["pk"]:
            continue
        et, crudo = c["label"], (form.get(c["name"]) or "").strip()
        if crudo == "":
            datos[c["name"]] = None
            if c["req"]:
                errores.append(f"{et} es obligatorio.")
            continue
        if c["tipo"] == "number":
            try:
                v = float(crudo)
                if math.isnan(v) or math.isinf(v):
                    raise ValueError
            except ValueError:
                errores.append(f"{et} debe ser un número válido.")
                continue
            if c["entero"] and v != int(v):
                errores.append(f"{et} debe ser un número entero.")
                continue
            if c["minv"] is not None and v < c["minv"]:
                errores.append(f"{et} debe ser mayor o igual a {c['minv']}.")
                continue
            if c["maxv"] is not None and v > c["maxv"]:
                errores.append(f"{et} no puede ser mayor a {c['maxv']}.")
                continue
            datos[c["name"]] = int(v) if c["entero"] else v
        else:
            if c["maxlen"] and len(crudo) > c["maxlen"]:
                errores.append(f"{et} no puede tener más de {c['maxlen']} caracteres.")
                continue
            if c["patron"] and not re.fullmatch(c["patron"], crudo):
                errores.append(f"{et}: {c['msg']}")
                continue
            datos[c["name"]] = crudo
    return datos, errores

@app.template_filter("fmt")
def fmt(v):
    if v is None:
        return ""
    if isinstance(v, (datetime.datetime, datetime.date)):
        return v.strftime("%d/%m/%Y")
    return v

@app.context_processor
def ctx():
    u = usuario()
    if not u:
        return {}
    perfil, mods, vende = PERFILES[u.upper()]
    return dict(u=u, perfil=perfil, mods=mods, vende=vende, ETIQUETAS=ETIQUETAS)

RESTRICCIONES = {
    "producto_precio": "El precio no puede ser negativo.",
    "producto_cantidad_disponible": "El stock no puede quedar en negativo: inventario insuficiente.",
    "incluye_cantidad": "La cantidad debe ser mayor a cero.",
    "compra_total": "El total de la compra no puede ser negativo.",
    "compra_metodo_pago": "El método de pago debe ser EFECTIVO o TRANSFERENCIA_BANCARIA.",
    "cliente_correo_uq": "Ya existe un cliente registrado con ese correo.",
    "proveedor_correo_uq": "Ya existe un proveedor registrado con ese correo.",
    "categoria_nombre_uq": "Ya existe una categoría con ese nombre.",
}
CODIGOS = {1031: "Privilegios insuficientes: tu usuario de Oracle no tiene permiso para esta operación (ORA-01031).",
           942: "Sin acceso: tu usuario de Oracle no puede consultar este objeto (ORA-00942).",
           2292: "No se puede eliminar: el registro tiene información relacionada (ventas, productos o proveedores).",
           2291: "La referencia indicada (llave foránea) no existe.",
           1: "Ya existe un registro con ese valor único.",
           1400: "Falta un dato obligatorio.",
           12899: "Un texto excede la longitud permitida.",
           1438: "Un número excede el tamaño permitido.",
           1722: "Valor numérico inválido.",
           1861: "Fecha con formato inválido.", 1843: "Fecha inválida."}

@app.errorhandler(oracledb.DatabaseError)
def error_bd(e):
    err = e.args[0]
    texto = str(getattr(err, "message", err)).lower()
    msg = next((t for k, t in RESTRICCIONES.items() if k in texto), None) \
          or CODIGOS.get(getattr(err, "code", None)) \
          or f"Error de base de datos: {getattr(err, 'message', err)}"
    flash(msg, "danger")
    if request.method == "POST" and request.referrer:
        return redirect(request.referrer)
    return redirect(url_for("inicio"))

@app.errorhandler(Exception)
def error_general(e):
    if isinstance(e, HTTPException):
        return e
    app.logger.exception(e)
    flash("Ocurrió un error inesperado. Revisa los datos e inténtalo de nuevo.", "danger")
    if request.method == "POST" and request.referrer:
        return redirect(request.referrer)
    return ('<p style="font-family:sans-serif;padding:2rem">Ocurrió un error inesperado. '
            '<a href="/">Volver al inicio</a></p>', 500)


# ---------- Sesión ----------
@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        u, p = request.form.get("usuario", "").strip(), request.form.get("clave", "")
        if not u or not p:
            flash("Escribe tu usuario y tu contraseña.", "warning")
        elif u.upper() not in PERFILES:
            flash("Usuario no autorizado en el sistema.", "danger")
        else:
            try:
                oracledb.connect(user=u, password=p, dsn=DSN).close()
                token = secrets.token_hex(16)
                SESIONES[token] = (u, p)
                session["sid"] = token
                return redirect(url_for("inicio"))
            except oracledb.DatabaseError:
                flash("Usuario o contraseña incorrectos.", "danger")
    return render_template("login.html")

@app.route("/logout")
def logout():
    SESIONES.pop(session.pop("sid", None), None)
    return redirect(url_for("login"))

DIAS_ES = ["Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado", "Domingo"]

@app.route("/")
@login_required
def inicio():
    k = {}
    def intento(clave, sql):
        try:
            k[clave] = consultar(sql)
        except oracledb.DatabaseError:
            k[clave] = None   # el usuario no tiene permiso sobre esa tabla: se omite la tarjeta
    intento("hoy", f"SELECT COUNT(*) AS n, NVL(SUM(total),0) AS t FROM {S}.COMPRA WHERE TRUNC(fecha) = TRUNC(SYSDATE)")
    intento("mes", f"SELECT COUNT(*) AS n, NVL(SUM(total),0) AS t FROM {S}.COMPRA WHERE TRUNC(fecha,'MM') = TRUNC(SYSDATE,'MM')")
    intento("prod", f"SELECT COUNT(*) AS n, NVL(SUM(CASE WHEN cantidad_disponible <= 10 THEN 1 ELSE 0 END),0) AS bajos FROM {S}.PRODUCTO")
    intento("dias", f"SELECT TO_CHAR(TRUNC(fecha),'DD/MM') AS dia, SUM(total) AS t FROM {S}.COMPRA "
                    f"GROUP BY TRUNC(fecha) ORDER BY TRUNC(fecha) DESC FETCH FIRST 7 ROWS ONLY")
    intento("bajos", f"SELECT nombre, cantidad_disponible FROM {S}.PRODUCTO WHERE cantidad_disponible <= 10 "
                     f"ORDER BY cantidad_disponible FETCH FIRST 6 ROWS ONLY")
    tarjetas = []
    if k["hoy"]:
        r = k["hoy"][0]
        tarjetas.append(dict(i="cash-coin", t="Ventas de hoy", v=f"${float(r['t']):,.2f}", s=f"{int(r['n'])} venta(s)", c="success"))
    if k["mes"]:
        r = k["mes"][0]
        tarjetas.append(dict(i="calendar2-week", t="Ventas del mes", v=f"${float(r['t']):,.2f}", s=f"{int(r['n'])} venta(s)", c="primary"))
    if k["prod"]:
        r = k["prod"][0]
        tarjetas.append(dict(i="box-seam", t="Productos", v=int(r["n"]), s="registrados", c="info"))
        tarjetas.append(dict(i="exclamation-triangle", t="Stock bajo", v=int(r["bajos"]), s="productos con 10 o menos", c="warning"))
    dias = list(reversed(k["dias"])) if k["dias"] else []
    hoy = datetime.date.today()
    return render_template("inicio.html", tarjetas=tarjetas, bajos=k["bajos"] or [],
                           dias_lbl=[d["dia"] for d in dias], dias_val=[float(d["t"]) for d in dias],
                           hoy=f"{DIAS_ES[hoy.weekday()]} {hoy.strftime('%d/%m/%Y')}")


# ---------- CRUD genérico ----------
def cargar_modulo(mod):
    if mod not in MODULOS or not permiso_modulo(mod):
        flash("Tu perfil no tiene acceso a ese módulo.", "warning")
        return None
    return MODULOS[mod]

def opciones_fk(m):
    ops = {}
    for c in m["cols"]:
        if c["fk"]:
            t, k, n = c["fk"]
            ops[c["name"]] = consultar(f"SELECT {k} AS id, {n} AS nombre FROM {S}.{t} ORDER BY {k}")
    return ops

@app.route("/m/<mod>")
@login_required
def lista(mod):
    m = cargar_modulo(mod)
    if not m:
        return redirect(url_for("inicio"))
    filas = consultar(f"SELECT * FROM {S}.{m['tabla']} ORDER BY {m['pk']}")
    return render_template("lista.html", mod=mod, m=m, filas=filas)

@app.route("/m/<mod>/nuevo", methods=["GET", "POST"])
@login_required
def nuevo(mod):
    m = cargar_modulo(mod)
    if not m:
        return redirect(url_for("inicio"))
    if request.method == "POST":
        datos, errores = validar(m, request.form)
        if errores:
            for er in errores:
                flash(er, "danger")
            return render_template("form.html", mod=mod, m=m, fila=request.form.to_dict(), ops=opciones_fk(m), editar=False)
        nid = consultar(f"SELECT NVL(MAX({m['pk']}),0)+1 AS n FROM {S}.{m['tabla']}")[0]["n"]
        p = dict(datos)
        p[m["pk"]] = nid
        ejecutar(f"INSERT INTO {S}.{m['tabla']} ({', '.join(p)}) VALUES ({', '.join(':'+k for k in p)})", p)
        flash("Registro agregado correctamente.", "success")
        return redirect(url_for("lista", mod=mod))
    return render_template("form.html", mod=mod, m=m, fila={}, ops=opciones_fk(m), editar=False)

@app.route("/m/<mod>/<int:rid>/editar", methods=["GET", "POST"])
@login_required
def editar(mod, rid):
    m = cargar_modulo(mod)
    if not m:
        return redirect(url_for("inicio"))
    if request.method == "POST":
        datos, errores = validar(m, request.form)
        if errores:
            for er in errores:
                flash(er, "danger")
            return render_template("form.html", mod=mod, m=m, fila=request.form.to_dict(), ops=opciones_fk(m), editar=True)
        p = dict(datos)
        sets = ", ".join(f"{k} = :{k}" for k in p)
        p["rid"] = rid
        ejecutar(f"UPDATE {S}.{m['tabla']} SET {sets} WHERE {m['pk']} = :rid", p)
        flash("Registro actualizado correctamente.", "success")
        return redirect(url_for("lista", mod=mod))
    r = consultar(f"SELECT * FROM {S}.{m['tabla']} WHERE {m['pk']} = :i", {"i": rid})
    return render_template("form.html", mod=mod, m=m, fila=r[0] if r else {}, ops=opciones_fk(m), editar=True)

@app.route("/m/<mod>/<int:rid>/eliminar", methods=["POST"])
@login_required
def eliminar(mod, rid):
    m = cargar_modulo(mod)
    if not m:
        return redirect(url_for("inicio"))
    ejecutar(f"DELETE FROM {S}.{m['tabla']} WHERE {m['pk']} = :i", {"i": rid})
    flash("Registro eliminado.", "success")
    return redirect(url_for("lista", mod=mod))


# ---------- Compras / ventas ----------
@app.route("/compras")
@login_required
def compras():
    if not permiso_modulo("compras"):
        flash("Tu perfil no tiene acceso a ese módulo.", "warning")
        return redirect(url_for("inicio"))
    desde, hasta = request.args.get("desde", ""), request.args.get("hasta", "")
    try:
        d1 = datetime.date.fromisoformat(desde) if desde else None
        d2 = datetime.date.fromisoformat(hasta) if hasta else None
    except ValueError:
        flash("Las fechas del filtro no tienen un formato válido.", "danger")
        desde = hasta = ""
    else:
        if d1 and d2 and d1 > d2:
            flash("La fecha inicial no puede ser mayor que la fecha final.", "danger")
            desde = hasta = ""
    cond, p = [], {}
    if desde:
        cond.append("c.fecha >= TO_DATE(:d, 'YYYY-MM-DD')"); p["d"] = desde
    if hasta:
        cond.append("c.fecha < TO_DATE(:h, 'YYYY-MM-DD') + 1"); p["h"] = hasta
    where = ("WHERE " + " AND ".join(cond)) if cond else ""
    base = "c.id_compra, c.fecha, c.total, c.metodo_pago, c.id_cliente, c.id_empleado"
    try:   # con nombres de cliente y empleado (si el usuario puede consultarlos)
        filas = consultar(f"""SELECT {base}, cl.nombre || ' ' || cl.ap_patc AS cliente, e.nombre || ' ' || e.ap_pate AS empleado
                              FROM {S}.COMPRA c
                              LEFT JOIN {S}.CLIENTE cl ON cl.id_cliente = c.id_cliente
                              LEFT JOIN {S}.EMPLEADO e ON e.id_empleado = c.id_empleado
                              {where} ORDER BY c.fecha DESC, c.id_compra DESC""", p)
    except oracledb.DatabaseError:
        filas = consultar(f"""SELECT {base}, NULL AS cliente, NULL AS empleado FROM {S}.COMPRA c
                              {where} ORDER BY c.fecha DESC, c.id_compra DESC""", p)
    grupos = {}
    hoy = datetime.date.today()
    for r in filas:
        d = r["fecha"].date()
        g = grupos.setdefault(d, dict(fecha=d, ventas=[], total=0.0,
                                      etiqueta=f"{DIAS_ES[d.weekday()]} {d.strftime('%d/%m/%Y')}",
                                      es_hoy=(d == hoy)))
        g["ventas"].append(r)
        g["total"] += float(r["total"])
    lista_g = list(grupos.values())
    return render_template("compras.html", grupos=lista_g, desde=desde, hasta=hasta,
                           hoy_iso=hoy.isoformat(), n_ventas=len(filas),
                           gran_total=sum(g["total"] for g in lista_g))

@app.route("/compras/<int:cid>")
@login_required
def detalle(cid):
    filas = consultar(f"""SELECT p.id_producto, p.nombre, p.precio, d.cantidad, p.precio*d.cantidad AS subtotal
                          FROM {S}.DETALLE_COMPRA d JOIN {S}.PRODUCTO p ON p.id_producto = d.id_producto
                          WHERE d.id_compra = :i""", {"i": cid})
    return render_template("detalle.html", cid=cid, filas=filas)

@app.route("/ventas/nueva", methods=["GET", "POST"])
@login_required
def venta():
    if request.method == "POST":
        errores, items = [], {}
        try:
            cliente, empleado = int(request.form["cliente"]), int(request.form["empleado"])
        except (KeyError, ValueError):
            errores.append("Selecciona un cliente y un empleado válidos.")
        metodo = request.form.get("metodo_pago")
        if metodo not in ("EFECTIVO", "TRANSFERENCIA_BANCARIA"):
            errores.append("Selecciona un método de pago válido.")
        for pid, cant in zip(request.form.getlist("producto"), request.form.getlist("cantidad")):
            cant = cant.strip()
            if not pid and not cant:
                continue                      # renglón vacío
            if not pid or not cant:
                errores.append("Cada renglón debe tener un producto y una cantidad.")
                continue
            try:
                pid, cant = int(pid), int(cant)
            except ValueError:
                errores.append("La cantidad debe ser un número entero.")
                continue
            if cant <= 0:
                errores.append("La cantidad debe ser mayor a cero.")
                continue
            items[pid] = items.get(pid, 0) + cant
        if not items and not errores:
            errores.append("Agrega al menos un producto a la venta.")
        precios = {}
        if items:
            precios = {r["id_producto"]: r for r in consultar(
                f"SELECT id_producto, nombre, precio, cantidad_disponible FROM {S}.PRODUCTO")}
            for pid, c in items.items():
                pr = precios.get(pid)
                if not pr:
                    errores.append(f"El producto {pid} no existe.")
                elif c > pr["cantidad_disponible"]:
                    errores.append(f"Stock insuficiente de «{pr['nombre']}»: disponible {int(pr['cantidad_disponible'])}, solicitado {c}.")
        if errores:
            for er in errores:
                flash(er, "danger")
            return redirect(url_for("venta"))
        total = sum(float(precios[p]["precio"]) * c for p, c in items.items())
        cid = consultar(f"SELECT NVL(MAX(id_compra),0)+1 AS n FROM {S}.COMPRA")[0]["n"]
        with conectar() as con:
            cur = con.cursor()
            cur.execute(f"INSERT INTO {S}.COMPRA (id_compra, fecha, total, metodo_pago, id_empleado, id_cliente) "
                        "VALUES (:1, SYSDATE, :2, :3, :4, :5)",
                        [cid, total, metodo, empleado, cliente])
            for pid, c in items.items():   # el procedimiento registra el detalle y descuenta stock (y dispara el trigger)
                cur.callproc(f"{S}.sp_registrar_detalle_compra", [cid, pid, c])
            con.commit()
        flash(f"Venta #{cid} registrada. Total: ${total:,.2f}", "success")
        return redirect(url_for("detalle", cid=cid))
    return render_template("venta.html",
        clientes=consultar(f"SELECT id_cliente AS id, nombre || ' ' || ap_patc AS nombre FROM {S}.CLIENTE ORDER BY 1"),
        empleados=consultar(f"SELECT id_empleado AS id, nombre || ' ' || ap_pate AS nombre FROM {S}.EMPLEADO ORDER BY 1"),
        productos=consultar(f"SELECT id_producto AS id, nombre, precio, cantidad_disponible AS stock FROM {S}.PRODUCTO ORDER BY 1"))


# ---------- Reportes (vistas del script SQL) ----------
@app.route("/reportes")
@login_required
def reportes():
    res = []
    for titulo, obj, usuarios in REPORTES:
        if usuario().upper() in usuarios:
            try:
                filas = consultar(f"SELECT * FROM {S}.{obj}")
                res.append((titulo, obj, filas, None))
            except oracledb.DatabaseError as e:
                res.append((titulo, obj, [], str(e.args[0].message)))
    return render_template("reportes.html", res=res)


if __name__ == "__main__":
    app.run(debug=True)
