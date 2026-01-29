CLASS zcl_mm_va_sub_challan DEFINITION
   PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES : BEGIN OF st_itm ,
              purgorgcompanycode            TYPE c LENGTH 4,
              materialdocument              TYPE c LENGTH 10,
              materialdocumentyear          TYPE n LENGTH 4,
              materialdocumentitem          TYPE n LENGTH 4,
              in_sequencenumber             TYPE n LENGTH 4,
              in_subcontrgdocnmbr           TYPE c LENGTH 10,
              in_subcontractingdocumentitem TYPE n LENGTH 6,
              materialdocpostgdate          TYPE string,
              goodsmovementtype             TYPE c LENGTH 3,
              plant                         TYPE c LENGTH 4,
              quantityinbaseunit            TYPE d16n,
              in_gritemremainingquantity    TYPE d16n,
              baseunit                      TYPE c LENGTH 5,
              quantity                      TYPE d16n,
              in_challanitemopenquantity    TYPE d16n,
              material                      TYPE c LENGTH 18,
              activesupplier                TYPE c LENGTH 10,
              in_subcontrgitmrcnldqty       TYPE d16n,
              quantityunit                  TYPE c LENGTH 5,
              in_challanitemstatus          TYPE c LENGTH 1,
              issgorrcvgstkidfgspclstktype  TYPE c LENGTH 5,
              batch                         TYPE c LENGTH 10,
            END OF st_itm .

    DATA challan            TYPE string .
    DATA challanvar         TYPE c LENGTH 500 .
    DATA fromchnumber  TYPE i_billingdocument-billingdocument .
    DATA tochnnum    TYPE i_billingdocument-billingdocument .
    DATA printtype          TYPE string.
    DATA year               TYPE string .
    DATA round              TYPE string.
    DATA fromto                              TYPE string.
*    DATA: value       TYPE string,
*          pdf_xstring TYPE xstring.




    CLASS-DATA : it1 TYPE TABLE OF st_itm .
    TYPES: BEGIN OF st2 ,
             results LIKE  it1,
           END OF st2 .
    CLASS-DATA : it_data TYPE TABLE OF  st2 .

    TYPES : BEGIN OF st3 ,
              challan           TYPE string,
              challanvar        TYPE c LENGTH 500,
              fromchallannumber TYPE i_billingdocument-billingdocument,
              tochallannumber   TYPE i_billingdocument-billingdocument,
              printtype         TYPE string,
              fromto            TYPE string,
              year              TYPE string,
              multi_pdf         TYPE string,
              round             TYPE string,
              value             TYPE string,
              pdf_xstring       TYPE xstring,
            END OF st3.


    TYPES : BEGIN OF st ,
              challannumber      TYPE string,
              transporter        TYPE string,
              transportername    TYPE string,
              vehiclenumber      TYPE string,
              lrnumber           TYPE string,
              lrdate             TYPE string,
              modeoftransport    TYPE string,
              modeoftransportdes TYPE string,
              challannote        TYPE string,
            END OF st .


    CLASS-DATA : wa_tab TYPE  ygate1   .
    CLASS-DATA : wa_json TYPE   st .


    CLASS-DATA : multi_pdf   TYPE string,
                 pdf_xstring TYPE xstring.

    CLASS-METHODS :
      read_posts
        IMPORTING VALUE(variable) TYPE char10

        RETURNING VALUE(result12) TYPE string
        RAISING   cx_static_check .
    INTERFACES if_http_service_extension .

    INTERFACES if_oo_adt_classrun .

  PROTECTED SECTION.
  PRIVATE SECTION.



ENDCLASS.



