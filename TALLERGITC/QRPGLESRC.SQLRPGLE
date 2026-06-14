     **FREE
       ctl-opt DFTACTGRP(*NO) option(*nodebugio:*srcstmt);

        dcl-s texto varchar(20) inz;

        texto = 'Texto de Prueba';
        dsply texto;

        texto = convertirAMayuscula(texto);
        dsply 'Mayúscula:...';
        dsply texto;

        texto = convertirAMinuscula(texto);
        dsply 'Minúscula:...';
        dsply texto;

        *inlr = *on;

        dcl-proc convertirAMayuscula;
            dcl-pi *n varchar(100);
                hilera varchar(100) const;
            end-pi;

            dcl-s hileraConvertida varchar(100) inz;

            exec sql
            values UPPER(:hilera)
            into :hileraConvertida;

            return hileraConvertida;
        end-proc;

        dcl-proc convertirAMinuscula;
            dcl-pi *n varchar(100);
                hilera varchar(100) const;
            end-pi;

            dcl-s hileraConvertida varchar(100) inz;

            exec sql
            values LOWER(:hilera)
            into :hileraConvertida;

            return hileraConvertida;
        end-proc;


