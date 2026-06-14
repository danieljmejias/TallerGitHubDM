-- ============================================================
-- Nombre de la Tabla: QTEMP.TST_GLBLN_PRUEBA_SIN_INCIDENTES
-- DESCRIPCION: Datos de prueba para certificar el flujo JSON sin incidentes.
-- Objetivo: Verificar el caso donde todas las cuentas quedan conciliadas o dentro de la tolerancia.
-- Tipo de Tabla: Tabla temporal de apoyo para prueba automatica
-- Origen de los Datos: Datos sinteticos del taller
-- Permanencia de Datos: Temporal por sesion
-- Uso de los datos: Certificacion del modulo de conciliacion GLBLN
-- Hecho por: GitHub Copilot
-- Fecha: 2026-06-13
-- Proyecto: TallerGitHubDM
-- ============================================================

CREATE OR REPLACE TABLE QTEMP.TST_GLBLN_PRUEBA_SIN_INCIDENTES (
    codigo_banco VARCHAR(2),
    codigo_sucursal VARCHAR(3),
    codigo_moneda VARCHAR(3),
    cuenta_contable VARCHAR(8),
    descripcion_cuenta VARCHAR(40),
    naturaleza VARCHAR(10),
    nivel_cuenta SMALLINT,
    centro_costo VARCHAR(10),
    saldo_inicial DECIMAL(18,2),
    debitos_periodo DECIMAL(18,2),
    creditos_periodo DECIMAL(18,2),
    saldo_final_fuente DECIMAL(18,2),
    tolerancia_permitida DECIMAL(18,2),
    fecha_proceso DATE
);

INSERT INTO QTEMP.TST_GLBLN_PRUEBA_SIN_INCIDENTES VALUES
    ('01', '001', 'USD', '11010101', 'CAJA GENERAL', 'DEUDORA', 4, 'CC001', 120000.00, 40000.00, 35000.00, 125000.00, 1.00, DATE('2026-05-19')),
    ('01', '001', 'USD', '11010102', 'CAJA MENOR', 'DEUDORA', 4, 'CC001', 1000.00, 300.00, 200.00, 1100.00, 1.00, DATE('2026-05-19'));

CREATE OR REPLACE TABLE QTEMP.TST_CERTIFICACION_RESULTADO (
    id_resultado BIGINT GENERATED ALWAYS AS IDENTITY,
    nombre_prueba VARCHAR(80),
    estado VARCHAR(10),
    detalle VARCHAR(500),
    json_salida CLOB(2M) CCSID 1208,
    created_at TIMESTAMP DEFAULT CURRENT TIMESTAMP
);