CLASS zcl_mm_va_sub_challan IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA(req) = request->get_form_fields(  ).

    challan      = VALUE #( req[ name = 'challannumber' ]-value OPTIONAL ) .
    fromchnumber = VALUE #( req[ name = 'challannumberfrom' ]-value OPTIONAL ) .
    tochnnum     = VALUE #( req[ name = 'challannumberto' ]-value OPTIONAL ) .
    fromto       = VALUE #( req[ name = 'From-To ' ]-value OPTIONAL ) .
    printtype    = VALUE #( req[ name = 'printtype' ]-value OPTIONAL ) .


    DATA(l_merger) = cl_rspo_pdf_merger=>create_instance( ).



    fromchnumber = |{  fromchnumber ALPHA = IN }|.
    tochnnum = |{  tochnnum ALPHA = IN }|.

    IF printtype = 'Multiple' .

      DATA : i_doc TYPE RANGE OF i_billingdocument-billingdocument .

      IF  challan IS NOT INITIAL .
        SPLIT challan  AT  ',' INTO TABLE DATA(it_st).
        LOOP AT it_st INTO  DATA(wa1).
          fromchnumber = wa1 .
          fromchnumber  = |{ fromchnumber ALPHA = IN }| .
          APPEND VALUE  #( sign = 'I' option = 'EQ' low = fromchnumber  ) TO i_doc  .

          CLEAR : wa1,fromchnumber .
        ENDLOOP.
      ENDIF .



    ENDIF.



    """"""""""""""""""
    LOOP AT i_doc INTO DATA(wa_doc) .

      DATA(pdf2) = me->read_posts( variable = wa_doc-low  ) .

      pdf_xstring = xco_cp=>string( pdf2 )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
      l_merger->add_document( pdf_xstring ).


    ENDLOOP.

    TRY .
        DATA(l_poczone_pdf) = l_merger->merge_documents( ).
      CATCH cx_rspo_pdf_merger INTO DATA(l_exception).
        " Add a useful error handling here
    ENDTRY.
    response->set_text( xco_cp=>xstring( l_poczone_pdf )->as_string( xco_cp_binary=>text_encoding->base64 )->value ) .
