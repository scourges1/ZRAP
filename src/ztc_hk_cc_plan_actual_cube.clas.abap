"! @testing ZHK_I_CCPLANACTUALCUBE
"! Unit tests for the cost center plan/actual cube (union of journal and plan).
CLASS ztc_hk_cc_plan_actual_cube DEFINITION
  PUBLIC
  FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PUBLIC SECTION.
  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES tt_items TYPE STANDARD TABLE OF zhk_jrnl_item WITH EMPTY KEY.
    TYPES tt_plan  TYPE STANDARD TABLE OF zhk_cc_plan WITH EMPTY KEY.

    CLASS-DATA go_environment TYPE REF TO if_cds_test_environment.

    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.

    METHODS actuals_summed_per_period   FOR TESTING RAISING cx_static_check.
    METHODS items_without_cc_ignored    FOR TESTING RAISING cx_static_check.
    METHODS plan_and_actual_side_by_side FOR TESTING RAISING cx_static_check.

    METHODS cost_item
      IMPORTING iv_doc         TYPE zhk_jrnl_item-accounting_doc
                iv_cost_center TYPE zhk_jrnl_item-cost_center DEFAULT 'CC1000'
                iv_amount      TYPE zhk_jrnl_item-amount
      RETURNING VALUE(rs_item) TYPE zhk_jrnl_item.

    METHODS amount_of
      IMPORTING iv_category      TYPE string
      RETURNING VALUE(rv_amount) TYPE zhk_jrnl_item-amount.
ENDCLASS.



CLASS ztc_hk_cc_plan_actual_cube IMPLEMENTATION.

  METHOD class_setup.
    go_environment = cl_cds_test_environment=>create(
                       i_for_entity               = 'ZHK_I_CCPLANACTUALCUBE'
                       i_select_base_dependencies = abap_true ).
  ENDMETHOD.


  METHOD class_teardown.
    go_environment->destroy( ).
  ENDMETHOD.


  METHOD setup.
    go_environment->clear_doubles( ).
  ENDMETHOD.


  METHOD cost_item.
    rs_item = VALUE #( company_code   = '1000'
                       fiscal_year    = '2026'
                       fiscal_period  = '003'
                       accounting_doc = iv_doc
                       doc_item       = 1
                       account_type   = 'S'
                       gl_account     = '0000610000'
                       cost_center    = iv_cost_center
                       amount         = iv_amount
                       currency       = 'EUR' ).
  ENDMETHOD.


  METHOD amount_of.
    SELECT SINGLE Amount
      FROM zhk_i_ccplanactualcube
      WHERE PlanActualCategory = @iv_category
        AND CostCenter         = 'CC1000'
        AND FiscalPeriod       = '003'
      INTO @rv_amount.
    cl_abap_unit_assert=>assert_subrc( msg = |No { iv_category } row found| ).
  ENDMETHOD.


  METHOD actuals_summed_per_period.
    " Two postings on the same cost center / account / period -> one row
    DATA(lt_items) = VALUE tt_items( ( cost_item( iv_doc = '0000000001' iv_amount = '700.00' ) )
                                     ( cost_item( iv_doc = '0000000002' iv_amount = '550.00' ) ) ).
    go_environment->insert_test_data( lt_items ).

    SELECT COUNT(*) FROM zhk_i_ccplanactualcube INTO @DATA(lv_rows).

    cl_abap_unit_assert=>assert_equals( act = lv_rows exp = 1 ).
    cl_abap_unit_assert=>assert_equals( act = amount_of( 'ACT' ) exp = '1250.00' ).
  ENDMETHOD.


  METHOD items_without_cc_ignored.
    " The bank line of a cost posting has no cost center and must not count as cost
    DATA(lt_items) = VALUE tt_items( ( cost_item( iv_doc = '0000000003' iv_amount = '400.00' ) )
                                     ( cost_item( iv_doc = '0000000003' iv_cost_center = '' iv_amount = '-400.00' ) ) ).
    lt_items[ 2 ]-doc_item   = 2.
    lt_items[ 2 ]-gl_account = '0000180000'.
    go_environment->insert_test_data( lt_items ).

    cl_abap_unit_assert=>assert_equals( act = amount_of( 'ACT' ) exp = '400.00' ).
  ENDMETHOD.


  METHOD plan_and_actual_side_by_side.
    DATA(lt_items) = VALUE tt_items( ( cost_item( iv_doc = '0000000004' iv_amount = '1320.00' ) ) ).
    DATA(lt_plan)  = VALUE tt_plan( ( company_code  = '1000'
                                      fiscal_year   = '2026'
                                      fiscal_period = '003'
                                      cost_center   = 'CC1000'
                                      gl_account    = '0000610000'
                                      plan_amount   = '1200.00'
                                      currency      = 'EUR' ) ).
    go_environment->insert_test_data( lt_items ).
    go_environment->insert_test_data( lt_plan ).

    cl_abap_unit_assert=>assert_equals( act = amount_of( 'ACT' ) exp = '1320.00' ).
    cl_abap_unit_assert=>assert_equals( act = amount_of( 'PLN' ) exp = '1200.00' ).
  ENDMETHOD.

ENDCLASS.
