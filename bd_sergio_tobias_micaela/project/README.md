# RiwiSupply S.A.S. — Relational Database Project

## Project description
RiwiSupply S.A.S. is a company that distributes industrial supplies nationwide.
Its data (suppliers, products, categories, warehouses, purchases and inventory
movements) was previously kept in a single, inconsistent Excel file. This
project analyzes that raw dataset, normalizes it up to Third Normal Form (3NF),
designs an Entity-Relationship Model, and implements a fully working relational
database that stores the information consistently and answers the company's
key operational questions through SQL queries, views and a stored procedure.

## Technologies used
- MySQL 8.0 (compatible with MariaDB 10.11, used for local development/testing)
- Python (pandas) for data cleaning and CSV generation from the raw Excel file
- Graphviz for the Entity-Relationship diagram

## Database engine used
MySQL (scripts are ANSI-compatible with MariaDB as well).

## Explanation of the normalization process
See [`docs/normalizacion.md`](docs/normalizacion.md) for the full explanation
covering: initial structure, problems identified in the raw data, and the
transformations applied for 1NF, 2NF and 3NF.

Summary of data-quality issues fixed:
- Duplicate suppliers written in different formats ("Aceros del Norte S.A.S",
  "ACEROS NORTE").
- Inconsistent city names ("Barranquilla", "Barranquila", "B/quilla", "Ctg").
- Duplicate warehouse names ("Bodega Central" vs "Bod. Central").
- Inconsistent product names ("Disco de Corte 4.5" vs "Disco Corte 4.5").
- Repeated categories under different labels ("EPP" vs "Elementos Protección").

## Database structure
| Table | Purpose |
|---|---|
| `riwi_city` | Unique cities, referenced by suppliers and warehouses |
| `riwi_category` | Unique product categories |
| `riwi_supplier` | Unique suppliers, linked to a city |
| `riwi_product` | Unique products, linked to a category |
| `riwi_warehouse` | Unique warehouses, linked to a city |
| `riwi_purchase` | Purchase order header (supplier, date, order code) |
| `riwi_purchase_detail` | Purchase line items (product, quantity, unit price) |
| `riwi_movement` | Inventory movements (IN/OUT) per product and warehouse |

All table and column names are in English and use the `riwi_` prefix, as
required. Referential integrity is enforced through foreign keys, `NOT NULL`,
`UNIQUE` and `CHECK` constraints (see `sql/01_ddl.sql`).

## Entity Relationship Model
See [`docs/MER_RiwiSupply.pdf`](docs/MER_RiwiSupply.pdf) (also available as
`docs/MER_RiwiSupply.png`). It includes all entities, attributes, primary keys,
foreign keys, relationships and cardinalities.

## Instructions to create the database
1. Make sure you have MySQL 8.0 (or MariaDB 10.11+) running.
2. Run the DDL script:
   ```
   mysql -u root -p < sql/01_ddl.sql
   ```
   This creates the database `bd_sergio_tobias_micaela` and all `riwi_` tables.

## Instructions to load data
The raw Excel file (`Archivo Excel original`) was cleaned and canonicalized
with a Python/pandas script (name-matching + deduplication as described in
`docs/normalizacion.md`). The resulting normalized data was exported to CSV
(`data/*.csv`) and converted into a plain SQL insert script for portability:

```
mysql -u root -p < sql/02_load_data.sql
```
This inserts, in order: cities, categories, suppliers, products, warehouses,
purchases, purchase details, and movements — respecting all foreign keys.

Data-loading strategy note: since the original raw dataset only had 19 rows and
was not normalized, INSERT statements generated from the cleaned CSVs were used
instead of `LOAD DATA`/`COPY`, since it is the simplest and most portable
mechanism to demonstrate that the 3NF structure can store the same information
consistently while enforcing referential integrity.

## Explanation of each SQL query
All queries are in [`sql/04_queries.sql`](sql/04_queries.sql). Real execution
output is saved in [`evidence/queries_output.txt`](evidence/queries_output.txt).

1. **Available stock per product** — sums IN movements and subtracts OUT
   movements per product, so inventory staff can plan future purchases.
2. **Movements with product and warehouse detail** — lists every movement
   joined with its product and warehouse (and warehouse city), for logistics
   supervision.
3. **Total purchased per supplier** — aggregates `riwi_purchase` +
   `riwi_purchase_detail` by supplier to know total units and value bought
   from each one.
4. **Number of movements per warehouse** — counts movements grouped by
   warehouse to identify the busiest ones.
5. **Product with the highest purchase volume** — sums purchased quantity per
   product and returns the top one, to see which product has the highest
   turnover.
6. **Estimated inventory value per warehouse** — computes net stock (IN - OUT)
   valued at the registered unit price, grouped by warehouse.

> Note on sample data: the 19-row sample dataset provided for the assessment
> has more OUT than IN movements for some products, which produces negative
> net-stock figures in this small sample. This is expected for demo/sample
> data and does not affect the correctness of the model or the queries — in a
> real operational dataset, application-level controls would prevent stock
> from going negative.

## Data manipulation scripts
See [`sql/03_dml_operations.sql`](sql/03_dml_operations.sql) and its execution
evidence in [`evidence/dml_output.txt`](evidence/dml_output.txt):
- **Insert**: registers a new supplier ("Ferreteria del Caribe S.A.S") and a
  new associated product ("Careta de Soldar").
- **Update**: modifies the city of an existing supplier.
- **Delete**: removes a product with no movements associated (the one created
  in the insert step). Deleting a product that already has movements is
  blocked by the `ON DELETE RESTRICT` foreign key (demonstrated and explained
  in the script's comments).

## Extra points implemented (+20 pts)
See [`sql/05_extra_views_procedure.sql`](sql/05_extra_views_procedure.sql):
- **View `riwi_vw_product_stock`**: current stock per product/category.
- **View `riwi_vw_supplier_purchases`**: purchasing summary per supplier.
- **Stored procedure `riwi_sp_get_supplier(p_supplier_id)`**: returns one
  supplier's info if an id is provided, or all suppliers if `NULL` is passed.

## Repository structure
```
├── README.md
├── sql/
│   ├── 01_ddl.sql
│   ├── 02_load_data.sql
│   ├── 03_dml_operations.sql
│   ├── 04_queries.sql
│   └── 05_extra_views_procedure.sql
├── data/                     # cleaned CSVs used to build the load script
├── docs/
│   ├── normalizacion.md
│   ├── MER_RiwiSupply.pdf
│   └── MER_RiwiSupply.png
├── evidence/                 # real execution output of DML and queries
└── Dataset_RiwiSupply_-_Jornada_AM.xlsx   (original source file)
```

## GitHub repository


## Developer information
- **Full name**: Sergio David Tobias Viloria
- **Clan**: Micaela
