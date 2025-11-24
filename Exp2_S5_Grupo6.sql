
-- CASO 1: LISTADO DE CLIENTES
    
/*
Objetivo: Identificar trabajadores dependientes (contadores o vendedores)
cuyo año de inscripción sea mayor al promedio redondeado
*/

SELECT 
    c.numrun || '-' || c.dvrun AS "RUT Cliente",
    INITCAP(c.pnombre || ' ' || NVL(c.snombre, '') || ' ' || c.appaterno || ' ' || NVL(c.apmaterno, '')) AS "Nombre Cliente",
    UPPER(po.nombre_prof_ofic) AS "Profesión Cliente",
    TO_CHAR(c.fecha_inscripcion, 'DD-MM-YYYY') AS "Fecha de Inscripción",
    c.direccion AS "Dirección Cliente"
FROM 
    cliente c
    JOIN profesion_oficio po ON c.cod_prof_ofic = po.cod_prof_ofic
    JOIN tipo_cliente tc ON c.cod_tipo_cliente = tc.cod_tipo_cliente
WHERE 
    tc.nombre_tipo_cliente = 'Trabajadores dependientes'
    AND UPPER(po.nombre_prof_ofic) IN ('CONTADOR', 'VENDEDOR')
    AND EXTRACT(YEAR FROM c.fecha_inscripcion) > (
        SELECT ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
        FROM cliente
    )
ORDER BY 
    c.numrun ASC;

-- CASO 2: AUMENTO DE CREDITO

/*
Objetivo: Identificar clientes con cupo disponible >= máximo cupo del año anterior
y crear tabla CLIENTES_CUPOS_COMPRA con los resultados
*/

DROP TABLE clientes_cupos_compra;

CREATE TABLE clientes_cupos_compra AS
SELECT 
    c.numrun || '-' || c.dvrun AS RUT_CLIENTE,
    ROUND(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) AS EDAD,
    TO_CHAR(tc.cupo_disp_compra, '$9,999,999') AS CUPO_DISPONIBLE_COMPRA,
    UPPER(tip.nombre_tipo_cliente) AS TIPO_CLIENTE
FROM 
    cliente c
    JOIN tarjeta_cliente tc ON c.numrun = tc.numrun
    JOIN tipo_cliente tip ON c.cod_tipo_cliente = tip.cod_tipo_cliente
WHERE 
    tc.cupo_disp_compra >= (
        SELECT MAX(cupo_disp_compra)
        FROM tarjeta_cliente
        WHERE EXTRACT(YEAR FROM fecha_solic_tarjeta) = EXTRACT(YEAR FROM SYSDATE) - 1
    )
ORDER BY 
    EDAD ASC;

SELECT * FROM clientes_cupos_compra;