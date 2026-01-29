@AbapCatalog.sqlViewName: 'ZQTY'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sum Of Field qty'
define view ZMM_QTY as select from I_MaterialDocumentItem_2 as A
                       left outer join I_BillingDocumentItem as B  on A.Material  = B.Product
                       left outer join I_BillingDocument as c on ( B.BillingDocument = c.BillingDocument )
                      
{

key A.Material,
B.BillingDocumentItemText,
A.MaterialDocument,
A.MaterialDocumentItem,
c.BillingDocument,

cast(sum(A.QuantityInBaseUnit) as abap.dec( 13, 2 ))  as qty
    
}

where A.MaterialBaseUnit = 'M'

group by A.Material,
B.BillingDocumentItemText,
A.MaterialDocument,
A.MaterialDocumentItem,
c.BillingDocument
 