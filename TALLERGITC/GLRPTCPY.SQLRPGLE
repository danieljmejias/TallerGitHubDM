**FREE
/* ============================================================
   Nombre de la Tabla: GLRPTCPY
   DESCRIPCION: Contrato comun de parametros, resultados y prototipos del flujo de conciliacion.
   Objetivo: Centralizar la definicion reutilizable para orquestacion, negocio, JSON e IFS.
   Tipo de Tabla: Copy member de definiciones
   Origen de los Datos: Requerimiento del taller IBM i
   Permanencia de Datos: Codigo fuente reutilizable
   Uso de los datos: Desarrollo y pruebas del modulo de conciliacion
   Hecho por: Daniel Mejias
   Fecha: 2026-06-13
   Proyecto: TallerGitHubDM
   ============================================================ */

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
