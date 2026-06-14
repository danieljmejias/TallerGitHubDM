**FREE
/* ============================================================
    Nombre de la Tabla: GLRPTJSON
    DESCRIPCION: Modulo de construccion JSON y escritura en IFS.
    Objetivo: Generar el contrato JSON del taller y persistirlo como UTF-8.
    Tipo de Tabla: Modulo SQLRPGLE
    Origen de los Datos: Requerimiento del taller IBM i
    Permanencia de Datos: Ejecutable del modulo
    Uso de los datos: Publicacion de conciliacion en IFS
    Hecho por: Daniel Mejias
    Fecha: 2026-06-13
    Proyecto: TallerGitHubDM
    ============================================================ */

/copy GLRPTCPY

ctl-opt dftactgrp(*no) actgrp('OMARSHOO1') option(*nodebugio:*srcstmt);

dcl-proc ConstruirJsonConciliacion export;
    dcl-pi clob(2m) ccsid(1208);
        parametros likeds(tParametros) const;
        resumen likeds(tResumenEjecucion) const;
    end-pi;

    dcl-s salida clob(2m) ccsid(1208);

    salida = JSON_OBJECT(
        KEY 'metadata' VALUE JSON_OBJECT(
            KEY 'versionEstructura' VALUE '1.0.0',
            KEY 'sistemaOrigen' VALUE 'IBS-IBM-i',
            KEY 'proceso' VALUE 'CONCILIACION_GLBLN',
            KEY 'ambiente' VALUE 'QA',
            KEY 'charset' VALUE 'UTF-8'
        ),
        KEY 'ejecucion' VALUE JSON_OBJECT(
            KEY 'idEjecucion' VALUE parametros.idEjecucion,
            KEY 'fechaProceso' VALUE %char(parametros.fechaProceso: *iso),
            KEY 'fechaHoraInicio' VALUE %char(%timestamp(): *iso0),
            KEY 'fechaHoraFin' VALUE %char(%timestamp(): *iso0),
            KEY 'usuario' VALUE user,
            KEY 'programa' VALUE 'GLRPT001',
            KEY 'libreria' VALUE 'OMARSHOO1',
            KEY 'estadoEjecucion' VALUE resumen.estadoProceso
        ),
        KEY 'contexto' VALUE JSON_OBJECT(
            KEY 'banco' VALUE parametros.banco,
            KEY 'sucursal' VALUE parametros.sucursal,
            KEY 'moneda' VALUE parametros.moneda,
            KEY 'periodo' VALUE JSON_OBJECT(
                KEY 'anio' VALUE parametros.anio,
                KEY 'mes' VALUE parametros.mes,
                KEY 'fechaCorte' VALUE %char(parametros.fechaProceso:*iso)
            ),
            KEY 'rangoCuentas' VALUE JSON_OBJECT(
                KEY 'desde' VALUE parametros.cuentaDesde,
                KEY 'hasta' VALUE parametros.cuentaHasta
            )
        ),
        KEY 'cuentas' VALUE JSON_ARRAY(),
        KEY 'controlTotales' VALUE JSON_OBJECT(
            KEY 'totalCuentasProcesadas' VALUE resumen.totalCuentas,
            KEY 'totalCuentasConciliadas' VALUE resumen.totalConciliadas,
            KEY 'totalCuentasConDiferencia' VALUE resumen.totalObservadas,
            KEY 'sumatoriaDiferenciaNeta' VALUE resumen.sumatoriaDiferencia
        ),
        KEY 'incidentes' VALUE JSON_ARRAY()
    );

    return salida;
end-proc;

dcl-proc EscribirJsonEnIFS export;
    dcl-pi end-pi;
        rutaIfs varchar(256) const;
        idEjecucion varchar(30) const;
        jsonSalida clob(2m) ccsid(1208) const;
    end-pi;

    dcl-s nombreArchivo varchar(320);

    nombreArchivo = %trimr(rutaIfs) + '/conciliacion_' + %trim(idEjecucion) + '.json';

    exec sql
        call qsys2.ifs_write_utf8(
            path_name => :nombreArchivo,
            line => :jsonSalida,
            overwrite => 'REPLACE',
            end_of_line => 'NONE');

end-proc;
