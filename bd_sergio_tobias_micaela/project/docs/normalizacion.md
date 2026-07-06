# Proceso de normalización — RiwiSupply S.A.S.

## 1. Estructura inicial

El archivo `Dataset_RiwiSupply` contiene una única hoja (`raw_data`) con 19 registros
y 11 columnas, mezclando en una sola fila datos de proveedor, ciudad del proveedor,
bodega, ciudad de la bodega, producto, categoría, cantidad, precio unitario, tipo de
movimiento (IN/OUT) y orden de compra:

```
MovementDate | SupplierName | SupplierCity | Warehouse | WarehouseCity |
ProductName | Category | Quantity | UnitPrice | MovementType | PurchaseOrder
```

Esta es una tabla totalmente desnormalizada (equivalente a un "Excel plano"): cada
fila repite información de proveedor, bodega, producto y categoría que en realidad
es fija para cada entidad, no para cada movimiento.

## 2. Problemas identificados

- **Proveedores duplicados con formatos distintos**: "Aceros del Norte S.A.S",
  "Aceros del Norte", "ACEROS NORTE" son el mismo proveedor.
- **Ciudades escritas de forma inconsistente**: "Cartagena"/"Ctg",
  "Barranquilla"/"Barranquila"/"B/quilla", "Santa Marta"/"Sta Marta".
- **Bodegas con nombres repetidos en distinto formato**: "Bodega Central" vs
  "Bod. Central".
- **Productos con nombres inconsistentes**: "Disco de Corte 4.5" vs
  "Disco Corte 4.5"; "Guante Nitrilo" vs "Guantes de Nitrilo"; "Electrodo E6013"
  vs "Soldadura E6013" (mismo producto, referencia técnica E6013).
- **Categorías repetidas con distinta ortografía**: "Herramienta"/"Herramientas",
  "Consumible"/"Consumibles", "EPP"/"Elementos Protección".
- **Campos redundantes**: la ciudad del proveedor y la ciudad de la bodega se
  repiten en cada fila en lugar de estar asociadas una sola vez a su entidad.
- **Dependencias mezcladas**: una misma fila combina atributos de 4 entidades
  distintas (proveedor, producto, bodega, movimiento), lo que impide mantener
  la información de forma consistente y facilita errores de captura.

## 3. Aplicación de las formas normales

### Primera Forma Normal (1FN)
- Todos los valores de la tabla original son atómicos (no hay listas ni valores
  compuestos en una misma celda), por lo que el dataset ya cumple 1FN a nivel de
  celda. El problema real es que **una sola tabla mezcla varias entidades**, lo
  cual se resuelve formalmente en 2FN/3FN.
- Como parte de 1FN se estandarizaron los valores de texto (proveedor, ciudad,
  bodega, producto, categoría) a una única forma canónica, eliminando las
  variantes de escritura antes de construir las tablas normalizadas.

### Segunda Forma Normal (2FN)
- Se separaron los atributos que dependen de una **entidad completa** y no de
  la fila de movimiento: `SupplierName`+`SupplierCity` → tabla `riwi_supplier`;
  `Warehouse`+`WarehouseCity` → tabla `riwi_warehouse`; `ProductName`+`Category`
  → tabla `riwi_product`. Esto elimina dependencias parciales, ya que estos
  atributos no dependen del movimiento en sí, sino de la entidad que referencian.
- Se creó `riwi_purchase` / `riwi_purchase_detail` para separar la información
  de la compra (proveedor, fecha, orden de compra) de las líneas de detalle
  (producto, cantidad, precio).

### Tercera Forma Normal (3FN)
- Se eliminaron dependencias transitivas: por ejemplo, la ciudad del proveedor
  ya no se almacena directamente en `riwi_supplier` como texto libre repetido,
  sino como clave foránea (`city_id`) a una tabla independiente `riwi_city`
  (usada también por `riwi_warehouse`). Así, si una ciudad cambia de nombre,
  se actualiza en un único lugar.
- La categoría del producto se movió a `riwi_category`, evitando que
  `riwi_product` dependa transitivamente de un texto de categoría repetido.
- El resultado final: cada atributo no clave depende únicamente de la llave
  primaria de su propia tabla, y no de otra columna no clave.

## 4. Resultado final normalizado

| Tabla | Descripción |
|---|---|
| `riwi_city` | Ciudades únicas (usadas por proveedores y bodegas) |
| `riwi_category` | Categorías de producto únicas |
| `riwi_supplier` | Proveedores únicos, referenciando su ciudad |
| `riwi_product` | Productos únicos, referenciando su categoría |
| `riwi_warehouse` | Bodegas únicas, referenciando su ciudad |
| `riwi_purchase` | Encabezado de una compra a un proveedor |
| `riwi_purchase_detail` | Detalle de productos comprados en cada compra |
| `riwi_movement` | Movimientos de inventario (IN/OUT) por producto y bodega |

**Decisión documentada sobre `PurchaseOrder`**: en los datos crudos, un mismo
código de orden de compra (`PurchaseOrder`) aparece asociado a proveedores y
productos distintos en diferentes filas (ej. `PO-1035` aparece con dos
proveedores diferentes). Esto es un dato de calidad inconsistente de origen, no
un identificador confiable de negocio. Por eso, en el modelo normalizado el
código de orden de compra se trata como un atributo descriptivo de
`riwi_purchase`, y la identidad real de la compra la da la llave primaria
`purchase_id` generada por el sistema, no el texto de la orden.

**Decisión documentada sobre "Compras" vs "Movimientos"**: las filas con
`MovementType = 'IN'` representan una compra real a un proveedor (por eso
generan un registro en `riwi_purchase` + `riwi_purchase_detail`, y además un
`riwi_movement` de entrada). Las filas `OUT` representan salidas de inventario
(despacho/consumo) que no están asociadas a un proveedor, por lo que solo
generan un registro en `riwi_movement`, con `purchase_detail_id` en `NULL`.
