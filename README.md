# Sistema Papelería LULU (Flask + Oracle)

1. Ejecuta tu script `Papeleria_LULU_SQL_corregido.sql` y luego `permisos_app.sql` (como SYSTEM).
2. Instala Python 3.9+ y las dependencias:
       pip install -r requirements.txt
3. Configura la conexión (ajusta el servicio: XE, ORCL, FREEPDB1, etc.):
   Windows (PowerShell):
       $env:DB_DSN="localhost:1521/XE"
       $env:DB_SCHEMA="SYSTEM"
   Linux/Mac:
       export DB_DSN=localhost:1521/XE DB_SCHEMA=SYSTEM
4. Ejecuta:  python app.py   y abre http://127.0.0.1:5000

Usuarios (los de tu script): violeta/violeta23, Leonel/Ale456, Luis/luis789,
Kimberly/kim2026, Ingrid/ingrid99.
