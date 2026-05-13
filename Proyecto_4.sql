/* PARTE 1 – Explorar el esquema y comprender el flujo
Guía general de los pasos
Antes de escribir consultas, necesitas familiarizarte con el comportamiento de los datos y el flujo de usuario dentro de la plataforma.

Piensa que estás trazando el recorrido completo desde la primera visita (first_visit) hasta la compra (purchase).

1.

Listar columnas y tipos de datos
Objetivo: conocer la estructura de la tabla mercadolibre_funnel 

Instrucciones:

Imprime los primeros 5 renglones de la tabla.
Identifica qué columnas te serán útiles para el análisis. */

SELECT *
FROM mercadolibre_funnel
LIMIT 5

/* 2.

Listar columnas y tipos de datos
Objetivo: conocer la estructura de la tabla mercadolibre_retention.

Instrucciones:

Imprime los primeros 5 renglones de la tabla.
Identifica qué columnas te serán útiles para el análisis. */

SELECT *
FROM mercadolibre_retention
LIMIT 5

/* 3.

Explorar tipos de eventos
Objetivo: confirmar la secuencia del embudo de la tabla mercadolibre_funnel 

Instrucciones:

Lista los eventos (sin duplicados)
Ordena por el nombre del evento
Si no recuerdas el nombre de la columna de los eventos, puedes imprimir la tabla nuevamente y después completar el ejercicio. */

select DISTINCT event_name 
from mercadolibre_funnel 
order by event_name asc

/* Guía general de los pasos
Tu meta es calcular, con CTEs, cuántos usuarios alcanzan cada etapa del Embudo General, desde la primera visita hasta la compra.

Definición del Macro Journey (Embudo General)
El negocio esta interesado particularmente en el siguiente embudo de conversión.

Etapa del Embudo	Evento	Descripción	Métrica Clave
🟢 Descubrimiento	first_visit	El usuario entra por primera vez al sitio o aplicación de Mercado Libre.	Número de nuevos usuarios / sesiones nuevas
🟡 Interés / Consideración	select_item / select_promotion	El usuario selecciona un producto o una promoción específica, mostrando intención de compra.	Tasa de clics (CTR) en productos
🟠 Intención de Compra	add_to_cart	El usuario añade un producto al carrito.	Porcentaje de usuarios que agregan al carrito después de ver un producto
🔵 Inicio de Compra	begin_checkout	El usuario inicia el proceso de pago.	Porcentaje de carritos que inician el checkout
🟣 Información de Envío	add_shipping_info	El usuario ingresa su dirección o método de envío.	Porcentaje de checkouts que completan la información de envío
🟤 Información de Pago	add_payment_info	El usuario agrega o selecciona un método de pago.	Porcentaje de checkouts que agregan información de pago
🔴 Conversión / Compra	purchase	El usuario completa la compra.	Tasa de conversión final (compras / sesiones)
Recuerda, mantener el precódigo de cada ejercicio y solo modificar lo especificado en las instrucciones para evitar problemas con la plataforma. 

Para regresar al precódigo, puedes usar el botón de Reiniciar el espacio de trabajo */

-- 1) Crea una CTE por evento con el rango de fechas deseado
WITH cte_first_visit AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name = 'first_visit'
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
cte_select_item AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name IN ('select_item', 'select_promotion')
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
cte_add_to_cart AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name = 'add_to_cart'
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
cte_begin_checkout AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name = 'begin_checkout'
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
    cte_add_shipping_info AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name = 'add_shipping_info'
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
    cte_add_payment_info AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name = 'add_payment_info'
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
cte_purchase AS (
  SELECT DISTINCT user_id
    FROM mercadolibre_funnel
    WHERE event_name = 'purchase'
        AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
)
    SELECT 
    COUNT (usuarios_first_visit.user_id) AS usuarios_first_visit, 
    COUNT (usuarios_select_item.user_id) AS usuarios_select_item, 
    COUNT (usuarios_add_to_cart.user_id) AS usuarios_add_to_cart, 
    COUNT (usuarios_begin_checkout.user_id) AS usuarios_begin_checkout, 
    COUNT (usuarios_add_shipping_info.user_id) AS usuarios_add_shipping_info, 
    COUNT (usuarios_add_payment_info.user_id) AS usuarios_add_payment_info,
    COUNT (usuarios_purchase.user_id) AS usuarios_purchase
        FROM cte_first_visit AS usuarios_first_visit
LEFT JOIN cte_select_item AS usuarios_select_item
    ON usuarios_first_visit.user_id = usuarios_select_item.user_id
LEFT JOIN cte_add_to_cart AS usuarios_add_to_cart
    ON usuarios_select_item.user_id = usuarios_add_to_cart.user_id
LEFT JOIN cte_begin_checkout AS usuarios_begin_checkout
    ON usuarios_add_to_cart.user_id = usuarios_begin_checkout.user_id
LEFT JOIN cte_add_shipping_info AS usuarios_add_shipping_info
    ON usuarios_begin_checkout.user_id = usuarios_add_shipping_info.user_id
