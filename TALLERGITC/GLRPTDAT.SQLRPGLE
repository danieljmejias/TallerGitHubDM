**FREE
// ============================================================
// Nombre de la Tabla: GLRPTDAT
// DESCRIPCION: Modulo de acceso y resumen de datos de BALGLBLN.
// Objetivo: Obtener totales y estado base de conciliacion por filtros.
// Tipo de Tabla: Modulo SQLRPGLE
// Origen de los Datos: Requerimiento del taller IBM i
// Permanencia de Datos: Ejecutable del modulo
// Uso de los datos: Regla de negocio y prueba automatica
// Hecho por: Daniel Mejias
// Fecha: 2026-06-13
// Proyecto: TallerGitHubDM
// ============================================================

dcl-ds tParametros qualified template;
    rutaIfs varchar(256);
    idEjecucion varchar(30);
    banco varchar(2);
    sucursal varchar(3);
    moneda varchar(3);
    fechaProceso date;
    anio int(10);
    mes int(10);
    cuentaDesde varchar(8);
    cuentaHasta varchar(8);
end-ds;

dcl-ds tResumenEjecucion qualified template;
    estadoProceso varchar(20);
    totalCuentas int(10);
    totalConciliadas int(10);
    totalObservadas int(10);
    sumatoriaDiferencia packed(18:2);
end-ds;

dcl-pr CargarYProcesarCuentas likeds(tResumenEjecucion) extproc(*dclcase) export;
    parametros likeds(tParametros) const;
end-pr;

dcl-pr ObtenerResumenGLBLN likeds(tResumenEjecucion) extproc(*dclcase) export;
    parametros likeds(tParametros) const;
end-pr;

dcl-pr ConstruirJsonConciliacion clob(2m) ccsid(1208) extproc(*dclcase) export;
    parametros likeds(tParametros) const;
    resumen likeds(tResumenEjecucion) const;
end-pr;

dcl-pr EscribirJsonEnIFS extproc(*dclcase) export;
    rutaIfs varchar(256) const;
    idEjecucion varchar(30) const;
    jsonSalida clob(2m) ccsid(1208) const;
end-pr;

dcl-pr RegistrarEvento extproc(*dclcase) export;
    idEjecucion varchar(30) const;
    nivel varchar(10) const;
    mensaje varchar(500) const;
end-pr;

dcl-pr RegistrarInicio extproc(*dclcase) export;
    idEjecucion varchar(30) const;
    rutaIfs varchar(256) const;
end-pr;

dcl-pr RegistrarFin extproc(*dclcase) export;
    idEjecucion varchar(30) const;
    estado varchar(20) const;
end-pr;

ctl-opt dftactgrp(*no) actgrp('OMARSHOO1') option(*nodebugio:*srcstmt);

dcl-proc CargarYProcesarCuentas export;
    dcl-pi likeds(tResumenEjecucion);
        parametros likeds(tParametros) const;
    end-pi;

    dcl-ds resumen likeds(tResumenEjecucion) inz;

    resumen = ObtenerResumenGLBLN(parametros);
    return resumen;
end-proc;

dcl-proc ObtenerResumenGLBLN export;
    dcl-pi likeds(tResumenEjecucion);
        parametros likeds(tParametros) const;
    end-pi;

    dcl-ds resumen likeds(tResumenEjecucion) inz;
    dcl-s cntTotalCuentas int(10) inz(0);
    dcl-s cntTotalObservadas int(10) inz(0);
    dcl-s cntSumaDif packed(18:2) inz(0);

    exec sql
      with base as (
        select saldo_final_fuente as sf,
               saldo_inicial as si,
               debitos_periodo as db,
               creditos_periodo as cr
          from QTEMP.TST_BALGLBLN_PRUEBA_OK
         where codigo_banco = :parametros.banco
           and codigo_sucursal = :parametros.sucursal
           and codigo_moneda = :parametros.moneda
           and cuenta_contable between :parametros.cuentaDesde and :parametros.cuentaHasta
      )
      select count(*),
             coalesce(sum(case when abs(sf - (si + db - cr)) > 1.00 then 1 else 0 end), 0),
             coalesce(sum(abs(sf - (si + db - cr))), 0)
        into :cntTotalCuentas, :cntTotalObservadas, :cntSumaDif
        from base;

    resumen.totalCuentas = cntTotalCuentas;
    resumen.totalObservadas = cntTotalObservadas;
    resumen.totalConciliadas = cntTotalCuentas - cntTotalObservadas;
    resumen.sumatoriaDiferencia = cntSumaDif;

    if cntTotalObservadas = 0 or cntSumaDif <= 1.00;
        resumen.estadoProceso = 'FINALIZADO';
    else;
        resumen.estadoProceso = 'OBSERVACION';
    endif;

    return resumen;
end-proc;