*

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main .
    DATA(pdf2) = me->read_posts( variable = '0090000055'  ) .
  ENDMETHOD.


  METHOD read_posts .


    DATA : get_url TYPE string .
    DATA : user TYPE string .
    DATA : pass TYPE string .

    DATA: lv_url TYPE string .
    lv_url   =  'https://' && cl_abap_context_info=>get_system_url(  ) . " https://my421262.s4hana.cloud.sap

    DATA(filter) = |?$filter=IN_SubcontrgDocNmbr%20eq%20%27{ variable }%27| .
    get_url = |{ lv_url }/sap/opu/odata/sap/YY1_I_SUBCONTRGDOCDETAPI_CDS/YY1_I_SUBCONTRGDOCDETAPI{ filter }| .

    user = 'ZMM_USER'.
    pass = 'jUnhLQ[xyqqXJHneghHJnHZGsEmjJJVt9YQipdfK'.



    TRY.
        DATA(client) = ztoken_authentication=>create_client( get_url ).
      CATCH cx_static_check.
    ENDTRY.

    DATA(req) = client->get_http_request(  ).
    req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).
    req->set_content_type( 'application/json' ).
    req->set_authorization_basic( i_username = user i_password = pass ).

    DATA: result911 TYPE string.
    TRY.
        result911 = client->execute( if_web_http_client=>get )->get_text( ).
      CATCH cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.
    TRY.
        client->close(  ) .
      CATCH cx_web_http_client_error.
    ENDTRY.




    xco_cp_json=>data->from_string( result911 )->write_to( REF #( it_data ) ).

    READ TABLE it_data INTO  DATA(wa1) INDEX 1 .

    DATA : it_result LIKE wa1-results .
    DATA : wa_result LIKE LINE OF wa1-results .

    LOOP AT wa1-results INTO DATA(wa2) WHERE goodsmovementtype = '541'.
      wa_result = wa2 .

      wa_result-activesupplier = |{ wa2-activesupplier ALPHA = IN }| .
      wa_result-material = |{ wa2-material ALPHA = IN }| .
      wa_result-in_subcontrgdocnmbr = |{ wa2-in_subcontrgdocnmbr ALPHA = IN }| .

      APPEND wa_result TO it_result .
      CLEAR wa_result.

    ENDLOOP.


    SELECT SINGLE FROM @it_result AS a
    LEFT JOIN  i_billingdocumentbasic AS b ON ( b~billingdocument = a~in_subcontrgdocnmbr )
    LEFT JOIN i_supplier AS c ON ( c~supplier = a~activesupplier )
    LEFT JOIN i_address_2 WITH PRIVILEGED ACCESS AS d ON ( d~addressid = c~addressid )
    LEFT JOIN i_regiontext AS f ON ( f~region = d~region AND f~language = 'E' AND f~country = 'IN' )
    LEFT JOIN i_user WITH PRIVILEGED ACCESS AS g ON ( g~userid = b~createdbyuser )
    LEFT JOIN i_product WITH PRIVILEGED ACCESS AS p2 ON ( p2~product = a~material )


    LEFT JOIN i_materialdocumentitem_2 AS c1 ON ( c1~materialdocument = a~materialdocument AND c1~materialdocumentitem = a~materialdocumentitem
                                               AND c1~materialdocumentyear = a~materialdocumentyear AND c1~companycode = a~purgorgcompanycode )






*    LEFT JOIN I_PurchaseOrderItemAPI01 WITH PRIVILEGED ACCESS AS a1 ON ( a1~Material = a~material )
    LEFT JOIN i_purchaseorderapi01 WITH PRIVILEGED ACCESS AS a2 ON ( a2~purchaseorder = c1~purchaseorder     )
    LEFT  JOIN i_customfieldcodelisttext AS tx1 ON  ( tx1~code = a2~yy1_processtype3_pdh AND tx1~language = 'E'
 AND tx1~customfieldid = 'YY1_PROCESSTYPE3'   AND   a2~purchaseordertype = 'ZSUB'  )

     FIELDS
     a~purgorgcompanycode AS ccode ,
     a~materialdocument ,
     a~materialdocumentyear ,

     a~in_subcontrgdocnmbr ,
     a~plant ,
     a~activesupplier ,
     p2~producttype ,

     a~material ,
*     a1~PurchaseOrder ,
     a2~purchaseorder  AS purchaseorder2,
      a2~purchaseordertype ,
     tx1~description ,



     b~createdbyuser ,
     b~billingdocumentdate ,
     c1~SalesOrder ,
     g~userdescription ,
     c~suppliername ,
     c~supplier,
     c~taxnumber3 ,
     c~supplierfullname ,
     d~streetprefixname1 AS sp1 ,
     d~streetprefixname2 AS sp2 ,
     d~streetsuffixname1 AS ss1 ,
     d~streetsuffixname2 AS ss2 ,
     d~addressid ,
     d~cityname ,
     d~region ,
     f~regionname ,
     d~postalcode



      WHERE a~in_subcontrgdocnmbr =  @variable
    INTO  @DATA(hed_data) .


    SELECT FROM @it_result AS a
    LEFT JOIN i_productdescription_2 AS e ON ( e~product = a~material AND e~language = 'E' )
    LEFT JOIN i_productplantbasic AS b ON ( b~product = a~material AND b~plant = a~plant )
    LEFT JOIN i_materialdocumentitem_2 AS c ON ( c~materialdocument = a~materialdocument AND c~materialdocumentitem = a~materialdocumentitem
                                               AND c~materialdocumentyear = a~materialdocumentyear AND c~companycode = a~purgorgcompanycode )



    FIELDS
    a~material ,
    a~materialdocumentitem ,
    e~productdescription  ,
    a~quantityinbaseunit ,
    a~baseunit ,
    b~consumptiontaxctrlcode AS hsn ,
    c~issgorrcvgbatch AS  batch ,
    c~purchaseorder ,
    c~purchaseorderitem ,
    c~SalesOrder

    INTO TABLE @DATA(it_item) .


    SELECT FROM i_purchaseorderitemapi01 AS a

    FIELDS
    a~purchaseorder,
    a~purchaseorderitem,
    a~purchaseorderitemtext,
    a~taxcode,
    a~grossamount ,
    a~netamount ,
    a~netpriceamount

   FOR ALL ENTRIES IN @it_item
   WHERE a~purchaseorder = @it_item-purchaseorder
     AND a~purchaseorderitem = @it_item-purchaseorderitem
     INTO TABLE @DATA(it_po) .




    SELECT
     FROM i_billingdocumentitemprcgelmnt AS a

    FIELDS
     a~conditionamount  AS conditionamount ,
     a~conditionbasevalue  AS conditionbasevalue ,
    a~conditiontype ,
    a~taxcode ,
    a~conditionratevalue

    WHERE a~billingdocument = @variable
    AND a~conditioninactivereason <> 'X'
    AND a~conditioninactivereason <> 'M'
    AND a~conditioninactivereason <> 'T'
    AND a~conditioninactivereason <> 'K'
    AND a~conditioninactivereason <> 'Y'
    INTO TABLE @DATA(it_price).




    SORT it_item BY materialdocumentitem .


    DATA : add1 TYPE string,
           add2 TYPE string,
           add3 TYPE string,
           add4 TYPE string,
           add5 TYPE string,
           gst  TYPE string,
           cin  TYPE string,
           pan  TYPE string.

    DATA : jocg_a  TYPE zdec16,
           josg_a  TYPE zdec16,
           joig_a  TYPE zdec16,
           pcip_a  TYPE zdec16,
           taxable TYPE zdec16,
           zrate   TYPE zdec16.





    IF hed_data-plant = '1100'.
      cin  = 'U18202DL2014PTC267771' .
      pan = 'AACCL6901C' .
      gst =  '09AACCL6901C1ZT ' .

      add1 = 'R.S. PRINTFAB PRIVATE LIMITED' .
      add2 = 'C-1,C-2,C-6,C-8,C-11 Site C, Surajpur Industrial Area,Surajpur Dadri Road,'.
      add3 = 'Greater Noida, Gautambuddha Nagar, Uttar Pradesh,201306 '.


    ELSEIF hed_data-plant = '1200'.

      add1 = 'R.S. PRINTFAB PRIVATE LIMITED' .
      add2 = 'Shop No. 612, Raghuvir Cellium / Shop No. G 24 & G 25, Ground Floor,'.
      add3 = 'Raghuvir Platinum, Saroli Road, Surat, Gujarat, 395010'.
      cin = 'U18202DL2014PTC267771'.
      pan = 'AACCL6901C' .
      gst ='24AACCL6901C1Z1' .

    ENDIF.

    READ TABLE it_item INTO DATA(wa_item) WHERE purchaseorder IS NOT INITIAL .



    data allsono TYPE string .


      DATA(it_SO) = it_item .


    SORT it_SO BY SalesOrder     .
  DELETE ADJACENT DUPLICATES FROM it_SO COMPARING SalesOrder   .

    LOOP AT it_SO INTO DATA(wa12).
      IF allsono IS INITIAL .
        allsono = |{ wa12-SalesOrder ALPHA = OUT }| .
      ELSE.
        allsono = |{ allsono ALPHA = OUT  }, { wa12-SalesOrder ALPHA = OUT  }| .   "+8(2)
      ENDIF.
    ENDLOOP.





    DATA(lv_xml) =
  |<form1>| &&
  |   <Subform1>| &&
  |      <head>| &&
  |         <CIN>{ cin }</CIN>| &&
  |         <GST>{ gst }</GST>| &&
  |         <PAN>{ pan }</PAN>| &&
  |      </head>| &&
  |      <add>| &&
  |         <address1>{ add1 }</address1>| &&
  |         <address2>{ add2 }</address2>| &&
  |         <address3>{ add3 }</address3>| &&
  |         <address4>{ add4 }</address4>| &&
  |      </add>| &&
  |   </Subform1>| &&
  |   <out/>| &&
  |   <to>| &&
  |      <TO12>| &&
  |         <TO1>| &&
  |            <ADD1>{ hed_data-suppliername }({ hed_data-supplier })</ADD1>| &&
  |            <ADD2>{ hed_data-sp1 }, { hed_data-sp2 }, { hed_data-ss1 },  { hed_data-ss2 }</ADD2>| &&
  |            <ADD3>{ hed_data-cityname }, { hed_data-regionname },{ hed_data-postalcode }</ADD3>| &&
  |            <GSTIN>{ hed_data-taxnumber3 }</GSTIN>| &&
  |            <PHNO></PHNO>| &&
  |         </TO1>| &&
  |         <TO2>| &&
  |            <OrderNo>{ wa_item-purchaseorder }</OrderNo>| &&
  |            <SDVNo>{ hed_data-in_subcontrgdocnmbr ALPHA = OUT }</SDVNo>| &&
  |            <SDVDate>{ hed_data-billingdocumentdate }</SDVDate>| &&
  |            <Saleorder>{ allsono }</Saleorder>| &&
*  |            <OrderBy>{ hed_data-userdescription  }</OrderBy>| &&
  |            <PROCESSTYPE>{ hed_data-description  }</PROCESSTYPE>| &&
  |            <Ref_PersonName></Ref_PersonName>| &&
  |         </TO2>| &&
  |      </TO12>| &&
*  |      <TOT3>| &&
*  |         <TranspoterName></TranspoterName>| &&
*  |         <VehicleNo></VehicleNo>| &&
*  |         <LRNo></LRNo>| &&
*  |         <LRDate></LRDate>| &&
*  |         <FreightDescription></FreightDescription>| &&
*  |         <modeoftransport></modeoftransport>| &&
*  |         <E-WayBillNo></E-WayBillNo>| &&
*  |         <DriverName></DriverName>| &&
*  |         <ReceiverMob></ReceiverMob>| &&
*  |      </TOT3>| &&
  |   </to>| &&
   |   <CH>| &&
   |      <ChallanNote></ChallanNote>| &&
   |   </CH>| &&
  |   <Table1>| .

    DATA : srno TYPE i .
    LOOP AT it_item INTO wa_item .
      srno += 1 .


      lv_xml = lv_xml &&
     |      <Row2>| &&
     |         <SNO>{ srno }</SNO>| &&
     |         <MAT>{ wa_item-material ALPHA = OUT }</MAT>| &&
     |         <MATDES>{ wa_item-productdescription }</MATDES>| &&
     |         <UOM>{ wa_item-baseunit }</UOM>| &&
     |         <hsn>{ wa_item-hsn }</hsn>| &&
     |         <BATCH>{ wa_item-batch }</BATCH>| &&
     |         <QTY>{ wa_item-quantityinbaseunit }</QTY>| &&
     |      </Row2>| .

      CLEAR wa_item .
    ENDLOOP.


    lv_xml = lv_xml &&
   |</Table1>| &&
   | <Table2>| .

    IF hed_data-ProductType = 'ZGR2' .

      taxable  = REDUCE #( INIT y TYPE zdec16  FOR  wa_sum IN it_price
                      WHERE ( conditiontype = 'ZR01' ) NEXT y = y + wa_sum-conditionamount  ) .
    ELSE .
      taxable  = REDUCE #( INIT y TYPE zdec16  FOR  wa_sum IN it_price
                      WHERE ( conditiontype = 'PCIP' ) NEXT y = y + wa_sum-conditionamount  ) .
    ENDIF .

    zrate  = VALUE #( it_price[ conditiontype = 'JOIG'  ]-conditionratevalue OPTIONAL ) .
    IF zrate IS NOT INITIAL .
      joig_a  = taxable * zrate / 100 .

    ELSE .
      zrate  = VALUE #( it_price[ conditiontype = 'JOCG'  ]-conditionratevalue OPTIONAL ) .

      josg_a  = taxable * zrate / 100 .

      zrate = zrate * 2 .
    ENDIF.


    lv_xml = lv_xml &&
   | <Row1>| &&
   |  <Cell1>{ taxable }</Cell1>| &&
   |  <Cell2>{ zrate }</Cell2>| &&
   |  <Cell3>{ josg_a }</Cell3>| &&
   |  <Cell4>{ josg_a }</Cell4>| &&
   |  <Cell5>{ joig_a }</Cell5>| &&
   |  <Cell6>{ josg_a + josg_a + joig_a + taxable }</Cell6>| &&
   | </Row1>| .


    lv_xml = lv_xml &&
   |</Table2>| &&
  |</form1>| .


    CALL METHOD zadobe_print=>adobe(
      EXPORTING
        xml       = lv_xml
        form_name = 'JOB_WORK_CHALLAN'
      RECEIVING
        result    = result12 ).

  ENDMETHOD.
ENDCLASS.