LEFT JOIN cte_add_payment_info AS usuarios_add_payment_info
    ON usuarios_add_shipping_info.user_id = usuarios_add_payment_info.user_id
LEFT JOIN cte_purchase AS usuarios_purchase
    ON usuarios_add_payment_info.user_id = usuarios_purchase.user_id

-- 2) Une las CTEs anclando en signup y cuenta usuarios por etapa
/* 
2.

Calcular conversiones entre etapas
Objetivo: A partir de los conteos por etapa del embudo, calcular el porcentaje de conversión desde la etapa inicial (first_visit) hacia cada etapa. */

WITH first_visit AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name = 'first_visit'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
select_item AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name IN ('select_item', 'select_promotion')
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_to_cart AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name = 'add_to_cart'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
begin_checkout AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name = 'begin_checkout'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_shipping_info AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name = 'add_shipping_info'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_payment_info AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name = 'add_payment_info'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
purchase AS (
  SELECT DISTINCT user_id
  FROM mercadolibre_funnel
  WHERE event_name = 'purchase'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
), 
funnel_counts AS(
SELECT
  COUNT(fv.user_id) AS usuarios_first_visit,
  COUNT(si.user_id) AS usuarios_select_item,
  COUNT(a.user_id) AS usuarios_add_to_cart,
  COUNT(bc.user_id) AS usuarios_begin_checkout,
  COUNT(asi.user_id) AS usuarios_add_shipping_info,
  COUNT(api.user_id) AS usuarios_add_payment_info,
  COUNT(p.user_id) AS usuarios_purchase
FROM first_visit fv
LEFT JOIN select_item si        ON fv.user_id = si.user_id
LEFT JOIN add_to_cart a         ON fv.user_id = a.user_id
LEFT JOIN begin_checkout bc     ON fv.user_id = bc.user_id
LEFT JOIN add_shipping_info asi ON fv.user_id = asi.user_id
LEFT JOIN add_payment_info api  ON fv.user_id = api.user_id
LEFT JOIN purchase p            ON fv.user_id = p.user_id
)

-- ESCRIBE TU CODIGO AQUI
SELECT
    ROUND (usuarios_select_item * 100.0/ NULLIF(usuarios_first_visit,0),2) AS conversion_select_item,
    ROUND (usuarios_add_to_cart * 100.0/ NULLIF(usuarios_first_visit,0),2) AS conversion_add_to_cart,
    ROUND (usuarios_begin_checkout * 100.0/ NULLIF(usuarios_first_visit,0),2) AS conversion_begin_checkout,
    ROUND (usuarios_add_shipping_info * 100.0/ NULLIF(usuarios_first_visit,0),2) AS conversion_add_shipping_info,
    ROUND (usuarios_add_payment_info * 100.0/ NULLIF(usuarios_first_visit,0),2) AS conversion_add_payment_info,
    ROUND (usuarios_purchase * 100.0/ NULLIF(usuarios_first_visit,0),2) AS conversion_purchase
FROM funnel_counts

/* 3.

Segmentar el Embudo General por país
Objetivo: agrupa las conversiones del embudo por país (country) y detecta en que etapa del funnel se pierde más a los usuarios. */

-- OBJETIVO: actualizar este código para segmentar el embudo por país (country)
-- 1) Incluye country en TODOS los CTEs (first_visits, select_item, ..., purchase)
-- 2) En funnel_counts: une por user_id y country; agrupa por fv.country
-- 3) En la SELECT final: calcula conversiones (%) sobre usuarios_first_visits por país

