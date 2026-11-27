"! @testing ZHK_I_OPENITEMCUBE
"! Unit tests for the open item cube with the CDS Test Double Framework.
"! The framework replaces the database table ZHK_JRNL_ITEM with a test double,
"! so the tests run on their own data and never touch real postings.
CLASS ztc_hk_open_item_cube DEFINITION
  PUBLIC
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PUBLIC SECTION.
  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES tt_items TYPE STANDARD TABLE OF zhk_jrnl_item WITH EMPTY KEY.

    CLASS-DATA go_environment TYPE REF TO if_cds_test_environment.
    DATA mv_today TYPE d.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS cleared_items_are_excluded  FOR TESTING RAISING cx_static_check.
    METHODS gl_items_are_excluded       FOR TESTING RAISING cx_static_check.
    METHODS aging_bucket_boundaries     FOR TESTING RAISING cx_static_check.
    METHODS partner_from_account_type   FOR TESTING RAISING cx_static_check.

    "! Builds one customer (D) or supplier (K) item
    METHODS item
      IMPORTING iv_doc         TYPE zhk_jrnl_item-accounting_doc
                iv_type        TYPE zhk_jrnl_item-account_type DEFAULT 'D'
                iv_due_in_days TYPE i DEFAULT 0
                iv_cleared     TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rs_item) TYPE zhk_jrnl_item.

    METHODS aging_bucket_of
      IMPORTING iv_doc           TYPE zhk_jrnl_item-accounting_doc
      RETURNING VALUE(rv_bucket) TYPE string.
ENDCLASS.



CLASS ztc_hk_open_item_cube IMPLEMENTATION.

  METHOD class_setup.
    go_environment = cl_cds_test_environment=>create(
                       i_for_entity               = 'ZHK_I_OPENITEMCUBE'
                       i_select_base_dependencies = abap_true ).
  ENDMETHOD.


  METHOD class_teardown.
    go_environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    go_environment->clear_doubles( ).
    mv_today = cl_abap_context_info=>get_system_date( ).
  ENDMETHOD.


  METHOD item.
    rs_item = VALUE #( company_code   = '1000'
                       fiscal_year    = mv_today(4)
                       accounting_doc = iv_doc
                       doc_item       = 1
                       account_type   = iv_type
                       customer       = COND #( WHEN iv_type = 'D' THEN 'C001' )
                       supplier       = COND #( WHEN iv_type = 'K' THEN 'S001' )
                       gl_account     = COND #( WHEN iv_type = 'K' THEN '0000160000' ELSE '0000140000' )
                       amount         = COND #( WHEN iv_type = 'K' THEN '-100.00' ELSE '100.00' )
                       currency       = 'EUR'
                       net_due_date   = mv_today + iv_due_in_days ).
    IF iv_cleared = abap_true.
      rs_item-clearing_date = mv_today.
      rs_item-clearing_doc  = '9999999999'.
    ENDIF.
  ENDMETHOD.


  METHOD aging_bucket_of.
    SELECT SINGLE AgingBucket
      FROM zhk_i_openitemcube
      WHERE AccountingDocument = @iv_doc
      INTO @rv_bucket.
    cl_abap_unit_assert=>assert_subrc( msg = |Document { iv_doc } not found in cube| ).
  ENDMETHOD.


  METHOD cleared_items_are_excluded.
    DATA(lt_items) = VALUE tt_items( ( item( iv_doc = '0000000001' ) )
                                     ( item( iv_doc = '0000000002' iv_cleared = abap_true ) ) ).
    go_environment->insert_test_data( lt_items ).

    SELECT AccountingDocument FROM zhk_i_openitemcube INTO TABLE @DATA(lt_result).

    cl_abap_unit_assert=>assert_equals( act = lines( lt_result ) exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 1 ]-AccountingDocument exp = '0000000001' ).
  ENDMETHOD.


  METHOD gl_items_are_excluded.
    " Revenue or bank lines (account type S) are never open items
    DATA(ls_gl_item) = item( iv_doc = '0000000003' ).
    ls_gl_item-account_type = 'S'.
    ls_gl_item-customer     = ''.
    ls_gl_item-gl_account   = '0000800000'.
    DATA(lt_items) = VALUE tt_items( ( ls_gl_item ) ).
    go_environment->insert_test_data( lt_items ).

    SELECT COUNT(*) FROM zhk_i_openitemcube INTO @DATA(lv_count).

    cl_abap_unit_assert=>assert_equals( act = lv_count exp = 0 ).
  ENDMETHOD.


  METHOD aging_bucket_boundaries.
    " Days overdue = today - net due date
    DATA(lt_items) = VALUE tt_items(
      ( item( iv_doc = '0000000010' iv_due_in_days = 5 ) )      " not due yet
      ( item( iv_doc = '0000000011' iv_due_in_days = 0 ) )      " due today
      ( item( iv_doc = '0000000012' iv_due_in_days = -1 ) )     " 1 day
      ( item( iv_doc = '0000000013' iv_due_in_days = -30 ) )    " 30 days
      ( item( iv_doc = '0000000014' iv_due_in_days = -31 ) )    " 31 days
      ( item( iv_doc = '0000000015' iv_due_in_days = -60 ) )
      ( item( iv_doc = '0000000016' iv_due_in_days = -61 ) )
      ( item( iv_doc = '0000000017' iv_due_in_days = -90 ) )
      ( item( iv_doc = '0000000018' iv_due_in_days = -91 ) ) ).
    go_environment->insert_test_data( lt_items ).

    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000010' ) exp = '0' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000011' ) exp = '0' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000012' ) exp = '1' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000013' ) exp = '1' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000014' ) exp = '2' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000015' ) exp = '2' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000016' ) exp = '3' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000017' ) exp = '3' ).
    cl_abap_unit_assert=>assert_equals( act = aging_bucket_of( '0000000018' ) exp = '4' ).
  ENDMETHOD.


  METHOD partner_from_account_type.
    DATA(lt_items) = VALUE tt_items( ( item( iv_doc = '0000000020' iv_type = 'D' ) )
                                     ( item( iv_doc = '0000000021' iv_type = 'K' ) ) ).
    go_environment->insert_test_data( lt_items ).

    SELECT AccountingDocument, BusinessPartner
      FROM zhk_i_openitemcube
      ORDER BY AccountingDocument
      INTO TABLE @DATA(lt_result).

    cl_abap_unit_assert=>assert_equals( act = lt_result[ 1 ]-BusinessPartner exp = 'C001' ).
    cl_abap_unit_assert=>assert_equals( act = lt_result[ 2 ]-BusinessPartner exp = 'S001' ).
  ENDMETHOD.

ENDCLASS.
