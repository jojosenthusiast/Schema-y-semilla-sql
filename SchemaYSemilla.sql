-- =============================================================================
-- La Mesa del Duque - SQL final reproducible v3
-- Fecha: 2026-05-30
-- Motor objetivo: PostgreSQL / Supabase
--
-- Prop?sito:
--   Crear el esquema actual del sistema y poblar una base limpia con datos demo
--   realistas para defensa final: cat?logo, inventario, recetas, roles, operaci?n,
--   caja, pagos, descuentos, devoluciones, cierres, mermas y auditor?a.
--
-- Seguridad:
--   No contiene connection strings ni secretos reales. Las contrase?as demo est?n
--   hasheadas con BCrypt cost 12 y deben cambiarse en producci?n.
-- =============================================================================

CREATE TABLE IF NOT EXISTS "__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL,
    CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId")
);

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Alergenos" (
        "Id" uuid NOT NULL,
        "Nombre" text NOT NULL,
        "Icono" text,
        "Activo" boolean NOT NULL,
        CONSTRAINT "PK_Alergenos" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "CategoriaProducto" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(100) NOT NULL,
        "Descripcion" character varying(250),
        "OrdenDisplay" integer NOT NULL DEFAULT 0,
        "Activo" boolean NOT NULL,
        "EstacionCocina" integer NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_CategoriaProducto" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Combos" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(150) NOT NULL,
        "Descripcion" text,
        "PrecioCombo" numeric(10,2) NOT NULL,
        "Activo" boolean NOT NULL DEFAULT TRUE,
        "FechaInicio" date NOT NULL,
        "FechaFin" date,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Combos" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_Combo_PrecioCombo" CHECK ("PrecioCombo" > 0)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "OrdenesCocina" (
        "Id" uuid NOT NULL,
        "PedidoId" uuid NOT NULL,
        "DetallePedidoId" uuid,
        "ProductoNombre" character varying(150) NOT NULL,
        "Cantidad" integer NOT NULL,
        "Notas" character varying(250),
        "Alergenos" character varying(150),
        "IngredientesQuitados" character varying(150),
        "IngredientesExtra" character varying(150),
        "CocineroId" integer,
        "Estacion" integer NOT NULL,
        "Estado" integer NOT NULL,
        "HoraRecibido" timestamp with time zone NOT NULL,
        "HoraListo" timestamp with time zone,
        "MesaNumero" integer,
        "TipoServicio" character varying(50),
        "Curso" character varying(20),
        "ProductoId" uuid NOT NULL,
        "TiempoPreparacionMin" integer NOT NULL,
        CONSTRAINT "PK_OrdenesCocina" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Permisos" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(100) NOT NULL,
        "Modulo" character varying(50) NOT NULL,
        "Descripcion" character varying(250),
        CONSTRAINT "PK_Permisos" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Promociones" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(150) NOT NULL,
        "Descripcion" text,
        "TipoDescuento" character varying(20) NOT NULL,
        "ValorDescuento" numeric(10,2) NOT NULL,
        "FechaInicio" date NOT NULL,
        "FechaFin" date NOT NULL,
        "Activo" boolean NOT NULL DEFAULT TRUE,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Promociones" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_Promocion_TipoDescuento" CHECK ("TipoDescuento" IN ('porcentaje', 'fijo')),
        CONSTRAINT "CK_Promocion_ValorDescuento" CHECK ("ValorDescuento" > 0)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Proveedor" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(200) NOT NULL,
        "Nit" character varying(32) NOT NULL,
        "Contacto" character varying(150),
        "Telefono" character varying(20),
        "Email" character varying(150),
        "Direccion" character varying(300),
        "Activo" boolean NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Proveedor" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "RestauranteConfigs" (
        "Id" integer NOT NULL,
        "Nombre" character varying(150) NOT NULL,
        "Direccion" character varying(300) NOT NULL,
        "Telefono" character varying(20),
        "HorarioApertura" time without time zone NOT NULL,
        "HorarioCierre" time without time zone NOT NULL,
        "CantidadMesas" integer NOT NULL,
        "DatosTicketJson" text,
        "PeriodoGraciaMinutos" integer NOT NULL DEFAULT 5,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        "UpdatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_RestauranteConfigs" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_RestauranteConfig_CantidadMesas" CHECK ("CantidadMesas" > 0)
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Roles" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(50) NOT NULL,
        "Descripcion" character varying(250),
        "Activo" boolean NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Roles" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "ZonasSalon" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(100) NOT NULL,
        "Orden" integer NOT NULL DEFAULT 0,
        "Activa" boolean NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_ZonasSalon" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Producto" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(150) NOT NULL,
        "Precio" numeric(10,2) NOT NULL,
        "CategoriaId" uuid NOT NULL,
        "Activo" boolean NOT NULL,
        "Descripcion" text,
        "ImagenUrl" character varying(500),
        "TiempoPreparacionMin" integer NOT NULL DEFAULT 5,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        "UpdatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Producto" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Producto_CategoriaProducto_CategoriaId" FOREIGN KEY ("CategoriaId") REFERENCES "CategoriaProducto" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Ingrediente" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(150) NOT NULL,
        "UnidadMedida" character varying(20) NOT NULL,
        "StockActual" numeric(10,3) NOT NULL,
        "StockMinimo" numeric(10,3) NOT NULL,
        "CostoUnitario" numeric(10,2) NOT NULL,
        "ProveedorDefaultId" uuid,
        "Activo" boolean NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        "UpdatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Ingrediente" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Ingrediente_Proveedor_ProveedorDefaultId" FOREIGN KEY ("ProveedorDefaultId") REFERENCES "Proveedor" ("Id") ON DELETE SET NULL
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "RolesPermisos" (
        "RolId" uuid NOT NULL,
        "PermisoId" uuid NOT NULL,
        CONSTRAINT "PK_RolesPermisos" PRIMARY KEY ("RolId", "PermisoId"),
        CONSTRAINT "FK_RolesPermisos_Permisos_PermisoId" FOREIGN KEY ("PermisoId") REFERENCES "Permisos" ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_RolesPermisos_Roles_RolId" FOREIGN KEY ("RolId") REFERENCES "Roles" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Usuarios" (
        "Id" uuid NOT NULL,
        "Username" character varying(50) NOT NULL,
        "Email" character varying(150),
        "PasswordHash" character varying(255) NOT NULL,
        "NombreCompleto" character varying(200) NOT NULL,
        "RolId" uuid NOT NULL,
        "Activo" boolean NOT NULL,
        "UltimoAcceso" timestamp with time zone,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        "UpdatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Usuarios" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Usuarios_Roles_RolId" FOREIGN KEY ("RolId") REFERENCES "Roles" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Mesa" (
        "Id" uuid NOT NULL,
        "Numero" integer NOT NULL,
        "Capacidad" integer NOT NULL,
        "Estado" character varying(30) NOT NULL,
        "Activa" boolean NOT NULL,
        "OcupadaDesde" timestamp with time zone,
        "GraciaHasta" timestamp with time zone,
        "PosicionX" integer,
        "PosicionY" integer,
        "ZonaId" uuid,
        "Forma" character varying(30),
        "Rotacion" integer DEFAULT 0,
        CONSTRAINT "PK_Mesa" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Mesa_ZonasSalon_ZonaId" FOREIGN KEY ("ZonaId") REFERENCES "ZonasSalon" ("Id") ON DELETE SET NULL
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "CombosProductos" (
        "ComboId" uuid NOT NULL,
        "ProductoId" uuid NOT NULL,
        "Cantidad" integer NOT NULL DEFAULT 1,
        CONSTRAINT "PK_CombosProductos" PRIMARY KEY ("ComboId", "ProductoId"),
        CONSTRAINT "CK_ComboProducto_Cantidad" CHECK ("Cantidad" > 0),
        CONSTRAINT "FK_CombosProductos_Combos_ComboId" FOREIGN KEY ("ComboId") REFERENCES "Combos" ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_CombosProductos_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "ProductosAlergenos" (
        "Id" uuid NOT NULL,
        "ProductoId" uuid NOT NULL,
        "AlergenoId" uuid NOT NULL,
        "Justificacion" text,
        CONSTRAINT "PK_ProductosAlergenos" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_ProductosAlergenos_Alergenos_AlergenoId" FOREIGN KEY ("AlergenoId") REFERENCES "Alergenos" ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_ProductosAlergenos_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "PromocionesProductos" (
        "PromocionId" uuid NOT NULL,
        "ProductoId" uuid NOT NULL,
        CONSTRAINT "PK_PromocionesProductos" PRIMARY KEY ("PromocionId", "ProductoId"),
        CONSTRAINT "FK_PromocionesProductos_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_PromocionesProductos_Promociones_PromocionId" FOREIGN KEY ("PromocionId") REFERENCES "Promociones" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "RecetasProductos" (
        "Id" uuid NOT NULL,
        "ProductoId" uuid NOT NULL,
        "Instrucciones" text NOT NULL,
        CONSTRAINT "PK_RecetasProductos" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_RecetasProductos_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "ProductoIngrediente" (
        "ProductoId" uuid NOT NULL,
        "IngredienteId" uuid NOT NULL,
        "CantidadRequerida" numeric(10,3) NOT NULL,
        CONSTRAINT "PK_ProductoIngrediente" PRIMARY KEY ("ProductoId", "IngredienteId"),
        CONSTRAINT "FK_ProductoIngrediente_Ingrediente_IngredienteId" FOREIGN KEY ("IngredienteId") REFERENCES "Ingrediente" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_ProductoIngrediente_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Auditorias" (
        "Id" bigint GENERATED ALWAYS AS IDENTITY,
        "TablaAfectada" character varying(100) NOT NULL,
        "RegistroId" uuid NOT NULL,
        "Accion" character varying(10) NOT NULL,
        "DatosAnteriores" jsonb,
        "DatosNuevos" jsonb,
        "UsuarioId" uuid NOT NULL,
        "IpAddress" character varying(45),
        "Fecha" timestamp with time zone NOT NULL,
        CONSTRAINT "PK_Auditorias" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_Auditoria_Accion" CHECK ("Accion" IN ('INSERT', 'UPDATE', 'DELETE')),
        CONSTRAINT "FK_Auditorias_Usuarios_UsuarioId" FOREIGN KEY ("UsuarioId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "CierresDia" (
        "Id" uuid NOT NULL,
        "Fecha" date NOT NULL,
        "TotalVentas" numeric(12,2) NOT NULL,
        "TotalVentasEfectivo" numeric(12,2) NOT NULL,
        "TotalVentasTarjeta" numeric(12,2) NOT NULL,
        "TotalPedidos" integer NOT NULL,
        "TotalPedidosCancelados" integer NOT NULL,
        "TotalMermaValorizada" numeric(12,2) NOT NULL,
        "ResumenJson" text,
        "UsuarioId" uuid NOT NULL,
        "EfectivoReal" numeric(12,2) NOT NULL DEFAULT 0.0,
        "TarjetaReal" numeric(12,2) NOT NULL DEFAULT 0.0,
        "DiferenciaEfectivo" numeric(12,2) NOT NULL DEFAULT 0.0,
        "DiferenciaTarjeta" numeric(12,2) NOT NULL DEFAULT 0.0,
        "EsCerrado" boolean NOT NULL DEFAULT FALSE,
        "CerradoEn" timestamp with time zone,
        "Observacion" character varying(500),
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_CierresDia" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_CierresDia_Usuarios_UsuarioId" FOREIGN KEY ("UsuarioId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "OrdenesCompra" (
        "Id" uuid NOT NULL,
        "ProveedorId" uuid NOT NULL,
        "Estado" character varying(20) NOT NULL DEFAULT 'solicitado',
        "FechaSolicitud" timestamp with time zone NOT NULL,
        "FechaRecepcion" timestamp with time zone,
        "Notas" text,
        "ImpactoFallo" text,
        "UsuarioId" uuid NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        "UpdatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_OrdenesCompra" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_OrdenCompra_Estado" CHECK ("Estado" IN ('solicitado', 'en_camino', 'recibido', 'fallo')),
        CONSTRAINT "FK_OrdenesCompra_Proveedor_ProveedorId" FOREIGN KEY ("ProveedorId") REFERENCES "Proveedor" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_OrdenesCompra_Usuarios_UsuarioId" FOREIGN KEY ("UsuarioId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "ProductosPreciosHistorial" (
        "Id" uuid NOT NULL,
        "ProductoId" uuid NOT NULL,
        "PrecioAnterior" numeric(10,2) NOT NULL,
        "PrecioNuevo" numeric(10,2) NOT NULL,
        "Razon" character varying(500) NOT NULL,
        "UsuarioId" uuid NOT NULL,
        "FechaCambio" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_ProductosPreciosHistorial" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_ProductosPreciosHistorial_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_ProductosPreciosHistorial_Usuarios_UsuarioId" FOREIGN KEY ("UsuarioId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Pedido" (
        "Id" uuid NOT NULL,
        "FechaCreacion" timestamp with time zone NOT NULL,
        "TipoServicio" character varying(20) NOT NULL,
        "MesaId" uuid,
        "Estado" character varying(30) NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_Pedido" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Pedido_Mesa_MesaId" FOREIGN KEY ("MesaId") REFERENCES "Mesa" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "RecetasIngredientes" (
        "Id" uuid NOT NULL,
        "IngredienteId" uuid NOT NULL,
        "CantidadRequerida" numeric(10,3) NOT NULL,
        "RecetaProductoId" uuid NOT NULL,
        CONSTRAINT "PK_RecetasIngredientes" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_RecetasIngredientes_Ingrediente_IngredienteId" FOREIGN KEY ("IngredienteId") REFERENCES "Ingrediente" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_RecetasIngredientes_RecetasProductos_RecetaProductoId" FOREIGN KEY ("RecetaProductoId") REFERENCES "RecetasProductos" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "MermasDiarias" (
        "Id" uuid NOT NULL,
        "CierreDiaId" uuid NOT NULL,
        "IngredienteId" uuid NOT NULL,
        "CantidadDescartada" numeric(10,3) NOT NULL,
        "CostoEstimado" numeric(10,2) NOT NULL DEFAULT 0.0,
        "UsuarioId" uuid NOT NULL,
        "Notas" character varying(500),
        "Tipo" character varying(30) NOT NULL,
        "Lote" character varying(50),
        "CreatedAt" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_MermasDiarias" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_MermaDiaria_CantidadDescartada" CHECK ("CantidadDescartada" > 0),
        CONSTRAINT "CK_MermaDiaria_CostoEstimado" CHECK ("CostoEstimado" >= 0),
        CONSTRAINT "FK_MermasDiarias_CierresDia_CierreDiaId" FOREIGN KEY ("CierreDiaId") REFERENCES "CierresDia" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_MermasDiarias_Ingrediente_IngredienteId" FOREIGN KEY ("IngredienteId") REFERENCES "Ingrediente" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_MermasDiarias_Usuarios_UsuarioId" FOREIGN KEY ("UsuarioId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "OrdenesCompraDetalle" (
        "Id" uuid NOT NULL,
        "OrdenCompraId" uuid NOT NULL,
        "IngredienteId" uuid NOT NULL,
        "CantidadSolicitada" numeric(10,3) NOT NULL,
        "CantidadRecibida" numeric(10,3),
        "PrecioUnitario" numeric(10,2) NOT NULL,
        CONSTRAINT "PK_OrdenesCompraDetalle" PRIMARY KEY ("Id"),
        CONSTRAINT "CK_OrdenCompraDetalle_CantidadRecibida" CHECK ("CantidadRecibida" IS NULL OR "CantidadRecibida" >= 0),
        CONSTRAINT "CK_OrdenCompraDetalle_CantidadSolicitada" CHECK ("CantidadSolicitada" > 0),
        CONSTRAINT "CK_OrdenCompraDetalle_PrecioUnitario" CHECK ("PrecioUnitario" >= 0),
        CONSTRAINT "FK_OrdenesCompraDetalle_Ingrediente_IngredienteId" FOREIGN KEY ("IngredienteId") REFERENCES "Ingrediente" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_OrdenesCompraDetalle_OrdenesCompra_OrdenCompraId" FOREIGN KEY ("OrdenCompraId") REFERENCES "OrdenesCompra" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Cuentas" (
        "Id" uuid NOT NULL,
        "PedidoId" uuid NOT NULL,
        "Numero" integer NOT NULL,
        "PropinaMonto" numeric(18,2) NOT NULL,
        "MetodoPago" character varying(20),
        "Estado" character varying(20) NOT NULL,
        "FechaPago" timestamp with time zone,
        "Version" bytea NOT NULL,
        CONSTRAINT "PK_Cuentas" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Cuentas_Pedido_PedidoId" FOREIGN KEY ("PedidoId") REFERENCES "Pedido" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "DetallePedido" (
        "Id" uuid NOT NULL,
        "ProductoId" uuid NOT NULL,
        "Cantidad" integer NOT NULL,
        "PrecioUnitario" numeric(10,2) NOT NULL,
        "Notas" character varying(250),
        "ModificacionesJson" text,
        "PedidoId" uuid,
        CONSTRAINT "PK_DetallePedido" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_DetallePedido_Pedido_PedidoId" FOREIGN KEY ("PedidoId") REFERENCES "Pedido" ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_DetallePedido_Producto_ProductoId" FOREIGN KEY ("ProductoId") REFERENCES "Producto" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "PedidosEstadosLog" (
        "Id" uuid NOT NULL,
        "PedidoId" uuid NOT NULL,
        "EstadoAnterior" character varying(20) NOT NULL,
        "EstadoNuevo" character varying(20) NOT NULL,
        "UsuarioId" uuid NOT NULL,
        "Notas" character varying(500),
        "FechaCambio" timestamp with time zone NOT NULL DEFAULT (NOW()),
        CONSTRAINT "PK_PedidosEstadosLog" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_PedidosEstadosLog_Pedido_PedidoId" FOREIGN KEY ("PedidoId") REFERENCES "Pedido" ("Id") ON DELETE CASCADE,
        CONSTRAINT "FK_PedidosEstadosLog_Usuarios_UsuarioId" FOREIGN KEY ("UsuarioId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "CuentaDetalle" (
        "Id" uuid NOT NULL,
        "CuentaId" uuid NOT NULL,
        "DetallePedidoId" uuid NOT NULL,
        "CantidadAsignada" integer NOT NULL,
        "PrecioUnitario" numeric NOT NULL,
        CONSTRAINT "PK_CuentaDetalle" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_CuentaDetalle_Cuentas_CuentaId" FOREIGN KEY ("CuentaId") REFERENCES "Cuentas" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE TABLE "Pagos" (
        "Id" uuid NOT NULL,
        "CuentaId" uuid NOT NULL,
        "Monto" numeric(18,2) NOT NULL,
        "PropinaMonto" numeric(18,2) NOT NULL,
        "Metodo" character varying(20) NOT NULL,
        "FechaPago" timestamp with time zone NOT NULL,
        "UsuarioId" uuid NOT NULL,
        CONSTRAINT "PK_Pagos" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_Pagos_Cuentas_CuentaId" FOREIGN KEY ("CuentaId") REFERENCES "Cuentas" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Auditorias_Fecha" ON "Auditorias" ("Fecha");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Auditorias_TablaAfectada_RegistroId" ON "Auditorias" ("TablaAfectada", "RegistroId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Auditorias_UsuarioId" ON "Auditorias" ("UsuarioId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_CategoriaProducto_Nombre" ON "CategoriaProducto" ("Nombre");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_CierresDia_Fecha" ON "CierresDia" ("Fecha");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_CierresDia_UsuarioId" ON "CierresDia" ("UsuarioId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_CombosProductos_ProductoId" ON "CombosProductos" ("ProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_CuentaDetalle_CuentaId" ON "CuentaDetalle" ("CuentaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Cuentas_PedidoId" ON "Cuentas" ("PedidoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Cuentas_PedidoId_Estado" ON "Cuentas" ("PedidoId", "Estado");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_DetallePedido_PedidoId" ON "DetallePedido" ("PedidoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_DetallePedido_ProductoId" ON "DetallePedido" ("ProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Ingrediente_Nombre" ON "Ingrediente" ("Nombre");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Ingrediente_ProveedorDefaultId" ON "Ingrediente" ("ProveedorDefaultId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_MermasDiarias_CierreDiaId" ON "MermasDiarias" ("CierreDiaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_MermasDiarias_IngredienteId" ON "MermasDiarias" ("IngredienteId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_MermasDiarias_UsuarioId" ON "MermasDiarias" ("UsuarioId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Mesa_Numero" ON "Mesa" ("Numero");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Mesa_ZonaId" ON "Mesa" ("ZonaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCocina_Estacion_Estado" ON "OrdenesCocina" ("Estacion", "Estado");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCocina_Estado_HoraRecibido" ON "OrdenesCocina" ("Estado", "HoraRecibido");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCompra_FechaSolicitud" ON "OrdenesCompra" ("FechaSolicitud");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCompra_ProveedorId" ON "OrdenesCompra" ("ProveedorId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCompra_UsuarioId" ON "OrdenesCompra" ("UsuarioId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCompraDetalle_IngredienteId" ON "OrdenesCompraDetalle" ("IngredienteId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_OrdenesCompraDetalle_OrdenCompraId" ON "OrdenesCompraDetalle" ("OrdenCompraId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Pagos_CuentaId" ON "Pagos" ("CuentaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Pedido_MesaId" ON "Pedido" ("MesaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_PedidosEstadosLog_FechaCambio" ON "PedidosEstadosLog" ("FechaCambio");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_PedidosEstadosLog_PedidoId" ON "PedidosEstadosLog" ("PedidoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_PedidosEstadosLog_UsuarioId" ON "PedidosEstadosLog" ("UsuarioId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Permisos_Nombre" ON "Permisos" ("Nombre");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Producto_CategoriaId" ON "Producto" ("CategoriaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_ProductoIngrediente_IngredienteId" ON "ProductoIngrediente" ("IngredienteId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_ProductosAlergenos_AlergenoId" ON "ProductosAlergenos" ("AlergenoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_ProductosAlergenos_ProductoId" ON "ProductosAlergenos" ("ProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_ProductosPreciosHistorial_FechaCambio" ON "ProductosPreciosHistorial" ("FechaCambio");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_ProductosPreciosHistorial_ProductoId" ON "ProductosPreciosHistorial" ("ProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_ProductosPreciosHistorial_UsuarioId" ON "ProductosPreciosHistorial" ("UsuarioId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_PromocionesProductos_ProductoId" ON "PromocionesProductos" ("ProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Proveedor_Nit" ON "Proveedor" ("Nit");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_RecetasIngredientes_IngredienteId" ON "RecetasIngredientes" ("IngredienteId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_RecetasIngredientes_RecetaProductoId" ON "RecetasIngredientes" ("RecetaProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_RecetasProductos_ProductoId" ON "RecetasProductos" ("ProductoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Roles_Nombre" ON "Roles" ("Nombre");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_RolesPermisos_PermisoId" ON "RolesPermisos" ("PermisoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Usuarios_Email" ON "Usuarios" ("Email");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE INDEX "IX_Usuarios_RolId" ON "Usuarios" ("RolId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_Usuarios_Username" ON "Usuarios" ("Username");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    CREATE UNIQUE INDEX "IX_ZonasSalon_Nombre" ON "ZonasSalon" ("Nombre");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529003902_InitialPostgres') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529003902_InitialPostgres', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529083829_AgregarReferenciaPosEnPago') THEN
    ALTER TABLE "Pagos" ADD "ReferenciaPos" character varying(100);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529083829_AgregarReferenciaPosEnPago') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529083829_AgregarReferenciaPosEnPago', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    ALTER TABLE "DetallePedido" ADD "DescuentoAplicado" numeric(10,2) NOT NULL DEFAULT 0.0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    ALTER TABLE "DetallePedido" ADD "PrecioOriginal" numeric(10,2) NOT NULL DEFAULT 0.0;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    ALTER TABLE "DetallePedido" ADD "PromocionNombre" character varying(150);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    CREATE TABLE "TurnosCaja" (
        "Id" uuid NOT NULL,
        "CajeroId" uuid NOT NULL,
        "FondoInicial" numeric(12,2) NOT NULL,
        "FechaApertura" timestamp with time zone NOT NULL,
        "FechaCierre" timestamp with time zone,
        "Cerrado" boolean NOT NULL,
        "EfectivoEsperado" numeric(12,2),
        "EfectivoContado" numeric(12,2),
        "Diferencia" numeric(12,2),
        "ObservacionCierre" character varying(500),
        "FirmaDigital" character varying(100),
        CONSTRAINT "PK_TurnosCaja" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_TurnosCaja_Usuarios_CajeroId" FOREIGN KEY ("CajeroId") REFERENCES "Usuarios" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    CREATE TABLE "MovimientosCaja" (
        "Id" uuid NOT NULL,
        "TurnoCajaId" uuid NOT NULL,
        "Tipo" character varying(50) NOT NULL,
        "Monto" numeric(12,2) NOT NULL,
        "Motivo" character varying(300) NOT NULL,
        "FechaHora" timestamp with time zone NOT NULL,
        "UsuarioId" uuid NOT NULL,
        CONSTRAINT "PK_MovimientosCaja" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_MovimientosCaja_TurnosCaja_TurnoCajaId" FOREIGN KEY ("TurnoCajaId") REFERENCES "TurnosCaja" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    CREATE INDEX "IX_MovimientosCaja_TurnoCajaId" ON "MovimientosCaja" ("TurnoCajaId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    CREATE INDEX "IX_TurnosCaja_CajeroId" ON "TurnosCaja" ("CajeroId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    CREATE INDEX "IX_TurnosCaja_Cerrado" ON "TurnosCaja" ("Cerrado");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110626_AgregarPromoEnDetallePedido') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529110626_AgregarPromoEnDetallePedido', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;

-- -----------------------------------------------------------------------------
-- Reparaci?n P0-D: la migraci?n 20260529110841_AgregarTurnoCaja duplicaba
-- operaciones ya aplicadas por 20260529110626_AgregarPromoEnDetallePedido.
-- Se conserva solo su registro en __EFMigrationsHistory para que EF no reintente
-- esas operaciones en una base creada desde este script final.
-- -----------------------------------------------------------------------------

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529110841_AgregarTurnoCaja') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529110841_AgregarTurnoCaja', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE TABLE "DevolucionesPago" (
        "Id" uuid NOT NULL,
        "PagoOriginalId" uuid NOT NULL,
        "MontoDevuelto" numeric(18,2) NOT NULL,
        "MetodoDevolucion" character varying(30) NOT NULL,
        "MotivoDevolucion" character varying(500) NOT NULL,
        "UsuarioSolicitaId" uuid NOT NULL,
        "UsuarioAutorizaId" uuid NOT NULL,
        "FechaHora" timestamp with time zone NOT NULL,
        "StockReintegrado" boolean NOT NULL,
        CONSTRAINT "PK_DevolucionesPago" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_DevolucionesPago_Pagos_PagoOriginalId" FOREIGN KEY ("PagoOriginalId") REFERENCES "Pagos" ("Id") ON DELETE RESTRICT
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE TABLE "MotivosDescuento" (
        "Id" uuid NOT NULL,
        "Nombre" character varying(100) NOT NULL,
        "Descripcion" character varying(300),
        "Activo" boolean NOT NULL,
        "CreatedAt" timestamp with time zone NOT NULL,
        CONSTRAINT "PK_MotivosDescuento" PRIMARY KEY ("Id")
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE TABLE "DescuentosAplicados" (
        "Id" uuid NOT NULL,
        "PedidoId" uuid NOT NULL,
        "DetallePedidoId" uuid,
        "MotivoId" uuid NOT NULL,
        "TipoDescuento" character varying(20) NOT NULL,
        "Valor" numeric(18,2) NOT NULL,
        "MontoAplicado" numeric(18,2) NOT NULL,
        "Estado" character varying(20) NOT NULL,
        "UsuarioSolicitaId" uuid NOT NULL,
        "UsuarioAutorizaId" uuid,
        "FechaSolicitud" timestamp with time zone NOT NULL,
        "FechaResolucion" timestamp with time zone,
        "NotaAutorizador" character varying(500),
        CONSTRAINT "PK_DescuentosAplicados" PRIMARY KEY ("Id"),
        CONSTRAINT "FK_DescuentosAplicados_MotivosDescuento_MotivoId" FOREIGN KEY ("MotivoId") REFERENCES "MotivosDescuento" ("Id") ON DELETE RESTRICT,
        CONSTRAINT "FK_DescuentosAplicados_Pedido_PedidoId" FOREIGN KEY ("PedidoId") REFERENCES "Pedido" ("Id") ON DELETE CASCADE
    );
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE INDEX "IX_DescuentosAplicados_Estado" ON "DescuentosAplicados" ("Estado");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE INDEX "IX_DescuentosAplicados_MotivoId" ON "DescuentosAplicados" ("MotivoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE INDEX "IX_DescuentosAplicados_PedidoId" ON "DescuentosAplicados" ("PedidoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE INDEX "IX_DevolucionesPago_FechaHora" ON "DevolucionesPago" ("FechaHora");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE INDEX "IX_DevolucionesPago_PagoOriginalId" ON "DevolucionesPago" ("PagoOriginalId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    CREATE INDEX "IX_MotivosDescuento_Nombre" ON "MotivosDescuento" ("Nombre");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112158_AgregarDescuentosYMotivos') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529112158_AgregarDescuentosYMotivos', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529112208_AgregarDevolucionesPago') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529112208_AgregarDevolucionesPago', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529190017_AgregarMeseroAsignadoPedido') THEN
    ALTER TABLE "Pedido" ADD "MeseroAsignadoId" uuid;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529190017_AgregarMeseroAsignadoPedido') THEN
    CREATE INDEX "IX_Pedido_MeseroAsignadoId" ON "Pedido" ("MeseroAsignadoId");
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529190017_AgregarMeseroAsignadoPedido') THEN
    ALTER TABLE "Pedido" ADD CONSTRAINT "FK_Pedido_Usuarios_MeseroAsignadoId" FOREIGN KEY ("MeseroAsignadoId") REFERENCES "Usuarios" ("Id") ON DELETE SET NULL;
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260529190017_AgregarMeseroAsignadoPedido') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260529190017_AgregarMeseroAsignadoPedido', '8.0.11');
    END IF;
END $EF$;
COMMIT;

START TRANSACTION;


DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260530042136_AgregarGuardasStockIngrediente') THEN
    ALTER TABLE "Ingrediente" ADD CONSTRAINT "CK_Ingrediente_StockActual_NoNegativo" CHECK ("StockActual" >= 0);
    END IF;
END $EF$;

DO $EF$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM "__EFMigrationsHistory" WHERE "MigrationId" = '20260530042136_AgregarGuardasStockIngrediente') THEN
    INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
    VALUES ('20260530042136_AgregarGuardasStockIngrediente', '8.0.11');
    END IF;
END $EF$;
COMMIT;


-- =============================================================================
-- P0-D SEED FINAL V3 - datos realistas para defensa y demo
-- =============================================================================

START TRANSACTION;

CREATE OR REPLACE FUNCTION public.lmd_seed_uuid(scope text, n integer)
RETURNS uuid
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT (
        substr(md5(scope || ':' || n::text), 1, 8) || '-' ||
        substr(md5(scope || ':' || n::text), 9, 4) || '-' ||
        substr(md5(scope || ':' || n::text), 13, 4) || '-' ||
        substr(md5(scope || ':' || n::text), 17, 4) || '-' ||
        substr(md5(scope || ':' || n::text), 21, 12)
    )::uuid;
$$;

SET TIME ZONE 'UTC';

-- 1. Configuración del restaurante
INSERT INTO "RestauranteConfigs" ("Id", "Nombre", "Direccion", "Telefono", "HorarioApertura", "HorarioCierre", "CantidadMesas", "DatosTicketJson", "PeriodoGraciaMinutos")
VALUES (1, 'La Mesa del Duque', 'Av. Principal #1, San Salvador', '2222-1111', '11:00', '23:00', 32,
        '{"nit":"0614-000000-001-0","moneda":"USD","mensaje":"Gracias por visitar La Mesa del Duque"}', 5)
ON CONFLICT ("Id") DO NOTHING;

-- 2. Roles, permisos y usuarios demo
INSERT INTO "Roles" ("Id", "Nombre", "Descripcion", "Activo") VALUES
    (lmd_seed_uuid('rol', 1), 'Administrador', 'Acceso total al sistema', TRUE),
    (lmd_seed_uuid('rol', 2), 'Encargado', 'Gestión de catálogo, mesas, inventario y operación', TRUE),
    (lmd_seed_uuid('rol', 3), 'Mesero', 'Atención de mesas, toma de pedidos y seguimiento de salón', TRUE),
    (lmd_seed_uuid('rol', 4), 'Cocinero', 'Gestión de órdenes por estación de cocina', TRUE),
    (lmd_seed_uuid('rol', 5), 'Cajero', 'Cobro, pagos, turnos y cierre de caja', TRUE),
    (lmd_seed_uuid('rol', 6), 'Gerente', 'Reportes, auditoría, métricas y supervisión', TRUE),
    (lmd_seed_uuid('rol', 7), 'Despacho', 'Entrega de pedidos listos y liberación de mesas', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Permisos" ("Id", "Nombre", "Modulo", "Descripcion")
SELECT
    lmd_seed_uuid('permiso', n),
    lower(modulo) || '.' || lower(replace(accion, ' ', '_')),
    modulo,
    accion || ' en módulo ' || modulo
FROM (
    SELECT n,
           (ARRAY['Productos','Recetas','Inventario','Proveedores','Compras','Pedidos','Mesas','Cocina','Caja','Pagos','Descuentos','Reportes','Dashboard','Usuarios','Roles','Auditoría','Cierres','Mermas','Promociones','Combos','Configuración','Notificaciones','Turnos','QR','Seguridad'])[((n - 1) % 25) + 1] AS modulo,
           (ARRAY['leer','crear','editar','desactivar','gestionar','autorizar','exportar','cerrar','despachar','revisar'])[((n - 1) % 10) + 1] AS accion
    FROM generate_series(1, 45) AS n
) p
ON CONFLICT ("Id") DO NOTHING;

-- Administrador recibe todo; los demás reciben subconjuntos operativos realistas.
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 1), lmd_seed_uuid('permiso', n) FROM generate_series(1, 45) AS n
ON CONFLICT DO NOTHING;
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 2), lmd_seed_uuid('permiso', n) FROM generate_series(1, 36) AS n WHERE n NOT IN (15,16,25,45)
ON CONFLICT DO NOTHING;
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 3), lmd_seed_uuid('permiso', n) FROM (VALUES (1),(2),(6),(7),(11),(12),(13),(17),(22),(23),(24)) AS x(n)
ON CONFLICT DO NOTHING;
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 4), lmd_seed_uuid('permiso', n) FROM (VALUES (1),(2),(8),(9),(22),(23),(24)) AS x(n)
ON CONFLICT DO NOTHING;
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 5), lmd_seed_uuid('permiso', n) FROM (VALUES (1),(6),(9),(10),(11),(12),(13),(17),(18),(21),(22),(23),(24),(37),(38)) AS x(n)
ON CONFLICT DO NOTHING;
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 6), lmd_seed_uuid('permiso', n) FROM generate_series(1, 45) AS n WHERE n NOT IN (24,25)
ON CONFLICT DO NOTHING;
INSERT INTO "RolesPermisos" ("RolId", "PermisoId")
SELECT lmd_seed_uuid('rol', 7), lmd_seed_uuid('permiso', n) FROM (VALUES (1),(6),(8),(9),(12),(13),(17),(22),(23),(24)) AS x(n)
ON CONFLICT DO NOTHING;

INSERT INTO "Usuarios" ("Id", "Username", "Email", "PasswordHash", "NombreCompleto", "RolId", "Activo") VALUES
    (lmd_seed_uuid('usuario', 1), 'admin', 'admin@mesadelduque.com', '$2a$12$xBHk.xqAKhq9EO.xyT.EfunWtPEzDgKXN10aJySOwrKDuq0RoPb.G', 'Administrador', lmd_seed_uuid('rol', 1), TRUE),
    (lmd_seed_uuid('usuario', 2), 'carlos', 'carlos@mesadelduque.com', '$2a$12$uHiGLY9b1l/mwynCvTZIM.IBVKg4cnxHy1LGjOIMxP5.jX5YghfL.', 'Carlos Encargado', lmd_seed_uuid('rol', 2), TRUE),
    (lmd_seed_uuid('usuario', 3), 'maria', 'maria@mesadelduque.com', '$2a$12$f4jV.vTz9HSFyMLIQOWN9OEmBz30VzdYXqaNE.QuW2kpZzYPNRX02', 'María Mesera', lmd_seed_uuid('rol', 3), TRUE),
    (lmd_seed_uuid('usuario', 4), 'pedro', 'pedro@mesadelduque.com', '$2a$12$/mqJrbwnXICDALxoTGRidOH3fDiQ59wqWZTMRcrHxa3U/.anuFeFq', 'Pedro Cocinero', lmd_seed_uuid('rol', 4), TRUE),
    (lmd_seed_uuid('usuario', 5), 'sofia', 'sofia@mesadelduque.com', '$2a$12$PA9Zada1RRBTxB76yHqnDOlhL5tXX8ahxBS2mIxpZHLVsWH4OerVm', 'Sofía Cajera', lmd_seed_uuid('rol', 5), TRUE),
    (lmd_seed_uuid('usuario', 6), 'luciana', 'luciana@mesadelduque.com', '$2a$12$YIu6SU58WfM9sa78tiTG4.Q8wZe2XRiSMX3ElOZ0OzHDrhoaV9ZcO', 'Luciana Gerente', lmd_seed_uuid('rol', 6), TRUE),
    (lmd_seed_uuid('usuario', 7), 'ana', 'ana@mesadelduque.com', '$2a$12$Msz1QY3FxUfIWAELEk.hE.b5MkZSw2jYsO7T7q/VOv.PeaWHOAdf6', 'Ana Despacho', lmd_seed_uuid('rol', 7), TRUE),
    (lmd_seed_uuid('usuario', 8), 'jorge', 'jorge@mesadelduque.com', '$2a$12$vo8ckQrFb06Or38c5CHTTOjMDymaeP7gswLwj2GK1qhS1q3f1TQDq', 'Jorge Supervisor', lmd_seed_uuid('rol', 2), TRUE),
    (lmd_seed_uuid('usuario', 9), 'elena', 'elena@mesadelduque.com', '$2a$12$M5qQ8hC5cy8qHugkKeoCtu9pkfGcHUEysGD5dzA.CJh298jyF66TS', 'Elena Inventario', lmd_seed_uuid('rol', 2), TRUE),
    (lmd_seed_uuid('usuario', 10), 'diego', 'diego@mesadelduque.com', '$2a$12$szo7nIEwbjzZooKVTrcpOeRmj0LZmx6YqwbQOt/CzjNR3vUXW.GTO', 'Diego Mesero Auxiliar', lmd_seed_uuid('rol', 3), TRUE),
    (lmd_seed_uuid('usuario', 11), 'valeria', 'valeria@mesadelduque.com', '$2a$12$GSm8Me.L.3GcmnQiuUdxCuwOYzZY8jRKVQanLUv8RZvmFyHmX.kDG', 'Valeria Barra', lmd_seed_uuid('rol', 4), TRUE),
    (lmd_seed_uuid('usuario', 12), 'fernando', 'fernando@mesadelduque.com', '$2a$12$stiZBYQq5lzhE5Ll5GAeNOp/h1/STuD4ICCuLp3Ym/aUbnfdq.gp.', 'Fernando Anfitrión', lmd_seed_uuid('rol', 3), TRUE)
ON CONFLICT ("Id") DO NOTHING;

-- 3. Zonas, mesas y catálogo gastronómico
INSERT INTO "ZonasSalon" ("Id", "Nombre", "Orden", "Activa") VALUES
    (lmd_seed_uuid('zona', 1), 'Terraza', 1, TRUE),
    (lmd_seed_uuid('zona', 2), 'Salón Principal', 2, TRUE),
    (lmd_seed_uuid('zona', 3), 'Reservados', 3, TRUE),
    (lmd_seed_uuid('zona', 4), 'Barra', 4, TRUE),
    (lmd_seed_uuid('zona', 5), 'Patio Interior', 5, TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Mesa" ("Id", "Numero", "Capacidad", "Estado", "Activa", "OcupadaDesde", "GraciaHasta", "PosicionX", "PosicionY", "ZonaId", "Forma", "Rotacion")
SELECT lmd_seed_uuid('mesa', n), n,
       CASE WHEN n IN (7,8,15,16,23,24,31,32) THEN 8 WHEN n % 5 = 0 THEN 2 ELSE 4 END,
       CASE WHEN n IN (3,11,19) THEN 'Reservada' WHEN n IN (6,14,22) THEN 'Ocupada' ELSE 'Disponible' END,
       TRUE,
       CASE WHEN n IN (6,14,22) THEN NOW() - ((20 + n) || ' minutes')::interval ELSE NULL END,
       NULL,
       80 + ((n - 1) % 8) * 120,
       80 + ((n - 1) / 8) * 110,
       lmd_seed_uuid('zona', ((n - 1) % 5) + 1),
       CASE WHEN n % 7 = 0 THEN 'Redonda' WHEN n % 6 = 0 THEN 'Bar' ELSE 'Cuadrada' END,
       CASE WHEN n % 4 = 0 THEN 90 ELSE 0 END
FROM generate_series(1, 32) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "CategoriaProducto" ("Id", "Nombre", "Descripcion", "OrdenDisplay", "Activo", "EstacionCocina") VALUES
    (lmd_seed_uuid('categoria', 1), 'Entradas', 'Aperitivos y entradas para compartir', 1, TRUE, 2),
    (lmd_seed_uuid('categoria', 2), 'Platos Fuertes', 'Platos principales de cocina caliente', 2, TRUE, 2),
    (lmd_seed_uuid('categoria', 3), 'Parrilla', 'Carnes y pescados a la parrilla', 3, TRUE, 0),
    (lmd_seed_uuid('categoria', 4), 'Pastas', 'Pastas y arroces preparados al momento', 4, TRUE, 2),
    (lmd_seed_uuid('categoria', 5), 'Ensaladas', 'Opciones frescas y ligeras', 5, TRUE, 1),
    (lmd_seed_uuid('categoria', 6), 'Bebidas', 'Bebidas sin alcohol', 6, TRUE, 3),
    (lmd_seed_uuid('categoria', 7), 'Cocteles', 'Coctelería y bebidas de autor', 7, TRUE, 3),
    (lmd_seed_uuid('categoria', 8), 'Postres', 'Postres de la casa', 8, TRUE, 1),
    (lmd_seed_uuid('categoria', 9), 'Desayunos', 'Servicio de mañana y brunch', 9, TRUE, 2),
    (lmd_seed_uuid('categoria', 10), 'Acompañantes', 'Guarniciones y extras', 10, TRUE, 2),
    (lmd_seed_uuid('categoria', 11), 'Infantil', 'Menú infantil', 11, TRUE, 2),
    (lmd_seed_uuid('categoria', 12), 'Especiales', 'Especiales de temporada', 12, TRUE, 4)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Producto" ("Id", "Nombre", "Precio", "CategoriaId", "Activo", "Descripcion", "ImagenUrl", "TiempoPreparacionMin")
SELECT
    lmd_seed_uuid('producto', n),
    base_nombre || ' ' || variante,
    ROUND((CASE categoria
        WHEN 1 THEN 6.50 WHEN 2 THEN 15.00 WHEN 3 THEN 18.00 WHEN 4 THEN 12.50
        WHEN 5 THEN 8.50 WHEN 6 THEN 2.50 WHEN 7 THEN 6.50 WHEN 8 THEN 5.50
        WHEN 9 THEN 6.75 WHEN 10 THEN 3.50 WHEN 11 THEN 4.50 ELSE 14.50 END
        + ((n % 7) * 1.35))::numeric, 2),
    lmd_seed_uuid('categoria', categoria),
    TRUE,
    base_nombre || ' ' || variante || ' preparado por La Mesa del Duque.',
    '/images/productos/' || lower(regexp_replace(base_nombre || '-' || variante, '[^a-zA-Z0-9]+', '-', 'g')) || '.jpg',
    CASE WHEN categoria = 6 THEN 1 WHEN categoria IN (7,8,10,11) THEN 5 ELSE 10 + (n % 16) END
FROM (
    SELECT n,
           ((n - 1) / 7) + 1 AS categoria,
           (ARRAY['Bruschetta','Croquetas','Ceviche','Solomillo','Pollo','Salmón','Ribeye','Picaña','Pulpo','Pasta Alfredo','Lasagna','Risotto','Ensalada César','Bowl de Quinoa','Agua Mineral','Limonada','Margarita','Mojito','Tiramisú','Flan','Huevos Benedictinos','Omelette','Papas Fritas','Yuca Frita','Mini Hamburguesa','Pasta Infantil','Paella','Menú Degustación'])[((n - 1) % 28) + 1] AS base_nombre,
           (ARRAY['Clásica','del Duque','de la Casa','Premium','Criolla','con Hierbas','Especial'])[((n - 1) % 7) + 1] AS variante
    FROM generate_series(1, 84) AS n
) p
ON CONFLICT ("Id") DO NOTHING;

-- 4. Proveedores e inventario: 120 ingredientes con stock y costo
INSERT INTO "Proveedor" ("Id", "Nombre", "Nit", "Contacto", "Telefono", "Email", "Direccion", "Activo") VALUES
    (lmd_seed_uuid('proveedor', 1), 'Distribuidora La Plaza', '0614-010101-101-1', 'Juan Mercado', '2288-1111', 'ventas@laplaza.com.sv', 'Av. Central #45, San Salvador', TRUE),
    (lmd_seed_uuid('proveedor', 2), 'Carnes Selectas S.A.', '0614-020202-202-2', 'Roberto Parrilla', '2288-2222', 'pedidos@carnesselectas.com.sv', 'Calle La Reforma #120, Santa Tecla', TRUE),
    (lmd_seed_uuid('proveedor', 3), 'Bebidas Premium', '0614-030303-303-3', 'Ana Licores', '2288-3333', 'info@bebidaspremium.com.sv', 'Blvd. Los Héroes #300, San Salvador', TRUE),
    (lmd_seed_uuid('proveedor', 4), 'Huerto Orgánico San Miguel', '0614-040404-404-4', 'Marta Campo', '2288-4444', 'ventas@huertoorganico.sv', 'Carretera Panamericana km 12', TRUE),
    (lmd_seed_uuid('proveedor', 5), 'Pescadería La Costa', '0614-050505-505-5', 'Ernesto Mar', '2288-5555', 'pedidos@lacosta.sv', 'Mercado del Mar local 14', TRUE),
    (lmd_seed_uuid('proveedor', 6), 'Lácteos El Valle', '0614-060606-606-6', 'Sonia Leche', '2288-6666', 'contacto@elvalle.sv', 'Cantón El Valle', TRUE),
    (lmd_seed_uuid('proveedor', 7), 'Panadería Aurora', '0614-070707-707-7', 'Luis Pan', '2288-7777', 'ventas@aurorapan.sv', 'Col. Escalón #77', TRUE),
    (lmd_seed_uuid('proveedor', 8), 'Especias del Mundo', '0614-080808-808-8', 'Claudia Aroma', '2288-8888', 'ventas@especiasmundo.sv', 'Centro Comercial Local 22', TRUE),
    (lmd_seed_uuid('proveedor', 9), 'Café Finca Alta', '0614-090909-909-9', 'Mateo Finca', '2288-9999', 'ventas@fincaalta.sv', 'Cordillera Apaneca', TRUE),
    (lmd_seed_uuid('proveedor', 10), 'Congelados Express', '0614-101010-010-0', 'Paula Frío', '2290-1010', 'pedidos@congeladosexpress.sv', 'Zona Industrial Bodega 8', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Ingrediente" ("Id", "Nombre", "UnidadMedida", "StockActual", "StockMinimo", "CostoUnitario", "ProveedorDefaultId", "Activo")
SELECT
    lmd_seed_uuid('ingrediente', n),
    nombre || CASE WHEN n > 60 THEN ' Premium' ELSE '' END,
    (ARRAY['kg','kg','manojo','kg','litro','kg','kg','unidad','kg','litro'])[((n - 1) % 10) + 1],
    ROUND((8 + (n % 17) * 3.25)::numeric, 3),
    ROUND((2 + (n % 5) * 0.75)::numeric, 3),
    ROUND((0.45 + (n % 23) * 0.85)::numeric, 2),
    lmd_seed_uuid('proveedor', ((n - 1) % 10) + 1),
    TRUE
FROM (
    SELECT n,
           (ARRAY['Pan baguette','Tomate','Albahaca fresca','Ajo','Aceite de oliva','Solomillo de res','Papas','Sal y pimienta','Mantequilla','Agua mineral','Mascarpone','Café espresso','Cacao en polvo','Huevos','Azúcar','Harina de trigo','Levadura','Queso mozzarella','Queso parmesano','Crema de leche','Jamón serrano','Pollo entero','Pechuga de pollo','Costilla de cerdo','Salmón fresco','Camarón','Pulpo','Atún fresco','Carne molida','Ribeye','Picaña','Chorizo artesanal','Arroz arborio','Arroz blanco','Pasta fettuccine','Pasta penne','Láminas de lasagna','Ravioli','Gnocchi','Salsa pomodoro','Salsa pesto','Hongos frescos','Espinaca','Lechuga romana','Mix de lechugas','Pepino','Cebolla morada','Aguacate','Limón','Naranja','Maracuyá','Frutos rojos','Manzana','Mora','Yogur natural','Granola','Miel','Chocolate oscuro','Vainilla','Caramelo'])[((n - 1) % 60) + 1] AS nombre
    FROM generate_series(1, 120) AS n
) i
ON CONFLICT ("Id") DO NOTHING;

-- 5. Alérgenos, recetas y composición de producto
INSERT INTO "Alergenos" ("Id", "Nombre", "Icono", "Activo") VALUES
    (lmd_seed_uuid('alergeno', 1), 'Gluten', '🌾', TRUE),
    (lmd_seed_uuid('alergeno', 2), 'Lácteos', '🥛', TRUE),
    (lmd_seed_uuid('alergeno', 3), 'Mariscos', '🦐', TRUE),
    (lmd_seed_uuid('alergeno', 4), 'Maní', '🥜', TRUE),
    (lmd_seed_uuid('alergeno', 5), 'Huevo', '🥚', TRUE),
    (lmd_seed_uuid('alergeno', 6), 'Soja', '🌱', TRUE),
    (lmd_seed_uuid('alergeno', 7), 'Sulfitos', '🍷', TRUE),
    (lmd_seed_uuid('alergeno', 8), 'Pescado', '🐟', TRUE),
    (lmd_seed_uuid('alergeno', 9), 'Frutos secos', '🌰', TRUE),
    (lmd_seed_uuid('alergeno', 10), 'Sésamo', '⚪', TRUE),
    (lmd_seed_uuid('alergeno', 11), 'Mostaza', '🟡', TRUE),
    (lmd_seed_uuid('alergeno', 12), 'Apio', '🥬', TRUE),
    (lmd_seed_uuid('alergeno', 13), 'Moluscos', '🦑', TRUE),
    (lmd_seed_uuid('alergeno', 14), 'Picante', '🌶️', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "RecetasProductos" ("Id", "ProductoId", "Instrucciones")
SELECT lmd_seed_uuid('receta', n), lmd_seed_uuid('producto', n),
       'Preparar mise en place, ejecutar cocción según estación, verificar alérgenos, emplatar y despachar con control de calidad.'
FROM generate_series(1, 84) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "RecetasIngredientes" ("Id", "IngredienteId", "CantidadRequerida", "RecetaProductoId")
SELECT lmd_seed_uuid('receta-ingrediente', p.n * 10 + slot),
       lmd_seed_uuid('ingrediente', ((p.n * 7 + slot * 11) % 120) + 1),
       CASE slot WHEN 1 THEN 0.120 WHEN 2 THEN 0.250 WHEN 3 THEN 0.050 ELSE 0.015 END,
       lmd_seed_uuid('receta', p.n)
FROM generate_series(1, 84) AS p(n)
CROSS JOIN generate_series(1, 4) AS slot
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "ProductoIngrediente" ("ProductoId", "IngredienteId", "CantidadRequerida")
SELECT lmd_seed_uuid('producto', p.n),
       lmd_seed_uuid('ingrediente', ((p.n * 7 + slot * 11) % 120) + 1),
       CASE slot WHEN 1 THEN 0.120 WHEN 2 THEN 0.250 WHEN 3 THEN 0.050 ELSE 0.015 END
FROM generate_series(1, 84) AS p(n)
CROSS JOIN generate_series(1, 4) AS slot
ON CONFLICT DO NOTHING;

INSERT INTO "ProductosAlergenos" ("Id", "ProductoId", "AlergenoId", "Justificacion")
SELECT lmd_seed_uuid('producto-alergeno', p.n * 10 + slot),
       lmd_seed_uuid('producto', p.n),
       lmd_seed_uuid('alergeno', ((p.n + slot * 3) % 14) + 1),
       'Detectado por ingredientes de receta y validado para información al cliente.'
FROM generate_series(1, 84) AS p(n)
CROSS JOIN generate_series(1, 2) AS slot
WHERE p.n % 3 <> 0 OR slot = 1
ON CONFLICT ("Id") DO NOTHING;


-- 6. Promociones, combos e historial de precios
INSERT INTO "Promociones" ("Id", "Nombre", "Descripcion", "TipoDescuento", "ValorDescuento", "FechaInicio", "FechaFin", "Activo") VALUES
    (lmd_seed_uuid('promocion', 1), 'Happy Hour Bar', 'Descuento vespertino en bebidas seleccionadas.', 'porcentaje', 20.00, DATE '2026-05-01', DATE '2026-06-30', TRUE),
    (lmd_seed_uuid('promocion', 2), 'Men? Ejecutivo', 'Promoci?n de almuerzo entre semana.', 'fijo', 2.50, DATE '2026-05-01', DATE '2026-07-31', TRUE),
    (lmd_seed_uuid('promocion', 3), 'Postre de Aniversario', 'Descuento en postres para celebraciones.', 'porcentaje', 15.00, DATE '2026-05-01', DATE '2026-12-31', TRUE),
    (lmd_seed_uuid('promocion', 4), 'Brunch Familiar', 'Beneficio para desayunos y men? infantil.', 'fijo', 3.00, DATE '2026-05-01', DATE '2026-08-31', TRUE),
    (lmd_seed_uuid('promocion', 5), 'Parrilla del Duque', 'Incentivo para cortes premium.', 'porcentaje', 10.00, DATE '2026-05-01', DATE '2026-06-15', TRUE),
    (lmd_seed_uuid('promocion', 6), 'Cliente Frecuente', 'Beneficio discrecional para clientes recurrentes.', 'porcentaje', 8.00, DATE '2026-05-01', DATE '2026-12-31', TRUE),
    (lmd_seed_uuid('promocion', 7), 'Temporada Marina', 'Promoci?n para pescados y mariscos.', 'fijo', 4.00, DATE '2026-05-10', DATE '2026-07-10', TRUE),
    (lmd_seed_uuid('promocion', 8), 'Cierre de Jornada', 'Oferta de baja demanda para rotaci?n de inventario.', 'porcentaje', 12.00, DATE '2026-05-01', DATE '2026-05-31', TRUE)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "PromocionesProductos" ("PromocionId", "ProductoId")
SELECT lmd_seed_uuid('promocion', promo_n),
       lmd_seed_uuid('producto', ((promo_n * 9 + slot * 5) % 84) + 1)
FROM generate_series(1, 8) AS promo_n
CROSS JOIN generate_series(1, 6) AS slot
ON CONFLICT DO NOTHING;

INSERT INTO "Combos" ("Id", "Nombre", "Descripcion", "PrecioCombo", "Activo", "FechaInicio", "FechaFin") VALUES
    (lmd_seed_uuid('combo', 1), 'Combo Ejecutivo Duque', 'Entrada, plato fuerte y bebida para almuerzo.', 18.90, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 2), 'Parrilla para Dos', 'Selecci?n de parrilla con acompa?antes.', 42.00, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 3), 'Brunch Familiar', 'Desayuno completo para cuatro personas.', 34.50, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 4), 'Mar y Tierra', 'Producto de mar, corte de res y guarnici?n.', 39.75, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 5), 'Dulce Final', 'Postre y caf? para cierre de comida.', 9.90, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 6), 'Infantil Completo', 'Plato infantil, bebida y postre peque?o.', 12.50, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 7), 'Cena de Autor', 'Especial de temporada con coctel de autor.', 31.90, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 8), 'Pasta y Copa', 'Pasta principal con bebida seleccionada.', 19.75, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 9), 'Compartir del Duque', 'Entradas variadas para centro de mesa.', 24.80, TRUE, DATE '2026-05-01', NULL),
    (lmd_seed_uuid('combo', 10), 'Ligero y Fresco', 'Ensalada premium con bebida natural.', 15.40, TRUE, DATE '2026-05-01', NULL)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "CombosProductos" ("ComboId", "ProductoId", "Cantidad")
SELECT lmd_seed_uuid('combo', combo_n),
       lmd_seed_uuid('producto', ((combo_n * 6 + slot * 8) % 84) + 1),
       CASE WHEN slot = 1 AND combo_n IN (2, 3, 9) THEN 2 ELSE 1 END
FROM generate_series(1, 10) AS combo_n
CROSS JOIN generate_series(1, 3) AS slot
ON CONFLICT DO NOTHING;

INSERT INTO "ProductosPreciosHistorial" ("Id", "ProductoId", "PrecioAnterior", "PrecioNuevo", "Razon", "UsuarioId", "FechaCambio")
SELECT lmd_seed_uuid('precio-historial', n),
       lmd_seed_uuid('producto', n),
       ROUND((p."Precio" * 0.94)::numeric, 2),
       p."Precio",
       CASE WHEN n % 2 = 0 THEN 'Ajuste por costo de proveedor' ELSE 'Actualizaci?n de men? de temporada' END,
       lmd_seed_uuid('usuario', CASE WHEN n % 3 = 0 THEN 6 ELSE 2 END),
       TIMESTAMPTZ '2026-05-10 09:00:00+00' + (n * INTERVAL '3 hours')
FROM generate_series(1, 50) AS n
JOIN "Producto" p ON p."Id" = lmd_seed_uuid('producto', n)
ON CONFLICT ("Id") DO NOTHING;

-- 7. Pedidos operativos: sal?n, para llevar, cocina, cuentas y pagos
INSERT INTO "Pedido" ("Id", "FechaCreacion", "TipoServicio", "MesaId", "Estado", "MeseroAsignadoId")
SELECT lmd_seed_uuid('pedido', n),
       TIMESTAMPTZ '2026-05-15 12:00:00+00' + (n * INTERVAL '95 minutes'),
       CASE WHEN n % 5 = 0 THEN 'ParaLlevar' ELSE 'ComerAqui' END,
       CASE WHEN n % 5 = 0 THEN NULL ELSE lmd_seed_uuid('mesa', ((n - 1) % 32) + 1) END,
       CASE
           WHEN n % 17 = 0 THEN 'AnuladoPago'
           WHEN n % 10 = 0 THEN 'Cancelado'
           WHEN n % 6 = 0 THEN 'EnCobro'
           WHEN n % 5 = 0 THEN 'Despachado'
           WHEN n % 4 = 0 THEN 'Pagado'
           WHEN n % 3 = 0 THEN 'Listo'
           WHEN n % 2 = 0 THEN 'EnPreparacion'
           ELSE 'Pendiente'
       END,
       lmd_seed_uuid('usuario', (ARRAY[3,10,12])[(n % 3) + 1])
FROM generate_series(1, 80) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "DetallePedido" ("Id", "ProductoId", "Cantidad", "PrecioUnitario", "Notas", "ModificacionesJson", "PedidoId", "PrecioOriginal", "DescuentoAplicado", "PromocionNombre")
WITH lineas AS (
    SELECT ((pedido_n - 1) * 3 + slot) AS linea_n,
           pedido_n,
           slot,
           ((pedido_n * 5 + slot * 7) % 84) + 1 AS producto_n
    FROM generate_series(1, 80) AS pedido_n
    CROSS JOIN generate_series(1, 3) AS slot
)
SELECT lmd_seed_uuid('detalle-pedido', linea_n),
       p."Id",
       CASE WHEN slot = 3 THEN 1 ELSE ((pedido_n + slot) % 3) + 1 END,
       p."Precio",
       CASE WHEN linea_n % 13 = 0 THEN 'Sin cebolla, verificar alergias' WHEN linea_n % 17 = 0 THEN 'T?rmino medio' ELSE NULL END,
       CASE WHEN linea_n % 11 = 0 THEN '{"sin":"cebolla","extra":"salsa de la casa"}' ELSE NULL END,
       lmd_seed_uuid('pedido', pedido_n),
       p."Precio",
       CASE WHEN linea_n % 11 = 0 THEN ROUND((p."Precio" * 0.10)::numeric, 2) ELSE 0.00 END,
       CASE WHEN linea_n % 11 = 0 THEN 'Cliente Frecuente' ELSE NULL END
FROM lineas l
JOIN "Producto" p ON p."Id" = lmd_seed_uuid('producto', l.producto_n)
WHERE linea_n <= 220
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "PedidosEstadosLog" ("Id", "PedidoId", "EstadoAnterior", "EstadoNuevo", "UsuarioId", "Notas", "FechaCambio")
SELECT lmd_seed_uuid('pedido-estado-log', (p.n * 10) + etapa),
       lmd_seed_uuid('pedido', p.n),
       CASE etapa WHEN 1 THEN 'Pendiente' WHEN 2 THEN 'EnPreparacion' ELSE 'Listo' END,
       CASE etapa WHEN 1 THEN 'EnPreparacion' WHEN 2 THEN 'Listo' ELSE
            CASE WHEN p.n % 4 = 0 THEN 'Pagado' ELSE 'Despachado' END END,
       lmd_seed_uuid('usuario', CASE WHEN etapa = 1 THEN 3 WHEN etapa = 2 THEN 4 ELSE 7 END),
       CASE WHEN etapa = 3 THEN 'Avance generado para trazabilidad operativa.' ELSE NULL END,
       TIMESTAMPTZ '2026-05-15 12:10:00+00' + (p.n * INTERVAL '95 minutes') + (etapa * INTERVAL '18 minutes')
FROM generate_series(1, 80) AS p(n)
CROSS JOIN generate_series(1, 3) AS etapa
WHERE p.n % 10 <> 0 AND (etapa < 3 OR p.n % 3 <> 1)
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "OrdenesCocina" ("Id", "PedidoId", "DetallePedidoId", "ProductoNombre", "Cantidad", "Notas", "Alergenos", "IngredientesQuitados", "IngredientesExtra", "CocineroId", "Estacion", "Estado", "HoraRecibido", "HoraListo", "MesaNumero", "TipoServicio", "Curso", "ProductoId", "TiempoPreparacionMin")
SELECT lmd_seed_uuid('orden-cocina', d.linea_n),
       lmd_seed_uuid('pedido', d.pedido_n),
       lmd_seed_uuid('detalle-pedido', d.linea_n),
       p."Nombre",
       dp."Cantidad",
       dp."Notas",
       CASE WHEN d.linea_n % 9 = 0 THEN 'Gluten,L?cteos' WHEN d.linea_n % 14 = 0 THEN 'Mariscos' ELSE NULL END,
       CASE WHEN d.linea_n % 11 = 0 THEN 'cebolla' ELSE NULL END,
       CASE WHEN d.linea_n % 11 = 0 THEN 'salsa de la casa' ELSE NULL END,
       CASE WHEN d.linea_n % 4 = 0 THEN 11 ELSE 4 END,
       ((d.producto_n - 1) % 5),
       CASE
           WHEN d.pedido_n % 10 = 0 THEN 4
           WHEN d.pedido_n % 3 = 0 THEN 2
           WHEN d.pedido_n % 2 = 0 THEN 1
           ELSE 0
       END,
       TIMESTAMPTZ '2026-05-15 12:05:00+00' + (d.pedido_n * INTERVAL '95 minutes'),
       CASE WHEN d.pedido_n % 2 = 0 OR d.pedido_n % 3 = 0 THEN TIMESTAMPTZ '2026-05-15 12:25:00+00' + (d.pedido_n * INTERVAL '95 minutes') ELSE NULL END,
       CASE WHEN d.pedido_n % 5 = 0 THEN NULL ELSE ((d.pedido_n - 1) % 32) + 1 END,
       CASE WHEN d.pedido_n % 5 = 0 THEN 'ParaLlevar' ELSE 'ComerAqui' END,
       CASE WHEN d.slot = 1 THEN 'Entrada' WHEN d.slot = 2 THEN 'Principal' ELSE 'Postre/Bebida' END,
       p."Id",
       p."TiempoPreparacionMin"
FROM (
    SELECT ((pedido_n - 1) * 3 + slot) AS linea_n,
           pedido_n,
           slot,
           ((pedido_n * 5 + slot * 7) % 84) + 1 AS producto_n
    FROM generate_series(1, 80) AS pedido_n
    CROSS JOIN generate_series(1, 3) AS slot
) d
JOIN "DetallePedido" dp ON dp."Id" = lmd_seed_uuid('detalle-pedido', d.linea_n)
JOIN "Producto" p ON p."Id" = dp."ProductoId"
WHERE d.linea_n <= 180
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Cuentas" ("Id", "PedidoId", "Numero", "PropinaMonto", "MetodoPago", "Estado", "FechaPago", "Version")
SELECT lmd_seed_uuid('cuenta', n),
       lmd_seed_uuid('pedido', n),
       1,
       CASE WHEN n % 4 = 0 OR n % 5 = 0 OR n % 17 = 0 THEN ROUND((2 + (n % 8) * 0.75)::numeric, 2) ELSE 0.00 END,
       CASE WHEN n % 4 = 0 OR n % 5 = 0 OR n % 17 = 0 THEN (ARRAY['Efectivo','Tarjeta','Transferencia','QR'])[(n % 4) + 1] ELSE NULL END,
       CASE WHEN n % 4 = 0 OR n % 5 = 0 OR n % 17 = 0 THEN 'Pagada' ELSE 'Abierta' END,
       CASE WHEN n % 4 = 0 OR n % 5 = 0 OR n % 17 = 0 THEN TIMESTAMPTZ '2026-05-15 13:20:00+00' + (n * INTERVAL '95 minutes') ELSE NULL END,
       decode('', 'hex')
FROM generate_series(1, 80) AS n
WHERE n % 10 <> 0
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "CuentaDetalle" ("Id", "CuentaId", "DetallePedidoId", "CantidadAsignada", "PrecioUnitario")
SELECT lmd_seed_uuid('cuenta-detalle', d.linea_n),
       lmd_seed_uuid('cuenta', d.pedido_n),
       lmd_seed_uuid('detalle-pedido', d.linea_n),
       dp."Cantidad",
       dp."PrecioUnitario"
FROM (
    SELECT ((pedido_n - 1) * 3 + slot) AS linea_n,
           pedido_n
    FROM generate_series(1, 80) AS pedido_n
    CROSS JOIN generate_series(1, 3) AS slot
) d
JOIN "DetallePedido" dp ON dp."Id" = lmd_seed_uuid('detalle-pedido', d.linea_n)
JOIN "Cuentas" c ON c."Id" = lmd_seed_uuid('cuenta', d.pedido_n)
WHERE d.linea_n <= 220
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Pagos" ("Id", "CuentaId", "Monto", "PropinaMonto", "Metodo", "FechaPago", "UsuarioId", "ReferenciaPos")
WITH totales AS (
    SELECT c."Id" AS cuenta_id,
           c."Numero" AS cuenta_numero,
           c."PedidoId" AS pedido_id,
           c."PropinaMonto",
           c."MetodoPago",
           c."FechaPago",
           SUM(cd."CantidadAsignada" * cd."PrecioUnitario") AS subtotal
    FROM "Cuentas" c
    JOIN "CuentaDetalle" cd ON cd."CuentaId" = c."Id"
    WHERE c."Estado" = 'Pagada'
    GROUP BY c."Id", c."Numero", c."PedidoId", c."PropinaMonto", c."MetodoPago", c."FechaPago"
)
SELECT lmd_seed_uuid('pago', (ROW_NUMBER() OVER (ORDER BY t."FechaPago", t.cuenta_id))::integer),
       t.cuenta_id,
       ROUND((t.subtotal + t."PropinaMonto")::numeric, 2),
       t."PropinaMonto",
       t."MetodoPago",
       t."FechaPago",
       lmd_seed_uuid('usuario', 5),
       CASE WHEN t."MetodoPago" = 'Tarjeta' THEN 'POS-' || upper(substr(md5(t.cuenta_id::text), 1, 10)) ELSE NULL END
FROM totales t
ON CONFLICT ("Id") DO NOTHING;

-- 8. Caja, descuentos, devoluciones y cierres diarios
INSERT INTO "TurnosCaja" ("Id", "CajeroId", "FondoInicial", "FechaApertura", "FechaCierre", "Cerrado", "EfectivoEsperado", "EfectivoContado", "Diferencia", "ObservacionCierre", "FirmaDigital")
SELECT lmd_seed_uuid('turno-caja', n),
       lmd_seed_uuid('usuario', 5),
       150.00 + (n % 4) * 25.00,
       TIMESTAMPTZ '2026-05-15 10:30:00+00' + ((n - 1) * INTERVAL '1 day'),
       CASE WHEN n <= 12 THEN TIMESTAMPTZ '2026-05-15 22:30:00+00' + ((n - 1) * INTERVAL '1 day') ELSE NULL END,
       n <= 12,
       700.00 + (n * 37.25),
       CASE WHEN n <= 12 THEN 700.00 + (n * 37.25) + CASE WHEN n % 5 = 0 THEN -2.00 ELSE 0.00 END ELSE NULL END,
       CASE WHEN n <= 12 THEN CASE WHEN n % 5 = 0 THEN -2.00 ELSE 0.00 END ELSE NULL END,
       CASE WHEN n % 5 = 0 THEN 'Diferencia menor por redondeo validada en cierre.' ELSE NULL END,
       CASE WHEN n <= 12 THEN md5('turno-caja:' || n::text || ':firma') ELSE NULL END
FROM generate_series(1, 14) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "MovimientosCaja" ("Id", "TurnoCajaId", "Tipo", "Monto", "Motivo", "FechaHora", "UsuarioId")
SELECT lmd_seed_uuid('movimiento-caja', (turno_n * 10) + slot),
       lmd_seed_uuid('turno-caja', turno_n),
       CASE slot WHEN 1 THEN 'Ingreso' WHEN 2 THEN 'Egreso' ELSE 'Ajuste' END,
       ROUND((CASE slot WHEN 1 THEN 45.00 + turno_n * 3.10 WHEN 2 THEN 18.00 + turno_n * 1.20 ELSE 5.00 + (turno_n % 4) END)::numeric, 2),
       CASE slot WHEN 1 THEN 'Fondo adicional por alta demanda' WHEN 2 THEN 'Compra menor autorizada' ELSE 'Correcci?n de arqueo' END,
       TIMESTAMPTZ '2026-05-15 11:15:00+00' + ((turno_n - 1) * INTERVAL '1 day') + (slot * INTERVAL '3 hours'),
       lmd_seed_uuid('usuario', CASE WHEN slot = 2 THEN 2 ELSE 5 END)
FROM generate_series(1, 14) AS turno_n
CROSS JOIN generate_series(1, 3) AS slot
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "MotivosDescuento" ("Id", "Nombre", "Descripcion", "Activo", "CreatedAt") VALUES
    (lmd_seed_uuid('motivo-descuento', 1), 'Error de cocina', 'Producto lleg? fr?o, incorrecto o tarde.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 2), 'Cliente VIP', 'Cliente frecuente o de alto valor.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 3), 'Aniversario o celebraci?n', 'Descuento por ocasi?n especial del cliente.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 4), 'Cortes?a de la casa', 'Obsequio discrecional del establecimiento.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 5), 'Inconveniencia al cliente', 'Compensaci?n por demora o problema de servicio.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 6), 'Promoci?n manual', 'Ajuste comercial autorizado por gerencia.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 7), 'Producto agotado parcial', 'Compensaci?n por sustituci?n de ingrediente.', TRUE, TIMESTAMPTZ '2026-05-01 08:00:00+00'),
    (lmd_seed_uuid('motivo-descuento', 8), 'Capacitaci?n interna', 'Descuento de entrenamiento para simulaci?n operativa.', FALSE, TIMESTAMPTZ '2026-05-01 08:00:00+00')
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "DescuentosAplicados" ("Id", "PedidoId", "DetallePedidoId", "MotivoId", "TipoDescuento", "Valor", "MontoAplicado", "Estado", "UsuarioSolicitaId", "UsuarioAutorizaId", "FechaSolicitud", "FechaResolucion", "NotaAutorizador")
SELECT lmd_seed_uuid('descuento-aplicado', n),
       lmd_seed_uuid('pedido', ((n * 3) % 80) + 1),
       CASE WHEN n % 2 = 0 THEN lmd_seed_uuid('detalle-pedido', ((n * 7) % 220) + 1) ELSE NULL END,
       lmd_seed_uuid('motivo-descuento', ((n - 1) % 7) + 1),
       CASE WHEN n % 3 = 0 THEN 'fijo' ELSE 'porcentaje' END,
       CASE WHEN n % 3 = 0 THEN 2.50 + (n % 4) ELSE 5.00 + (n % 5) * 2 END,
       ROUND((3.00 + (n % 9) * 1.35)::numeric, 2),
       CASE WHEN n % 8 = 0 THEN 'Rechazado' WHEN n % 5 = 0 THEN 'Pendiente' ELSE 'Aprobado' END,
       lmd_seed_uuid('usuario', (ARRAY[3,10,12])[(n % 3) + 1]),
       CASE WHEN n % 5 = 0 THEN NULL ELSE lmd_seed_uuid('usuario', CASE WHEN n % 2 = 0 THEN 6 ELSE 2 END) END,
       TIMESTAMPTZ '2026-05-15 14:00:00+00' + (n * INTERVAL '5 hours'),
       CASE WHEN n % 5 = 0 THEN NULL ELSE TIMESTAMPTZ '2026-05-15 14:12:00+00' + (n * INTERVAL '5 hours') END,
       CASE WHEN n % 8 = 0 THEN 'No procede por pol?tica vigente.' WHEN n % 5 = 0 THEN NULL ELSE 'Autorizado para preservar experiencia del cliente.' END
FROM generate_series(1, 24) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "DevolucionesPago" ("Id", "PagoOriginalId", "MontoDevuelto", "MetodoDevolucion", "MotivoDevolucion", "UsuarioSolicitaId", "UsuarioAutorizaId", "FechaHora", "StockReintegrado")
SELECT lmd_seed_uuid('devolucion-pago', n),
       lmd_seed_uuid('pago', n * 3),
       ROUND((5.00 + n * 2.25)::numeric, 2),
       CASE WHEN n % 2 = 0 THEN 'tarjeta' ELSE 'efectivo' END,
       CASE WHEN n % 3 = 0 THEN 'Anulaci?n parcial por error en producto.' ELSE 'Correcci?n de cobro autorizada.' END,
       lmd_seed_uuid('usuario', 5),
       lmd_seed_uuid('usuario', 6),
       TIMESTAMPTZ '2026-05-16 16:00:00+00' + (n * INTERVAL '11 hours'),
       n % 2 = 0
FROM generate_series(1, 8) AS n
WHERE EXISTS (SELECT 1 FROM "Pagos" p WHERE p."Id" = lmd_seed_uuid('pago', n * 3))
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "CierresDia" ("Id", "Fecha", "TotalVentas", "TotalVentasEfectivo", "TotalVentasTarjeta", "TotalPedidos", "TotalPedidosCancelados", "TotalMermaValorizada", "ResumenJson", "UsuarioId", "EfectivoReal", "TarjetaReal", "DiferenciaEfectivo", "DiferenciaTarjeta", "EsCerrado", "CerradoEn", "Observacion")
SELECT lmd_seed_uuid('cierre-dia', n),
       DATE '2026-05-15' + ((n - 1) * INTERVAL '1 day'),
       ROUND((850.00 + n * 73.45)::numeric, 2),
       ROUND((360.00 + n * 29.15)::numeric, 2),
       ROUND((490.00 + n * 44.30)::numeric, 2),
       18 + (n % 9),
       CASE WHEN n % 6 = 0 THEN 2 ELSE n % 3 END,
       ROUND((15.00 + n * 2.40)::numeric, 2),
       json_build_object('pedidos_salon', 12 + n, 'pedidos_para_llevar', 4 + (n % 5), 'ticket_promedio', ROUND((32.50 + n)::numeric, 2))::text,
       lmd_seed_uuid('usuario', 6),
       ROUND((360.00 + n * 29.15 + CASE WHEN n % 5 = 0 THEN -2.00 ELSE 0.00 END)::numeric, 2),
       ROUND((490.00 + n * 44.30)::numeric, 2),
       CASE WHEN n % 5 = 0 THEN -2.00 ELSE 0.00 END,
       0.00,
       n <= 12,
       CASE WHEN n <= 12 THEN TIMESTAMPTZ '2026-05-15 23:00:00+00' + ((n - 1) * INTERVAL '1 day') ELSE NULL END,
       CASE WHEN n % 5 = 0 THEN 'Diferencia menor validada por gerencia.' ELSE NULL END
FROM generate_series(1, 14) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "MermasDiarias" ("Id", "CierreDiaId", "IngredienteId", "CantidadDescartada", "CostoEstimado", "UsuarioId", "Notas", "Tipo", "Lote", "CreatedAt")
SELECT lmd_seed_uuid('merma-diaria', n),
       lmd_seed_uuid('cierre-dia', ((n - 1) % 14) + 1),
       lmd_seed_uuid('ingrediente', ((n * 7) % 120) + 1),
       ROUND((0.250 + (n % 6) * 0.125)::numeric, 3),
       ROUND((2.00 + (n % 9) * 1.15)::numeric, 2),
       lmd_seed_uuid('usuario', CASE WHEN n % 3 = 0 THEN 9 ELSE 4 END),
       CASE WHEN n % 4 = 0 THEN 'Merma documentada durante cierre de estaci?n.' ELSE NULL END,
       (ARRAY['Caducacion','DanoEnvio','DanoManejo','MalEstado','ComidaMalPreparada','ComidaEquivocada','ComidaQuemada','ComidaDesechada','SobranteJornada','Otro'])[(n % 10) + 1],
       'L-' || to_char(DATE '2026-05-01' + (n * INTERVAL '1 day'), 'YYYYMMDD') || '-' || lpad(n::text, 3, '0'),
       TIMESTAMPTZ '2026-05-15 21:00:00+00' + (n * INTERVAL '7 hours')
FROM generate_series(1, 45) AS n
ON CONFLICT ("Id") DO NOTHING;

-- 9. Compras, abastecimiento y auditor?a
INSERT INTO "OrdenesCompra" ("Id", "ProveedorId", "Estado", "FechaSolicitud", "FechaRecepcion", "Notas", "ImpactoFallo", "UsuarioId", "CreatedAt", "UpdatedAt")
SELECT lmd_seed_uuid('orden-compra', n),
       lmd_seed_uuid('proveedor', ((n - 1) % 10) + 1),
       (ARRAY['solicitado','en_camino','recibido','fallo'])[(n % 4) + 1],
       TIMESTAMPTZ '2026-05-01 08:00:00+00' + (n * INTERVAL '18 hours'),
       CASE WHEN (ARRAY['solicitado','en_camino','recibido','fallo'])[(n % 4) + 1] = 'recibido' THEN TIMESTAMPTZ '2026-05-02 11:00:00+00' + (n * INTERVAL '18 hours') ELSE NULL END,
       CASE WHEN n % 3 = 0 THEN 'Compra por reposici?n de stock cr?tico.' ELSE 'Abastecimiento programado.' END,
       CASE WHEN (ARRAY['solicitado','en_camino','recibido','fallo'])[(n % 4) + 1] = 'fallo' THEN 'Proveedor no cumpli? ventana de entrega; se activ? proveedor alterno.' ELSE NULL END,
       lmd_seed_uuid('usuario', 9),
       TIMESTAMPTZ '2026-05-01 08:00:00+00' + (n * INTERVAL '18 hours'),
       TIMESTAMPTZ '2026-05-01 10:00:00+00' + (n * INTERVAL '18 hours')
FROM generate_series(1, 20) AS n
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "OrdenesCompraDetalle" ("Id", "OrdenCompraId", "IngredienteId", "CantidadSolicitada", "CantidadRecibida", "PrecioUnitario")
SELECT lmd_seed_uuid('orden-compra-detalle', (orden_n * 10) + slot),
       lmd_seed_uuid('orden-compra', orden_n),
       lmd_seed_uuid('ingrediente', ((orden_n * 9 + slot * 4) % 120) + 1),
       ROUND((5.000 + slot * 2.500 + (orden_n % 3))::numeric, 3),
       CASE WHEN orden_n % 4 = 3 THEN ROUND((5.000 + slot * 2.500 + (orden_n % 3))::numeric, 3) ELSE NULL END,
       ROUND((1.25 + ((orden_n + slot) % 12) * 0.80)::numeric, 2)
FROM generate_series(1, 20) AS orden_n
CROSS JOIN generate_series(1, 3) AS slot
ON CONFLICT ("Id") DO NOTHING;

INSERT INTO "Auditorias" ("Id", "TablaAfectada", "RegistroId", "Accion", "DatosAnteriores", "DatosNuevos", "UsuarioId", "IpAddress", "Fecha") OVERRIDING SYSTEM VALUE
SELECT n,
       (ARRAY['Pedido','DetallePedido','Pagos','Ingrediente','Mesa','Cuentas','TurnosCaja','DescuentosAplicados'])[(n % 8) + 1],
       CASE
           WHEN n % 8 = 0 THEN lmd_seed_uuid('pedido', ((n % 80) + 1))
           WHEN n % 8 = 1 THEN lmd_seed_uuid('detalle-pedido', ((n % 220) + 1))
           WHEN n % 8 = 2 THEN lmd_seed_uuid('pago', ((n % 24) + 1))
           WHEN n % 8 = 3 THEN lmd_seed_uuid('ingrediente', ((n % 120) + 1))
           WHEN n % 8 = 4 THEN lmd_seed_uuid('mesa', ((n % 32) + 1))
           WHEN n % 8 = 5 THEN lmd_seed_uuid('cuenta', ((n % 72) + 1))
           WHEN n % 8 = 6 THEN lmd_seed_uuid('turno-caja', ((n % 14) + 1))
           ELSE lmd_seed_uuid('descuento-aplicado', ((n % 24) + 1))
       END,
       (ARRAY['INSERT','UPDATE','DELETE'])[(n % 3) + 1],
       CASE WHEN n % 3 = 1 THEN jsonb_build_object('estado', 'anterior', 'monto', n * 1.25) ELSE NULL END,
       jsonb_build_object('estado', 'nuevo', 'monto', n * 1.35, 'origen', 'seed-final-v3'),
       lmd_seed_uuid('usuario', ((n % 12) + 1)),
       '192.168.10.' || ((n % 200) + 10)::text,
       TIMESTAMPTZ '2026-05-15 08:00:00+00' + (n * INTERVAL '2 hours')
FROM generate_series(1, 120) AS n
ON CONFLICT ("Id") DO NOTHING;

SELECT setval(pg_get_serial_sequence('"Auditorias"', 'Id'), GREATEST((SELECT COALESCE(MAX("Id"), 1) FROM "Auditorias"), 1), true);

-- 10. Validaci?n m?nima del paquete final
DO $$
DECLARE
    faltantes text := '';
BEGIN
    IF (SELECT COUNT(*) FROM "RestauranteConfigs") < 1 THEN faltantes := faltantes || ' RestauranteConfigs'; END IF;
    IF (SELECT COUNT(*) FROM "Roles") < 7 THEN faltantes := faltantes || ' Roles'; END IF;
    IF (SELECT COUNT(*) FROM "Permisos") < 45 THEN faltantes := faltantes || ' Permisos'; END IF;
    IF (SELECT COUNT(*) FROM "RolesPermisos") < 160 THEN faltantes := faltantes || ' RolesPermisos'; END IF;
    IF (SELECT COUNT(*) FROM "Usuarios") < 12 THEN faltantes := faltantes || ' Usuarios'; END IF;
    IF (SELECT COUNT(*) FROM "Mesa") < 32 THEN faltantes := faltantes || ' Mesa'; END IF;
    IF (SELECT COUNT(*) FROM "Producto") < 84 THEN faltantes := faltantes || ' Producto'; END IF;
    IF (SELECT COUNT(*) FROM "Ingrediente") < 120 THEN faltantes := faltantes || ' Ingrediente'; END IF;
    IF (SELECT COUNT(*) FROM "RecetasIngredientes") < 336 THEN faltantes := faltantes || ' RecetasIngredientes'; END IF;
    IF (SELECT COUNT(*) FROM "PromocionesProductos") < 48 THEN faltantes := faltantes || ' PromocionesProductos'; END IF;
    IF (SELECT COUNT(*) FROM "CombosProductos") < 30 THEN faltantes := faltantes || ' CombosProductos'; END IF;
    IF (SELECT COUNT(*) FROM "Pedido") < 80 THEN faltantes := faltantes || ' Pedido'; END IF;
    IF (SELECT COUNT(*) FROM "DetallePedido") < 220 THEN faltantes := faltantes || ' DetallePedido'; END IF;
    IF (SELECT COUNT(*) FROM "Cuentas") < 72 THEN faltantes := faltantes || ' Cuentas'; END IF;
    IF (SELECT COUNT(*) FROM "Pagos") < 24 THEN faltantes := faltantes || ' Pagos'; END IF;
    IF (SELECT COUNT(*) FROM "TurnosCaja") < 14 THEN faltantes := faltantes || ' TurnosCaja'; END IF;
    IF (SELECT COUNT(*) FROM "MovimientosCaja") < 42 THEN faltantes := faltantes || ' MovimientosCaja'; END IF;
    IF (SELECT COUNT(*) FROM "CierresDia") < 14 THEN faltantes := faltantes || ' CierresDia'; END IF;
    IF (SELECT COUNT(*) FROM "MermasDiarias") < 45 THEN faltantes := faltantes || ' MermasDiarias'; END IF;
    IF (SELECT COUNT(*) FROM "OrdenesCompra") < 20 THEN faltantes := faltantes || ' OrdenesCompra'; END IF;
    IF (SELECT COUNT(*) FROM "OrdenesCompraDetalle") < 60 THEN faltantes := faltantes || ' OrdenesCompraDetalle'; END IF;
    IF (SELECT COUNT(*) FROM "Auditorias") < 120 THEN faltantes := faltantes || ' Auditorias'; END IF;

    IF faltantes <> '' THEN
        RAISE EXCEPTION 'Seed final incompleto. Tablas bajo m?nimo:%', faltantes;
    END IF;
END $$;

-- Consulta ?til post-ejecuci?n: snapshot de conteos por tabla principal.
SELECT * FROM (VALUES
    ('RestauranteConfigs', (SELECT COUNT(*) FROM "RestauranteConfigs")),
    ('Roles', (SELECT COUNT(*) FROM "Roles")),
    ('Permisos', (SELECT COUNT(*) FROM "Permisos")),
    ('RolesPermisos', (SELECT COUNT(*) FROM "RolesPermisos")),
    ('Usuarios', (SELECT COUNT(*) FROM "Usuarios")),
    ('ZonasSalon', (SELECT COUNT(*) FROM "ZonasSalon")),
    ('Mesa', (SELECT COUNT(*) FROM "Mesa")),
    ('CategoriaProducto', (SELECT COUNT(*) FROM "CategoriaProducto")),
    ('Producto', (SELECT COUNT(*) FROM "Producto")),
    ('Proveedor', (SELECT COUNT(*) FROM "Proveedor")),
    ('Ingrediente', (SELECT COUNT(*) FROM "Ingrediente")),
    ('Alergenos', (SELECT COUNT(*) FROM "Alergenos")),
    ('RecetasProductos', (SELECT COUNT(*) FROM "RecetasProductos")),
    ('RecetasIngredientes', (SELECT COUNT(*) FROM "RecetasIngredientes")),
    ('ProductoIngrediente', (SELECT COUNT(*) FROM "ProductoIngrediente")),
    ('ProductosAlergenos', (SELECT COUNT(*) FROM "ProductosAlergenos")),
    ('Promociones', (SELECT COUNT(*) FROM "Promociones")),
    ('PromocionesProductos', (SELECT COUNT(*) FROM "PromocionesProductos")),
    ('Combos', (SELECT COUNT(*) FROM "Combos")),
    ('CombosProductos', (SELECT COUNT(*) FROM "CombosProductos")),
    ('Pedido', (SELECT COUNT(*) FROM "Pedido")),
    ('DetallePedido', (SELECT COUNT(*) FROM "DetallePedido")),
    ('OrdenesCocina', (SELECT COUNT(*) FROM "OrdenesCocina")),
    ('Cuentas', (SELECT COUNT(*) FROM "Cuentas")),
    ('CuentaDetalle', (SELECT COUNT(*) FROM "CuentaDetalle")),
    ('Pagos', (SELECT COUNT(*) FROM "Pagos")),
    ('TurnosCaja', (SELECT COUNT(*) FROM "TurnosCaja")),
    ('MovimientosCaja', (SELECT COUNT(*) FROM "MovimientosCaja")),
    ('MotivosDescuento', (SELECT COUNT(*) FROM "MotivosDescuento")),
    ('DescuentosAplicados', (SELECT COUNT(*) FROM "DescuentosAplicados")),
    ('DevolucionesPago', (SELECT COUNT(*) FROM "DevolucionesPago")),
    ('CierresDia', (SELECT COUNT(*) FROM "CierresDia")),
    ('MermasDiarias', (SELECT COUNT(*) FROM "MermasDiarias")),
    ('OrdenesCompra', (SELECT COUNT(*) FROM "OrdenesCompra")),
    ('OrdenesCompraDetalle', (SELECT COUNT(*) FROM "OrdenesCompraDetalle")),
    ('ProductosPreciosHistorial', (SELECT COUNT(*) FROM "ProductosPreciosHistorial")),
    ('PedidosEstadosLog', (SELECT COUNT(*) FROM "PedidosEstadosLog")),
    ('Auditorias', (SELECT COUNT(*) FROM "Auditorias"))
) AS conteos(tabla, registros)
ORDER BY tabla;

DROP FUNCTION IF EXISTS public.lmd_seed_uuid(text, integer);

COMMIT;
