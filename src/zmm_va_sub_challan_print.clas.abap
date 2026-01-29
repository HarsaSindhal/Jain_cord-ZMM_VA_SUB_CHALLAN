CLASS zmm_va_sub_challan_print DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

    CLASS-DATA : access_token TYPE string .
    CLASS-DATA : xml_file TYPE string .
    TYPES :      BEGIN OF struct,
        xdp_template TYPE string,
        xml_data     TYPE string,
        form_type    TYPE string,
        form_locale  TYPE string,
        tagged_pdf   TYPE string,
        embed_font   TYPE string,
      END OF struct.

    CLASS-METHODS :
      create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check ,
      read_posts
        IMPORTING VALUE(challan)  TYPE I_BillingDocument-BillingDocument
                  VALUE(year)     TYPE string
                  value           TYPE  string
        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check .
  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZMM_VA_SUB_CHALLAN_PRINT IMPLEMENTATION.


  METHOD create_client .
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD .


  METHOD if_oo_adt_classrun~main.
*        DATA(test)  = read_posts( challan =  ''  year = '' value = 'S') .
  ENDMETHOD.


  METHOD read_posts .

    DATA lv_xml TYPE string.
    DATA xsml TYPE string.
    DATA n TYPE n VALUE 0 .


    challan = |{  challan alpha = in }|.



    SELECT DISTINCT * FROM I_BillingDocument AS a
             LEFT JOIN I_BillingDocumentItem AS b ON ( b~BillingDocument = a~BillingDocument  )
             LEFT JOIN I_Product AS c ON ( c~Product = b~Product  )
             LEFT JOIN I_MaterialDocumentItem_2 as k on k~MaterialDocument = b~ReferenceSDDocument
             and k~MaterialDocumentItem = right( b~ReferenceSDDocumentItem,4 )
             AND k~DebitCreditCode = 'S'
             LEFT JOIN I_PurchaseOrderAPI01 as k1 on k1~PurchaseOrder = k~PurchaseOrder
             LEFT JOIN I_MaterialDocumentHeader_2 AS e ON ( e~MaterialDocument = b~ReferenceSDDocument  )


             WHERE b~BillingDocument = @challan AND a~FiscalYear = @year
             INTO TABLE  @DATA(it).
    SORT it  ASCENDING BY b-BillingDocument b-product.
    READ TABLE it INTO DATA(wa) INDEX 1.







*  SELECT FROM i_product AS A
*     FIELDS
*     A~LaboratoryOrDesignOffice,
*     A~Product
*
*   WHERE A~Product = @wa-B-Product
*   AND A~LaboratoryOrDesignOffice IS NOT INITIAL
*    INTO  @DATA(LabOffice) .
*    ENDSELECT.

      SELECT SINGLE personfullname FROM i_businessuserbasic WITH PRIVILEGED ACCESS WHERE userid = @wa-b-createdbyuser INTO @DATA(prepaid) .

select single e~PurchasingDocumentTypeName,
              C~batch ,
              c~TotalGoodsMvtAmtInCCCrcy,
              a~NetPriceAmount,
*              f~remark1,
              A~PURCHASEORDER
             from I_MaterialDocumentItem_2 AS   c
             LEFT JOIN I_PurchaseOrderAPI01 AS d ON ( d~PurchaseOrder = c~PurchaseOrder )
             INNER JOIN I_PurchaseOrderItemAPI01 AS a ON ( a~PurchaseOrder = d~PurchaseOrder ) "and a~PurchaseOrderItem = c~PurchaseOrderItem )
             LEFT JOIN I_PurchasingDocumentTypeText AS e ON ( e~PurchasingDocumentType = d~PurchaseOrderType and e~Language = 'E' )
*             LEFT JOIN zmm_trnsr_psting as f on ( c~MaterialDocument = f~docno ) ZTABLE




             where c~MaterialDocument = @wa-b-ReferenceSDDocument
             and  c~MaterialDocumentItem = @wa-b-ReferenceSDDocumentItem

              into @data(po_type).