CREATE OR REPLACE PROCEDURE TST_CERTIFICAR_GLBLN_JSON_SIN_INCIDENTES ()
LANGUAGE SQL
SPECIFIC TST_CERTIFICAR_GLBLN_JSON_SIN_INCIDENTES
NOT DETERMINISTIC
MODIFIES SQL DATA
BEGIN
    DECLARE v_json CLOB(2M) CCSID 1208;
    DECLARE v_total_cuentas INTEGER DEFAULT 0;
    DECLARE v_total_revision INTEGER DEFAULT 0;
    DECLARE v_sumatoria_diferencia DECIMAL(18,2) DEFAULT 0;
    DECLARE v_fallas INTEGER DEFAULT 0;
    DECLARE v_detalle VARCHAR(500) DEFAULT '';

    WITH base AS (
        SELECT
            t.*,
            DECIMAL(t.saldo_inicial + t.debitos_periodo - t.creditos_periodo, 18, 2) AS saldo_final_calculado,
            DECIMAL(t.saldo_final_fuente - (t.saldo_inicial + t.debitos_periodo - t.creditos_periodo), 18, 2) AS diferencia_neta,
            DECIMAL(ABS(t.saldo_final_fuente - (t.saldo_inicial + t.debitos_periodo - t.creditos_periodo)), 18, 2) AS diferencia_absoluta
        FROM QTEMP.TST_GLBLN_PRUEBA_SIN_INCIDENTES t
    ),
    cuentas AS (
        SELECT
            b.*,
            CASE
                WHEN b.diferencia_absoluta > b.tolerancia_permitida THEN 'OBSERVACION'
                WHEN b.diferencia_absoluta > 0 THEN 'PARCIAL'
                ELSE 'CONCILIADA'
            END AS estado_codigo,
            CASE
                WHEN b.diferencia_absoluta > b.tolerancia_permitida THEN 1
                ELSE 0
            END AS requiere_revision,
            CASE
                WHEN b.diferencia_absoluta > b.tolerancia_permitida THEN 'ALTA'
                WHEN b.diferencia_absoluta > 0 THEN 'MEDIA'
                ELSE 'BAJA'
            END AS severidad
        FROM base b
    )
    SELECT
        COUNT(*),
        DECIMAL(COALESCE(SUM(diferencia_neta), 0), 18, 2),
        COALESCE(SUM(requiere_revision), 0)
    INTO v_total_cuentas, v_sumatoria_diferencia, v_total_revision
    FROM cuentas;

    SET v_json = (
        WITH base AS (
            SELECT
                t.*,
                DECIMAL(t.saldo_inicial + t.debitos_periodo - t.creditos_periodo, 18, 2) AS saldo_final_calculado,
                DECIMAL(t.saldo_final_fuente - (t.saldo_inicial + t.debitos_periodo - t.creditos_periodo), 18, 2) AS diferencia_neta,
                DECIMAL(ABS(t.saldo_final_fuente - (t.saldo_inicial + t.debitos_periodo - t.creditos_periodo)), 18, 2) AS diferencia_absoluta
            FROM QTEMP.TST_GLBLN_PRUEBA_SIN_INCIDENTES t
        ),
        cuentas AS (
            SELECT
                b.*,
                CASE
                    WHEN b.diferencia_absoluta > b.tolerancia_permitida THEN 'OBSERVACION'
                    WHEN b.diferencia_absoluta > 0 THEN 'PARCIAL'
                    ELSE 'CONCILIADA'
                END AS estado_codigo,
                CASE
                    WHEN b.diferencia_absoluta > b.tolerancia_permitida THEN 1
                    ELSE 0
                END AS requiere_revision,
                CASE
                    WHEN b.diferencia_absoluta > b.tolerancia_permitida THEN 'ALTA'
                    WHEN b.diferencia_absoluta > 0 THEN 'MEDIA'
                    ELSE 'BAJA'
                END AS severidad
            FROM base b
        )
        SELECT JSON_OBJECT(
            KEY 'metadata' VALUE JSON_OBJECT(
                KEY 'versionEstructura' VALUE '1.0.0',
                KEY 'sistemaOrigen' VALUE 'IBS-IBM-i',
                KEY 'proceso' VALUE 'CONCILIACION_GLBLN',
                KEY 'ambiente' VALUE 'QA',
                KEY 'charset' VALUE 'UTF-8'
            ),
            KEY 'ejecucion' VALUE JSON_OBJECT(
                KEY 'idEjecucion' VALUE '20260613_000002',
                KEY 'fechaProceso' VALUE '2026-05-19',
                KEY 'fechaHoraInicio' VALUE '2026-05-19T12:10:00',
                KEY 'fechaHoraFin' VALUE '2026-05-19T12:10:05',
                KEY 'usuario' VALUE USER,
                KEY 'programa' VALUE 'TST_CERTIFICAR_GLBLN_JSON_SIN_INCIDENTES',
                KEY 'libreria' VALUE 'QTEMP',
                KEY 'estadoEjecucion' VALUE 'FINALIZADO'
            ),
            KEY 'contexto' VALUE JSON_OBJECT(
                KEY 'banco' VALUE '01',
                KEY 'sucursal' VALUE '001',
                KEY 'moneda' VALUE 'USD',
                KEY 'periodo' VALUE JSON_OBJECT(
                    KEY 'anio' VALUE 2026,
                    KEY 'mes' VALUE 5,
                    KEY 'fechaCorte' VALUE '2026-05-19'
                ),
                KEY 'rangoCuentas' VALUE JSON_OBJECT(
                    KEY 'desde' VALUE '11010101',
                    KEY 'hasta' VALUE '11010102'
                )
            ),
            KEY 'cuentas' VALUE (
                SELECT JSON_ARRAYAGG(
                    JSON_OBJECT(
                        KEY 'cuentaMayor' VALUE JSON_OBJECT(
                            KEY 'codigoBanco' VALUE codigo_banco,
                            KEY 'codigoSucursal' VALUE codigo_sucursal,
                            KEY 'codigoMoneda' VALUE codigo_moneda,
                            KEY 'cuentaContable' VALUE cuenta_contable,
                            KEY 'descripcionCuenta' VALUE descripcion_cuenta,
                            KEY 'naturaleza' VALUE naturaleza,
                            KEY 'nivelCuenta' VALUE nivel_cuenta,
                            KEY 'centroCosto' VALUE centro_costo
                        ),
                        KEY 'saldos' VALUE JSON_OBJECT(
                            KEY 'saldoInicial' VALUE saldo_inicial,
                            KEY 'debitosPeriodo' VALUE debitos_periodo,
                            KEY 'creditosPeriodo' VALUE creditos_periodo,
                            KEY 'saldoFinalCalculado' VALUE saldo_final_calculado,
                            KEY 'saldoFinalFuente' VALUE saldo_final_fuente,
                            KEY 'saldoFinalConciliado' VALUE saldo_final_calculado
                        ),
                        KEY 'diferencias' VALUE JSON_OBJECT(
                            KEY 'diferenciaNeta' VALUE diferencia_neta,
                            KEY 'diferenciaAbsoluta' VALUE diferencia_absoluta,
                            KEY 'toleranciaPermitida' VALUE tolerancia_permitida,
                            KEY 'excedeTolerancia' VALUE CASE WHEN diferencia_absoluta > tolerancia_permitida THEN 'true' ELSE 'false' END,
                            KEY 'motivoPrincipal' VALUE CASE WHEN diferencia_absoluta > tolerancia_permitida THEN 'DIFERENCIA FUERA DE TOLERANCIA' ELSE 'SIN DIFERENCIA MATERIAL' END
                        ),
                        KEY 'estadoConciliacion' VALUE JSON_OBJECT(
                            KEY 'codigo' VALUE estado_codigo,
                            KEY 'descripcion' VALUE CASE
                                WHEN estado_codigo = 'CONCILIADA' THEN 'Conciliada'
                                WHEN estado_codigo = 'PARCIAL' THEN 'Conciliada con ajuste minimo'
                                ELSE 'Conciliacion con observacion'
                            END,
                            KEY 'severidad' VALUE severidad,
                            KEY 'requiereRevision' VALUE CASE WHEN requiere_revision = 1 THEN 'true' ELSE 'false' END
                        )
                    )
                )
                FROM cuentas
            ) FORMAT JSON,
            KEY 'controlTotales' VALUE JSON_OBJECT(
                KEY 'totalCuentasProcesadas' VALUE v_total_cuentas,
                KEY 'totalCuentasConciliadas' VALUE (v_total_cuentas - v_total_revision),
                KEY 'totalCuentasConDiferencia' VALUE v_total_revision,
                KEY 'sumatoriaSaldoFinalFuente' VALUE (SELECT DECIMAL(SUM(saldo_final_fuente), 18, 2) FROM cuentas),
                KEY 'sumatoriaSaldoFinalConciliado' VALUE (SELECT DECIMAL(SUM(saldo_final_calculado), 18, 2) FROM cuentas),
                KEY 'sumatoriaDiferenciaNeta' VALUE v_sumatoria_diferencia
            ),
            KEY 'incidentes' VALUE (
                SELECT COALESCE(
                    JSON_ARRAYAGG(
                        JSON_OBJECT(
                            KEY 'codigo' VALUE 'WARN-GL-001',
                            KEY 'tipo' VALUE 'VALIDACION',
                            KEY 'cuentaContable' VALUE cuenta_contable,
                            KEY 'mensaje' VALUE 'Diferencia fuera de tolerancia',
                            KEY 'severidad' VALUE severidad
                        )
                    ),
                    '[]'
                )
                FROM cuentas
                WHERE requiere_revision = 1
            ) FORMAT JSON
        )
        FROM SYSIBM.SYSDUMMY1
    );

    IF LOCATE('"metadata"', v_json) = 0 THEN SET v_fallas = v_fallas + 1; END IF;
    IF LOCATE('"ejecucion"', v_json) = 0 THEN SET v_fallas = v_fallas + 1; END IF;
    IF LOCATE('"contexto"', v_json) = 0 THEN SET v_fallas = v_fallas + 1; END IF;
    IF LOCATE('"cuentas"', v_json) = 0 THEN SET v_fallas = v_fallas + 1; END IF;
    IF LOCATE('"controlTotales"', v_json) = 0 THEN SET v_fallas = v_fallas + 1; END IF;
    IF LOCATE('"incidentes":[]', v_json) = 0 THEN SET v_fallas = v_fallas + 1; END IF;
    IF v_total_cuentas <> 2 THEN SET v_fallas = v_fallas + 1; END IF;
    IF ABS(v_sumatoria_diferencia - DECIMAL(0.00, 18, 2)) > DECIMAL(0.01, 18, 2) THEN SET v_fallas = v_fallas + 1; END IF;
    IF v_total_revision <> 0 THEN SET v_fallas = v_fallas + 1; END IF;

    IF v_fallas > 0 THEN
        SET v_detalle = 'La certificacion encontro ' || VARCHAR(v_fallas) || ' validaciones fallidas.';
        INSERT INTO QTEMP.TST_CERTIFICACION_RESULTADO (nombre_prueba, estado, detalle, json_salida)
        VALUES ('Certificacion JSON sin incidentes', 'FAIL', v_detalle, v_json);

        SIGNAL SQLSTATE '75001'
            SET MESSAGE_TEXT = v_detalle;
    ELSE
        SET v_detalle = 'Certificacion completada correctamente sin incidentes.';
        INSERT INTO QTEMP.TST_CERTIFICACION_RESULTADO (nombre_prueba, estado, detalle, json_salida)
        VALUES ('Certificacion JSON sin incidentes', 'PASS', v_detalle, v_json);
    END IF;
END;

CALL TST_CERTIFICAR_GLBLN_JSON_SIN_INCIDENTES();

SELECT
    id_resultado,
    nombre_prueba,
    estado,
    detalle,
    created_at
FROM QTEMP.TST_CERTIFICACION_RESULTADO
ORDER BY id_resultado DESC
FETCH FIRST 1 ROW ONLY;