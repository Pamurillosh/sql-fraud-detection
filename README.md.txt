#Detección de Fraude en Transacciones Bancarias

##Objetivo
Desarrollar un sistema de análisis para identificar patrones sospechosos en transacciones financieras.

##Modelo de datos
Se utilizaron tres tablas:
- clientes
- cuentas
- transacciones

##Técnicas utilizadas
- JOIN
- GROUP BY
- HAVING
- Funciones ventana (LAG, RANK, AVG OVER)
- DATEDIFF

##Análisis realizado

###Cambios bruscos
Identificación de transacciones que duplican el monto anterior.

###Transacciones rápidas
Detección de operaciones en intervalos menores a 5 minutos.

###Ranking de riesgo
Clasificación de clientes según volumen de dinero movido.

###Anomalías
Comparación de cada transacción contra el promedio por cuenta.

##Resultados
Se identificaron patrones que podrían indicar actividad fraudulenta, permitiendo priorizar clientes de alto riesgo.

##Conclusión
El uso de funciones ventana permite detectar anomalías avanzadas en datos financieros, aportando valor en la prevención de fraudes.

##Herramientas
- SQL Server