*    SELECT SINGLE * FROM i_purchaserequisitionapi01 WHERE purchaserequisition  = @challan INTO @DATA(it1).
*   SELECT SINGLE YY1_Remark1_BDH FROM I_BillingDocumentBasic where BillingDocument = @wa-b-BillingDocument into @data(remark).

*  data(remark) = wa-a-YY1_Remark1_BDH . ""
*
   SELECT SINGLE * FROM  zmm_supplier_addr WITH PRIVILEGED ACCESS
    WHERE supplier = @wa-k1-Supplier INTO @DATA(add1).



*       DATA challan1 TYPE string.
       DATA Po_typeName TYPE string.
*      challan1 = |{  challan alpha = out }|.

     Po_typeName =  po_type-PurchasingDocumentTypeName .

      REPLACE ALL OCCURRENCES OF 'PO' IN Po_typeName WITH 'CHALLAN'.
      TRANSLATE Po_typeName TO UPPER CASE.


      DATA potype TYPE string.
      IF po_type-NetPriceAmount = '0.00'.
         potype = | { Po_typeName }   "R/F" |.
         else.
         potype = Po_typeName.
      endif.



SELECT SINGLE FROM I_BillingDocumentItem WITH PRIVILEGED ACCESS AS A
FIELDS A~Plant WHERE A~BillingDocument = @challan INTO @DATA(PLANT) .

    IF plant = '1100' .
      DATA(COMPANY) = 'S' .
      ELSEIF plant =  '1200 ' .
      COMPANY = 'G' .
  ENDIF.

 DATA: v_date TYPE string.
    v_date = wa-a-BillingDocumentDate.
    CONCATENATE v_date+0(4) v_date+4(2) v_date+6(2) INTO v_date SEPARATED BY '.'.


DATA: v_time TYPE string.
      v_time = sy-timlo.

      CONCATENATE v_time+0(2) v_time+2(2) v_time+4(2) INTO v_time SEPARATED BY ':'.

    DATA: v_date1 TYPE string.
    v_date1 = sy-datum.
    CONCATENATE v_date1+0(4) v_date1+4(2) v_date1+6(2) INTO v_date1 SEPARATED BY '.'.




    lv_xml =
    |<form1>| &&
    |<Subform1>| &&
    |<Subform2>| &&
    |<DATETIME>Date:- { v_date1 }, Time:-{ v_time }</DATETIME>| &&
*    |<TypeName>{ potype }</TypeName>| &&
    |<TypeName> SUBCONTRACTING CHALLAN         </TypeName>| &&
    |<CompanyName>| &&
    |<Zcompany>{ company }</Zcompany>| && """"""""""""""
    |<CName></CName>| &&
*    |<PURCHASEORDER> PO NUMBER :{ po_type-PurchaseOrder }</PURCHASEORDER>| &&
    |</CompanyName>| &&
    |<SONo/>| &&
    |<REFDOC>{ wa-b-ReferenceSDDocument }</REFDOC>| &&
    |</Subform2>| &&
*    |<TypeName>{  }</TypeName>| &&
    |<headerleft>| &&
    |<jobwork>{ add1-SupplierName }</jobwork>| &&
    |<address>{ add1-streete },{ cl_abap_char_utilities=>cr_lf }{ ADD1-StreetPrefixName1 }</address>| &&
    |<address1>{ add1-city } , { add1-post }</address1>| &&
    |<gstno>{ add1-TaxNumber3 }</gstno>| &&
    |</headerleft>| &&
    |<headerright>| &&
    |<challanno>{ challan ALPHA = OUT }</challanno>| &&
    |<challandate>{ wa-e-PostingDate }</challandate>| &&
    |<mobileno>{ wa-b-SalesDocument } / { wa-b-SalesDocumentItem }</mobileno>| &&
    |<masterno>{ wa-b-ReferenceSDDocument }</masterno>| &&
    |<purchaseorder1>{ po_type-PurchaseOrder }</purchaseorder1>| &&
    |</headerright>| .



    DATA mtr1 TYPE p DECIMALS 2.
    DATA pcs TYPE p DECIMALS 0.
    DATA mtr TYPE p DECIMALS 2.
    DATA m TYPE p DECIMALS 3.
    DATA piesce TYPE string.
    DATA pc TYPE string.
    DATA RM TYPE string.
    DATA rate TYPE p DECIMALS 2.
    DATA zQuantity TYPE p DECIMALS 3.

