# Soporte de ejecucion del taller

Este soporte complementa el modulo IBM i con objetos para control de parametros y bitacora.

## Archivos
- [03_estructura_control_ejecucion.sql](03_estructura_control_ejecucion.sql)

## Uso esperado
1. Cargar una fila en `GLRPT_CTL_PARAMETROS` por corrida o por prueba.
2. Invocar el programa principal con el identificador de ejecucion correspondiente.
3. Registrar eventos en `GLRPT_BITACORA_EJECUCION` al inicio, durante el proceso y al cierre.

## Observacion
Los objetos estan pensados para certificacion y auditoria del taller. Si se migra a produccion, conviene ajustar nombres de esquema y politicas de retencion.