WITH first_visits AS (
  SELECT DISTINCT user_id,
    country
  FROM mercadolibre_funnel
  WHERE event_name = 'first_visit'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
select_item AS (
  SELECT DISTINCT user_id,
     country
  FROM mercadolibre_funnel
  WHERE event_name IN ('select_item', 'select_promotion')
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_to_cart AS (
  SELECT DISTINCT user_id,
    country
  FROM mercadolibre_funnel
  WHERE event_name = 'add_to_cart'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
begin_checkout AS (
  SELECT DISTINCT user_id,
     country
  FROM mercadolibre_funnel
  WHERE event_name = 'begin_checkout'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_shipping_info AS (
  SELECT DISTINCT user_id,
    country
  FROM mercadolibre_funnel
  WHERE event_name = 'add_shipping_info'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
add_payment_info AS (
  SELECT DISTINCT user_id,
     country
  FROM mercadolibre_funnel
  WHERE event_name = 'add_payment_info'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
purchase AS (
  SELECT DISTINCT user_id,
     country
  FROM mercadolibre_funnel
  WHERE event_name = 'purchase'
    AND event_date BETWEEN '2025-01-01' AND '2025-08-31'
),
funnel_counts AS(
SELECT
  fv.country,
  COUNT(fv.user_id) AS usuarios_first_visit,
  COUNT(si.user_id) AS usuarios_select_item,
  COUNT(a.user_id) AS usuarios_add_to_cart,
  COUNT(bc.user_id) AS usuarios_begin_checkout,
  COUNT(asi.user_id) AS usuarios_add_shipping_info,
  COUNT(api.user_id) AS usuarios_add_payment_info,
  COUNT(p.user_id) AS usuarios_purchase
FROM first_visits fv
LEFT JOIN select_item si        ON fv.user_id = si.user_id 
    AND fv.country = si.country
LEFT JOIN add_to_cart a         ON fv.user_id = a.user_id
    AND fv.country = a.country
LEFT JOIN begin_checkout bc     ON fv.user_id = bc.user_id
    AND fv.country = bc.country
LEFT JOIN add_shipping_info asi ON fv.user_id = asi.user_id
    AND fv.country = asi.country
LEFT JOIN add_payment_info api  ON fv.user_id = api.user_id
    AND fv.country = api.country
LEFT JOIN purchase p            ON fv.user_id = p.user_id
    AND fv.country = p.country
GROUP BY fv.country 
)
SELECT
   country,
    usuarios_select_item * 100.0/ NULLIF(usuarios_first_visit,0) AS conversion_select_item,
    usuarios_add_to_cart * 100.0/ NULLIF(usuarios_first_visit,0) AS conversion_add_to_cart,
    usuarios_begin_checkout * 100.0/ NULLIF(usuarios_first_visit,0) AS conversion_begin_checkout,
    usuarios_add_shipping_info * 100.0/ NULLIF(usuarios_first_visit,0) AS conversion_add_shipping_info,
    usuarios_add_payment_info * 100.0/ NULLIF(usuarios_first_visit,0) AS conversion_add_payment_info,
    usuarios_purchase * 100.0/ NULLIF(usuarios_first_visit,0) AS conversion_purchase
FROM funnel_counts
ORDER BY conversion_purchase DESC

/* 1.

Contar usuarios activos acumulados por país (D7, D14, D21, D28)
Objetivo: Para cada país, contar usuarios activos acumulados desde su registro, en el rango 2025-01-01 → 2025-08-31, al día 7, día 14, día 21 y día 28. */

-- Objetivo: SOLO CONTEOS acumulados por país (sin porcentajes)
SELECT
  country,
    COUNT (DISTINCT CASE WHEN day_after_signup >= 7 AND active = 1 THEN user_id END) AS users_d7,
    COUNT (DISTINCT CASE WHEN day_after_signup >= 14 AND active = 1 THEN user_id END) AS users_d14,
    COUNT (DISTINCT CASE WHEN day_after_signup >= 21 AND active = 1 THEN user_id END) AS users_d21,
    COUNT (DISTINCT CASE WHEN day_after_signup >= 28 AND active = 1 THEN user_id END) AS users_d28
FROM mercadolibre_retention
WHERE activity_date BETWEEN '2025-01-01' AND '2025-08-31'
GROUP BY country
ORDER BY country 

/* 2.

Convertir conteos a % de retención por país
Objetivo: Convertir los conteos del Task 1 en porcentajes de retención por país al día 7, día 14, día 21 y día 28. */

-- Objetivo: convertir los conteos del Task 1 en porcentajes por país
SELECT
  country,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 7  AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1)  AS retention_d7_pct,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 14 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1)  AS retention_d14_pct,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 21 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1)  AS retention_d21_pct,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 28 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1)  AS retention_d28_pct
FROM mercadolibre_retention
WHERE activity_date BETWEEN '2025-01-01' AND '2025-08-31'
GROUP BY country
ORDER BY country;

/* 3.

Definir la cohorte de registro
Objetivo:  Ahora vamos a analizar la retención por cohort. El primer paso es crear una consulta SQL que asigne el cohort en formato YYYY-MM a cada usuario (usando su primera fecha de registro).  */

SELECT user_id,
    TO_CHAR(DATE_TRUNC('month', MIN(signup_date::date)), 'YYYY-MM')
FROM mercadolibre_retention
GROUP BY user_id
LIMIT 5

/* 4.

Calcular retención por cohorte y periodo D7, D14, D21, D28
Objetivo: Ahora, para cada cohorte mensual (YYYY-MM), vas a calcular el % de usuarios activos al día 7, 14, 21, y 28  desde su registro. */

-- 1) CTE para chorte:
WITH cohort AS (
SELECT
user_id,
TO_CHAR(DATE_TRUNC('month', MIN(signup_date)), 'YYYY-MM') AS cohort
FROM mercadolibre_retention
GROUP BY user_id
),
activity AS (
    SELECT 
    r.user_id,
    c.cohort,
    r.day_after_signup,
    r.active
    FROM mercadolibre_retention AS r
    LEFT JOIN cohort AS c ON r.user_id = c.user_id
    WHERE r.activity_date BETWEEN '2025-01-01' AND '2025-08-31'
   )
    SELECT 
    cohort,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 7 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1) AS retention_d7_pct,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 14 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1) AS retention_d14_pct,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 21 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1) AS retention_21_pct,
    ROUND(COUNT(DISTINCT CASE WHEN day_after_signup >= 28 AND active = 1 THEN user_id END)*100.0 / NULLIF(COUNT(DISTINCT user_id),0),1) AS retention_d28_pct
FROM activity
GROUP BY cohort
ORDER BY cohort;