**FREE
/* ============================================================
    Nombre de la Tabla: GLRPTTEST
    DESCRIPCION: Programa de prueba del flujo de conciliacion.
    Objetivo: Ejecutar el caso de validacion automatica del modulo.
    Tipo de Tabla: Programa SQLRPGLE
    Origen de los Datos: Requerimiento del taller IBM i
    Permanencia de Datos: Ejecutable de prueba
    Uso de los datos: Certificacion de salida JSON y totales
    Hecho por: Daniel Mejias
    Fecha: 2026-06-13
    Proyecto: TallerGitHubDM
    ============================================================ */

/copy GLRPTCPY

ctl-opt dftactgrp(*no) actgrp('OMARSHOO1') option(*nodebugio:*srcstmt);

dcl-proc Main;
    dcl-pi *n end-pi;

    dcl-ds params likeds(tParametros) inz;
    dcl-ds resumen likeds(tResumenEjecucion) inz;
    dcl-s jsonSalida clob(2m) ccsid(1208);

    params.rutaIfs = '/home/taller/json';
    params.idEjecucion = '20260613_TEST01';
    params.banco = '01';
    params.sucursal = '001';
    params.moneda = 'USD';
    params.fechaProceso = %date('2026-05-19':*iso);
    params.anio = 2026;
    params.mes = 5;
    params.cuentaDesde = '11000000';
    params.cuentaHasta = '11999999';

    resumen = CargarYProcesarCuentas(params);
    jsonSalida = ConstruirJsonConciliacion(params : resumen);

    dsply ('Total cuentas: ' + %char(resumen.totalCuentas));
    dsply ('Observadas: ' + %char(resumen.totalObservadas));
    dsply ('Estado: ' + resumen.estadoProceso);

    *inlr = *on;
end-proc;
