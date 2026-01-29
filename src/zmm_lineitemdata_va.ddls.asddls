@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'va subcone print'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZMM_LINEITEMDATA_VA as select from I_BillingDocumentItem as a
     left outer join I_ProductPlantBasic as b on ( b.Product = a.Product )
     left outer join I_MaterialDocumentItem_2 as c on ( c.Material = a.Product  
                                      and c.MaterialDocument = a.ReferenceSDDocument )
                                    //  and c.MaterialDocumentItem =  a.ReferenceSDDocumentItem )
     left outer join I_Product as d on ( d.Product = a.Product )                               
     left outer join I_ProductUnitsOfMeasure as e on ( e.Product = a.Product and e.AlternativeUnit = 'M' )                               
{
    key a.Product as design,
        a.BillingDocumentItemText as Quality,
        b.ConsumptionTaxCtrlCode as HSN,
        c.MaterialBaseUnit,
        @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
        c.QuantityInBaseUnit as Qty,
        case when d.BaseUnit = 'ST' then 'PC' when d.BaseUnit = 'M' then 'M' 
        when  d.BaseUnit = 'ZR' then 'RM' end as UOM,
        @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
        case when d.BaseUnit = 'ST' then c.QuantityInBaseUnit end as pcs,
        case when c.MaterialBaseUnit = 'M' and c.QuantityInBaseUnit <> 0  then c.MaterialBaseUnit end as prem,
        e.AlternativeUnit,
        @Semantics.quantity.unitOfMeasure: 'AlternativeUnit'
        e.QuantityDenominator,
        e.BaseUnit,
        @Semantics.quantity.unitOfMeasure: 'BaseUnit'
        e.QuantityNumerator
//        @Semantics.quantity.unitOfMeasure: 'AlternativeUnit'
//        e.QuantityDenominator / e.QuantityNumerator  as metter
     //   e.AlternativeUnit,
     //   @Semantics.quantity.unitOfMeasure: 'AlternativeUnit'
     //   case when c.MaterialBaseUnit = 'ST' and e.QuantityDenominator <> 0 and e.QuantityNumerator is not null
      //  then e.QuantityDenominator / e.QuantityNumerator  end as metter 
        
        
}where e.QuantityDenominator <> 0 
