**FREE
/* ============================================================
   Nombre de la Tabla: GLRPT001
   DESCRIPCION: Programa principal de orquestacion del modulo de conciliacion.
   Objetivo: Coordinar consulta, calculo, construccion JSON y escritura en IFS.
   Tipo de Tabla: Programa SQLRPGLE
   Origen de los Datos: Requerimiento del taller IBM i
   Permanencia de Datos: Ejecutable del modulo
   Uso de los datos: Conciliacion de cuentas mayores GLBLN
   Hecho por: Daniel Mejias
   Fecha: 2026-06-13
   Proyecto: TallerGitHubDM
   ============================================================ */

/copy GLRPTCPY

ctl-opt dftactgrp(*no)
    actgrp('OMARSHOO1')
    option(*nodebugio:*srcstmt)
    bnddir('QC2LE');

dcl-proc Main;
    dcl-pi *n end-pi;

    dcl-ds parametros likeds(tParametros) inz;
    dcl-ds resumen likeds(tResumenEjecucion) inz;
    dcl-s jsonSalida clob(2m) ccsid(1208);

    parametros.rutaIfs = '/home/taller/json';
    parametros.idEjecucion = '20260613_000001';
    parametros.banco = '01';
    parametros.sucursal = '001';
    parametros.moneda = 'USD';
    parametros.fechaProceso = %date('2026-05-19':*iso);
    parametros.anio = 2026;
    parametros.mes = 5;
    parametros.cuentaDesde = '11000000';
    parametros.cuentaHasta = '11999999';

    RegistrarInicio(parametros.idEjecucion : parametros.rutaIfs);

    resumen = CargarYProcesarCuentas(parametros);
    jsonSalida = ConstruirJsonConciliacion(parametros : resumen);

    if resumen.estadoProceso = 'FINALIZADO';
        EscribirJsonEnIFS(parametros.rutaIfs : parametros.idEjecucion : jsonSalida);
    endif;

    RegistrarFin(parametros.idEjecucion : resumen.estadoProceso);

    dsply ('Estado final: ' + resumen.estadoProceso);

    *inlr = *on;
end-proc;
**FREE
/copy GLRPTCPY

ctl-opt dftactgrp(*no)
    actgrp('OMARSHOO1')
        option(*nodebugio:*srcstmt)
        bnddir('QC2LE');

dcl-proc Main;
    dcl-pi *n end-pi;

    dcl-s rutaIfs varchar(256) inz('/home/taller/json');
    dcl-s idEjecucion varchar(30) inz('20260613_000001');
    dcl-s estado varchar(20) inz;

    estado = OrquestarConciliacion(rutaIfs : idEjecucion);

    dsply ('Estado final: ' + estado);

    *inlr = *on;
end-proc;

dcl-proc OrquestarConciliacion export;
    dcl-pi *n varchar(20);
        rutaIfs varchar(256) const;
        idEjecucion varchar(30) const;
    end-pi;

    dcl-ds dsParametros likeds(tParametros);
    dcl-ds dsResumen likeds(tResumenEjecucion);
    dcl-s jsonSalida clob(2m) ccsid(1208);

    dsParametros.rutaIfs = rutaIfs;
    dsParametros.idEjecucion = idEjecucion;
    dsParametros.banco = '01';
    dsParametros.sucursal = '001';
    dsParametros.moneda = 'USD';
    dsParametros.fechaProceso = %date('2026-05-19':*iso);
    dsParametros.anio = 2026;
    dsParametros.mes = 5;
    dsParametros.cuentaDesde = '11000000';
    dsParametros.cuentaHasta = '11999999';

    dsResumen = CargarYProcesarCuentas(dsParametros);
    jsonSalida = ConstruirJsonConciliacion(dsParametros : dsResumen);

    if dsResumen.estadoProceso = 'FINALIZADO';
        EscribirJsonEnIFS(dsParametros.rutaIfs : dsParametros.idEjecucion : jsonSalida);
    endif;

    return dsResumen.estadoProceso;
end-proc;

dcl-ds tParametros qualified template;
    rutaIfs varchar(256);
    idEjecucion varchar(30);
    banco varchar(2);
    *inlr = *on;
end-proc;
