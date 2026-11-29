-- ============================================================================
-- Planner - Configuración de Neon para la Data API
-- ============================================================================
-- Ejecutar DESPUÉS de:
--   1. Crear el proyecto/base de datos en Neon.
--   2. Ejecutar database/schema.sql.
--   3. Habilitar la Data API en la consola de Neon.
--
-- Este script:
--   - Crea el usuario demo con id = 1 (el que usa NEON_USUARIO_ID).
--   - Crea categorías iniciales para el formulario.
--   - Concede permisos al rol `authenticated` de la Data API.
--   - Habilita RLS con políticas de DEMOSTRACIÓN.
--
-- ADVERTENCIA:
-- Las políticas de este archivo permiten que cualquier usuario autenticado
-- lea y escriba todas las filas. Sirven para la demo del taller con un único
-- usuario (id = 1), NO para producción. Para producción, cambia usuario_id a
-- TEXT/UUID y usa auth.user_id() en las políticas.
-- ============================================================================

BEGIN;

-- La Data API crea/gestiona este rol al habilitarse. Si no existe, el script
-- falla con un mensaje claro en lugar de crear un rol incompatible.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN
        RAISE EXCEPTION
            'El rol "authenticated" no existe. Habilita primero la Data API en Neon y vuelve a ejecutar este script.';
    END IF;
END
$$;

-- ----------------------------------------------------------------------------
-- Usuario demo
-- ----------------------------------------------------------------------------
-- Se usa OVERRIDING SYSTEM VALUE para garantizar exactamente id = 1, que es
-- el valor por defecto de NEON_USUARIO_ID en la app.
-- password_hash es solo un marcador heredado del esquema: Neon Auth gestiona
-- las credenciales en el esquema neon_auth, no en esta columna.
INSERT INTO public.usuarios (id, nombre, email, password_hash)
OVERRIDING SYSTEM VALUE
VALUES (
    1,
    'Usuario Demo',
    'demo@planner.local',
    'demo-sin-login'
)
ON CONFLICT DO NOTHING;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.usuarios WHERE id = 1) THEN
        RAISE EXCEPTION
            'No se pudo crear el usuario con id = 1. Revisa si el email demo@planner.local ya existe con otro id.';
    END IF;
END
$$;

-- Deja la secuencia lista para el siguiente usuario.
SELECT setval(
    pg_get_serial_sequence('public.usuarios', 'id')::regclass,
    GREATEST((SELECT COALESCE(MAX(id), 1) FROM public.usuarios), 1),
    true
);

-- ----------------------------------------------------------------------------
-- Categorías iniciales
-- ----------------------------------------------------------------------------
INSERT INTO public.categorias (usuario_id, nombre, color_hex)
VALUES
    (1, 'Personal', '#2196F3'),
    (1, 'Trabajo', '#4CAF50'),
    (1, 'Estudio', '#FF9800'),
    (1, 'Salud', '#E91E63')
ON CONFLICT (usuario_id, nombre) DO NOTHING;

-- ----------------------------------------------------------------------------
-- Permisos para el rol authenticated de la Data API
-- ----------------------------------------------------------------------------
GRANT USAGE ON SCHEMA public TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE
ON TABLE public.eventos, public.categorias
TO authenticated;

GRANT USAGE, SELECT
ON ALL SEQUENCES IN SCHEMA public
TO authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO authenticated;

ALTER DEFAULT PRIVILEGES IN SCHEMA public
GRANT USAGE, SELECT ON SEQUENCES TO authenticated;

-- ----------------------------------------------------------------------------
-- RLS de demostración
-- ----------------------------------------------------------------------------
ALTER TABLE public.eventos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categorias ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS demo_eventos_acceso_total ON public.eventos;
CREATE POLICY demo_eventos_acceso_total
ON public.eventos
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

DROP POLICY IF EXISTS demo_categorias_acceso_total ON public.categorias;
CREATE POLICY demo_categorias_acceso_total
ON public.categorias
FOR ALL
TO authenticated
USING (true)
WITH CHECK (true);

COMMIT;
