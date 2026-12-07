-- fact_bill_of_materials
-- Grain: one row per subcomponent used to assemble a product.
-- product_assembly_sk and component_sk both point at dim_product in two roles.

CREATE OR REPLACE TABLE fact_bill_of_materials AS
SELECT
    row_number() OVER (ORDER BY b.BillOfMaterialsID) AS bill_of_materials_sk,
    pa.product_sk AS product_assembly_sk,
    pc.product_sk AS component_sk,
    CAST(strftime(b.StartDate, '%Y%m%d') AS INTEGER) AS start_date_key,
    CAST(strftime(b.EndDate, '%Y%m%d') AS INTEGER) AS end_date_key,
    u.unit_measure_sk,
    b.BOMLevel AS bom_level,
    b.PerAssemblyQty AS per_assembly_qty
FROM oltp.Production.BillOfMaterials b
LEFT JOIN dim_product pa ON pa.product_id = b.ProductAssemblyID
LEFT JOIN dim_product pc ON pc.product_id = b.ComponentID
LEFT JOIN dim_unit_measure u ON u.unit_measure_code = b.UnitMeasureCode;
