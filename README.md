# AgroFincas

Sistema para llevar los registros agrícolas de una o varias fincas, siguiendo las Buenas Prácticas Agrícolas (BPA). Es mi proyecto formativo del SENA en Análisis y Desarrollo de Software (ADSO).

## Qué hace

- Registra fincas y sus lotes.
- Guarda qué cultivo hay en cada lote y cuántas plantas tiene.
- Anota las labores (poda, plateo, riego) con quién las hizo y las horas.
- Lleva el registro BPA de cada aplicación de plaguicidas o fertilizantes.
- Registra las cosechas por lote.
- Maneja usuarios con roles: administrador, trabajador y técnico.

## Herramientas

HTML, CSS, JavaScript, PHP y MySQL (phpMyAdmin). Para probar en local uso XAMPP y para publicar, InfinityFree.

## Estructura

- `sql/`: script de la base de datos (11 tablas).
- `css/`, `js/`, `php/`, `img/`: la interfaz web y su conexión con la base de datos (en construcción).

## Cómo montar la base de datos

1. Crear una base de datos vacía en phpMyAdmin.
2. Entrar a la pestaña SQL.
3. Pegar el contenido de `sql/agrofincas.sql` y ejecutarlo.

## Autor

Robinson Laguna Moreno, ficha 3336085, SENA.
