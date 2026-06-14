# Ejercicios

Este directorio concentra todo lo que se genere para el modulo de certificacion del taller.

## Objetivo
Definir y preparar scripts automaticos de prueba para certificar el modulo de conciliacion sobre GLBLN, incluyendo estructura JSON, calculos, estados financieros, control de totales y trazabilidad de ejecucion.

## Alcance inicial
- Documento de definicion funcional y tecnica.
- Scripts SQL automaticos de prueba para IBM i.
- Evidencia de validacion de salida y criterios PASS / FAIL.
- Soporte para generar fuentes en una ubicacion especifica del iSeries cuando se confirme la ruta objetivo.

## Criterios de certificacion
- El JSON debe incluir metadata, ejecucion, contexto, cuentas, controlTotales e incidentes.
- La sumatoria de diferencias debe cuadrar con el control total.
- Las cuentas fuera de tolerancia deben quedar marcadas para revision.
- La salida debe ser valida UTF-8 y apta para publicacion en IFS.

## Pendientes por definir
- Ruta exacta del repositorio o libreria objetivo en iSeries.
- Nombre final del modulo a certificar.
- Regla exacta de estado financiero por cuenta.
- Estructura definitiva de archivos de evidencia.

## Siguiente paso
Construir los scripts de prueba automatizada en este mismo directorio y dejar el primer paquete ejecutable para IBM i.