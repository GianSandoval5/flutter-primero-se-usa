# Integración con un backend remoto

MobileLab 1.1.0 es deliberadamente local. Para producción conserva las entidades y reglas de `domain/` y crea otro adaptador que implemente `PantryRepository`.

El contrato necesita cargar ambos recursos, guardar alimentos, guardar planes y eliminar alimentos. El adaptador remoto debe añadir HTTPS, autenticación de corta duración, autorización por usuario o grupo, validación de esquema, paginación y ETag o versiones para evitar sobrescrituras concurrentes.

Inyecta la implementación nueva al construir `PantryStore` en `main.dart`. No coloques tokens en `--dart-define`: esos valores pueden extraerse de una app compilada. Mantén pruebas unitarias con clientes HTTP simulados y añade pruebas de contrato contra un entorno desechable del backend real.

