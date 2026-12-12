-- Ejecutar como SYSTEM (dueño de las tablas) ANTES de usar la aplicación.
-- Permisos extra que necesita la app y que el script original no incluía:
GRANT EXECUTE ON sp_registrar_detalle_compra TO Leonel;
GRANT EXECUTE ON sp_registrar_detalle_compra TO violeta;
GRANT SELECT ON auditoria_stock TO violeta;
GRANT SELECT ON auditoria_stock TO Luis;
GRANT SELECT ON auditoria_stock TO Ingrid;
GRANT SELECT ON EMPLEADO TO Leonel;
GRANT SELECT ON CLIENTE TO Leonel;
GRANT SELECT ON DETALLE_COMPRA TO Kimberly;
GRANT SELECT ON vw_inventario_productos TO Luis;