""""""""""""""""""""""""""" GROUP BY BASE ON MATERIAL""""""""""""""""""""""""""""
 SORT it BY B-Product .
DATA(it_MAT) = it[] .

DELETE ADJACENT DUPLICATES FROM it_MAT COMPARING B-Product k-Batch .



"""""""""""""""""""""""""""""""""""""""""""""""""""
    LOOP AT it_MAT INTO DATA(wa_mat) .
      n = n + 1 .
   SELECT SINGLE ConsumptionTaxCtrlCode FROM I_ProductPlantBasic WHERE Product = @wa_mat-B-Product INTO @DATA(hsn) .


      if wa_mat-c-BaseUnit = 'ST'.
      pc = wa_mat-c-BaseUnit = 'PC'.
       ELSEIF
       wa_mat-c-BaseUnit = 'M'.
       pc = wa_mat-c-BaseUnit = 'M'.
       ELSEIF
       wa_mat-c-BaseUnit = 'ZR'.
       pc = wa_mat-c-BaseUnit = 'RM'.
       endif.


       SELECT SINGLE  FROM I_ProductUnitsOfMeasure as a
       FIELDS
       a~QuantityDenominator ,
       a~QuantityNumerator
        WHERE Product = @wa_mat-b-Product and AlternativeUnit = 'M' INTO @DATA(iv_c).


       SELECT SINGLE  FROM I_ProductUnitsOfMeasure as a
       FIELDS
       a~QuantityDenominator ,
       a~QuantityNumerator
       WHERE Product = @wa_mat-b-Product and AlternativeUnit = 'ST' INTO @DATA(iv_c1).

      SELECT SINGLE
       FROM I_BillingDocumentItemPrcgElmnt as a
      FIELDS
      a~ConditionRateValue
       WHERE BillingDocument = @wa_mat-b-BillingDocument
             AND BillingDocumentItem = @wa_mat-b-BillingDocumentItem
*             AND ConditionType = 'PCIP'
             AND ConditionType = 'ZR00'
             INTO @rate.

    LOOP AT it INTO DATA(iv) WHERE B-Product = wa_mat-B-Product .



      SELECT SINGLE  FROM I_MaterialDocumentItem_2  as a
       FIELDS
       a~QuantityInBaseUnit ,
       a~MaterialBaseUnit ,
       a~Material ,
       a~Batch

      WHERE Material = @iv-B-Product
      and MaterialDocument = @iv-b-ReferenceSDDocument
      and MaterialDocumentItem = @iv-b-ReferenceSDDocumentItem  INTO @DATA(Qty) .



*SELECT SINGLE  FROM I_MaterialDocumentItem_2  as a
*       FIELDS
*       a~QuantityInBaseUnit ,
*       a~MaterialBaseUnit ,
*       a~Material ,
*       a~Batch
*
*      WHERE Material = @iv-B-Product
*      and MaterialDocument = @iv-b-ReferenceSDDocument
**      and MaterialDocumentItem = @iv-b-ReferenceSDDocument
*        AND A~DebitCreditCode = 'H' INTO @DATA(TREMARK) .





* select single nooflines from zmm_trns_pst_itm where docno = @wa-b-ReferenceSDDocument and batch = @Qty-Batch and designcomponent = @qty-Material into @data(lineno).
* select single  from zva_trans_head FIELDS takadetails where docno = @wa-b-ReferenceSDDocument and designcomponent = @qty-Material into @data(takadetails).
* select single  from zva_trans_head FIELDS takadetails where docno = @wa-b-ReferenceSDDocument  into @data(takadetails).

  zQuantity = zQuantity + Qty-QuantityInBaseUnit .

  ENDLOOP. " IV

*        if Qty-MaterialBaseUnit = 'ST' .
*
*             if iv_c-QuantityDenominator <> '0' and iv_c-QuantityNumerator <> ' '.
*              m =   iv_c-QuantityDenominator / iv_c-QuantityNumerator .
*             endif.
*
*        elseif Qty-MaterialBaseUnit = 'M' .
*            if iv_c1-QuantityNumerator <> '0' and iv_c1-QuantityDenominator <> ' '.
*              m =  ( iv_c1-QuantityNumerator / iv_c1-QuantityDenominator ) .
*            endif.
*
*        elseif Qty-MaterialBaseUnit = 'ZR' .
*            if iv_c1-QuantityNumerator <> '0' and iv_c1-QuantityDenominator <> ' '.
*              m =  ( iv_c1-QuantityNumerator / iv_c1-QuantityDenominator ).
*            endif.
*
*        endif.
*
*        if Qty-MaterialBaseUnit = 'M' .
*          if zQuantity <> '0' and m <> ' '.
*           piesce =  (  zQuantity / m ) .
*          endif.
*
*        elseif Qty-MaterialBaseUnit = 'ZR' .
*          if zQuantity <> '0' and m <> ' '.
*            piesce =   (  zQuantity / m ) .
*          endif.
*
*        elseif  Qty-MaterialBaseUnit = 'ST' .
*        piesce =  (  iv-b-BillingQuantity ) .
*
*        endif.
**************************prem singh  "20.06.2024
*       if pc = 'PC' .
*          pcs =   zQuantity.
*       else.
*          pcs =   piesce.
*       ENDIF.
****************************prem singh "20.06.2024
*      mtr =  ( pcs * m ) .
**      mtr1 = mtr.
*      if pc = 'M' .
*       mtr1 =   (  zQuantity ) .
*       else.
*       mtr1 =   mtr .
*       ENDIF.

* ENDLOOP. " IV

   lv_xml  =  lv_xml &&
         |<tabsub>| &&
         |<Row1>| &&
         |<Srno>{ n }</Srno>| &&
         |<Design>{ iv-b-Product }</Design>| &&
         |<Quality>{ iv-b-BillingDocumentItemText }</Quality>| &&
         |<HSN>{ hsn }</HSN>| &&
         |<Qty>{ zQuantity }</Qty>| &&
         |<uom>{ pc }</uom>| &&
*         |<line>{ lineno }</line>| &&
         |<pcs>{ pcs }</pcs>| &&
*         |<cut>{ m }</cut>| &&
         |<cut>{ iv-k-Batch }</cut>| &&
         |<mtr>{ mtr1 }</mtr>| &&
         |<rate>{ rate }</rate>| &&
         |<amount></amount>| &&
         |</Row1>| &&
         |<takaremarks></takaremarks>| &&
         |</tabsub>| .

*{ iv_d-ConditionRateAmount }
*  |<cut>{ Value1 }</cut>| &&

   clear : iv_c,iv_c1,m,pcs,mtr1, zQuantity .

    ENDLOOP. " wa_mat
    clear : iv_c,mtr,iv, pc.
*    lineno .

    lv_xml =  lv_xml &&
*    |<taka>{ qty }</taka>| &&
*    |<remark>{ remark }</remark>| &&
*    |<remark>{ po_type-remark1 }</remark>| &&
    |<PREPAIDEBY>{ prepaid }</PREPAIDEBY>| &&
    |</Subform1>| &&
    |</form1>| .


    CALL METHOD zadobe_print=>adobe(
      EXPORTING
        form_name = 'ZVA_SUBCONE_CHALLAN'
        xml       = lv_xml
      RECEIVING
        result    = result12 ).



  ENDMETHOD.
ENDCLASS.
