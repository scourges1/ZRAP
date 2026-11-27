"! Accounting consistency checks for the generated demo data
CLASS ltc_demo_data DEFINITION FINAL FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    CONSTANTS c_key_date TYPE d VALUE '20261127'.

    DATA mo_cut   TYPE REF TO zcl_hk_fi_demo_data.
    DATA mt_items TYPE zcl_hk_fi_demo_data=>tt_journal_items.

    METHODS setup.
    METHODS every_document_balances     FOR TESTING.
    METHODS debit_credit_matches_sign   FOR TESTING.
    METHODS open_items_have_due_date    FOR TESTING.
    METHODS paid_invoices_are_cleared   FOR TESTING.
    METHODS plan_covers_twelve_periods  FOR TESTING.
    METHODS no_postings_in_future       FOR TESTING.
ENDCLASS.


CLASS ltc_demo_data IMPLEMENTATION.

  METHOD setup.
    mo_cut   = NEW #( iv_key_date = c_key_date ).
    mt_items = mo_cut->get_journal_items( ).
  ENDMETHOD.


  METHOD every_document_balances.
    " Soll = Haben: the sum of all items of one document must be zero
    LOOP AT mt_items INTO DATA(ls_item)
         GROUP BY ( year = ls_item-fiscal_year doc = ls_item-accounting_doc )
         INTO DATA(ls_document).
      DATA(lv_balance) = REDUCE zhk_jrnl_item-amount(
                           INIT sum = CONV zhk_jrnl_item-amount( 0 )
                           FOR ls_member IN GROUP ls_document
                           NEXT sum = sum + ls_member-amount ).
      cl_abap_unit_assert=>assert_equals(
        act = lv_balance
        exp = 0
        msg = |Document { ls_document-doc } is not balanced| ).
    ENDLOOP.
  ENDMETHOD.


  METHOD debit_credit_matches_sign.
    LOOP AT mt_items INTO DATA(ls_item).
      DATA(lv_expected) = COND zhk_jrnl_item-debit_credit( WHEN ls_item-amount >= 0 THEN 'S' ELSE 'H' ).
      cl_abap_unit_assert=>assert_equals(
        act = ls_item-debit_credit
        exp = lv_expected
        msg = |Wrong debit/credit code in { ls_item-accounting_doc }/{ ls_item-doc_item }| ).
    ENDLOOP.
  ENDMETHOD.


  METHOD open_items_have_due_date.
    LOOP AT mt_items INTO DATA(ls_item)
         WHERE account_type = zcl_hk_fi_demo_data=>c_account_type-customer
            OR account_type = zcl_hk_fi_demo_data=>c_account_type-supplier.
      cl_abap_unit_assert=>assert_not_initial(
        act = ls_item-net_due_date
        msg = |Customer/supplier item { ls_item-accounting_doc } has no due date| ).
    ENDLOOP.
  ENDMETHOD.


  METHOD paid_invoices_are_cleared.
    " Each cleared item must point to a clearing document that is cleared, too
    DATA(lv_cleared) = 0.
    LOOP AT mt_items INTO DATA(ls_item) WHERE clearing_date IS NOT INITIAL.
      lv_cleared += 1.
      cl_abap_unit_assert=>assert_not_initial( ls_item-clearing_doc ).
      cl_abap_unit_assert=>assert_true(
        xsdbool( line_exists( mt_items[ accounting_doc = ls_item-clearing_doc
                                        clearing_doc   = ls_item-clearing_doc ] ) ) ).
    ENDLOOP.
    " 3 paid invoices -> 3 invoice items + 3 payment items
    cl_abap_unit_assert=>assert_equals( act = lv_cleared exp = 6 ).
  ENDMETHOD.


  METHOD plan_covers_twelve_periods.
    DATA(lt_plan) = mo_cut->get_plan_values( ).
    LOOP AT lt_plan INTO DATA(ls_plan)
         GROUP BY ( cc = ls_plan-cost_center gl = ls_plan-gl_account )
         INTO DATA(ls_group).
      DATA(lv_periods) = REDUCE i( INIT n = 0 FOR m IN GROUP ls_group NEXT n = n + 1 ).
      cl_abap_unit_assert=>assert_equals(
        act = lv_periods
        exp = 12
        msg = |Plan for { ls_group-cc }/{ ls_group-gl } is incomplete| ).
    ENDLOOP.
  ENDMETHOD.


  METHOD no_postings_in_future.
    LOOP AT mt_items INTO DATA(ls_item).
      cl_abap_unit_assert=>assert_true(
        act = xsdbool( ls_item-posting_date <= c_key_date )
        msg = |Document { ls_item-accounting_doc } is posted after the key date| ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
