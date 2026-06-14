**FREE
/* ============================================================
   Nombre de la Tabla: GLRPTLOG
   DESCRIPCION: Modulo de bitacora y trazabilidad del flujo de conciliacion.
   Objetivo: Registrar eventos de inicio, fin, incidencia y resumen de ejecucion.
   Tipo de Tabla: Modulo SQLRPGLE
   Origen de los Datos: Requerimiento del taller IBM i
   Permanencia de Datos: Ejecutable del modulo
   Uso de los datos: Auditoria y seguimiento del proceso
   Hecho por: Daniel Mejias
   Fecha: 2026-06-13
   Proyecto: TallerGitHubDM
   ============================================================ */

/copy GLRPTCPY

ctl-opt dftactgrp(*no) actgrp('OMARSHOO1') option(*nodebugio:*srcstmt);

dcl-proc RegistrarEvento export;
    dcl-pi *n end-pi;
        idEjecucion varchar(30) const;
        nivel varchar(10) const;
        mensaje varchar(500) const;
    end-pi;

    dsply ('[' + %trim(idEjecucion) + '] ' + %trim(nivel) + ' - ' + %trim(mensaje));
end-proc;

dcl-proc RegistrarInicio export;
    dcl-pi *n end-pi;
        idEjecucion varchar(30) const;
        rutaIfs varchar(256) const;
    end-pi;

    dsply ('INICIO ' + %trim(idEjecucion) + ' -> ' + %trim(rutaIfs));
end-proc;

dcl-proc RegistrarFin export;
    dcl-pi *n end-pi;
        idEjecucion varchar(30) const;
        estado varchar(20) const;
    end-pi;

    dsply ('FIN ' + %trim(idEjecucion) + ' -> ' + %trim(estado));
end-proc;
