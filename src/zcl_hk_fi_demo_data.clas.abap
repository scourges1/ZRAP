"! <p class="shorttext synchronized">FI demo data: AR/AP open items and cost center plan/actual</p>
"! Run with F9 (ABAP Application Console) in ADT.
"! Deletes and re-creates all demo data. Due dates and periods are relative
"! to today, so the aging analysis always shows all buckets.
CLASS zcl_hk_fi_demo_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    TYPES tt_company_codes TYPE STANDARD TABLE OF zhk_compcode WITH EMPTY KEY.
    TYPES tt_gl_accounts   TYPE STANDARD TABLE OF zhk_glaccount WITH EMPTY KEY.
    TYPES tt_partners      TYPE STANDARD TABLE OF zhk_partner WITH EMPTY KEY.
    TYPES tt_cost_centers  TYPE STANDARD TABLE OF zhk_costcenter WITH EMPTY KEY.
    TYPES tt_journal_items TYPE STANDARD TABLE OF zhk_jrnl_item WITH EMPTY KEY.
    TYPES tt_plan_values   TYPE STANDARD TABLE OF zhk_cc_plan WITH EMPTY KEY.

    CONSTANTS c_company_code TYPE zhk_jrnl_item-company_code VALUE '1000'.
    CONSTANTS c_currency     TYPE zhk_jrnl_item-currency VALUE 'EUR'.

    CONSTANTS:
      BEGIN OF c_gl,
        receivables TYPE zhk_jrnl_item-gl_account VALUE '0000140000',
        payables    TYPE zhk_jrnl_item-gl_account VALUE '0000160000',
        bank        TYPE zhk_jrnl_item-gl_account VALUE '0000180000',
        office      TYPE zhk_jrnl_item-gl_account VALUE '0000610000',
        rent        TYPE zhk_jrnl_item-gl_account VALUE '0000620000',
        travel      TYPE zhk_jrnl_item-gl_account VALUE '0000630000',
        it_services TYPE zhk_jrnl_item-gl_account VALUE '0000640000',
        revenue     TYPE zhk_jrnl_item-gl_account VALUE '0000800000',
      END OF c_gl.

    CONSTANTS:
      BEGIN OF c_account_type,
        customer TYPE zhk_jrnl_item-account_type VALUE 'D',
        supplier TYPE zhk_jrnl_item-account_type VALUE 'K',
        gl       TYPE zhk_jrnl_item-account_type VALUE 'S',
      END OF c_account_type.

    "! @parameter iv_key_date | Reference date ("today"); defaults to the system date
    METHODS constructor
      IMPORTING iv_key_date TYPE d OPTIONAL.

    METHODS get_company_codes RETURNING VALUE(rt_result) TYPE tt_company_codes.
    METHODS get_gl_accounts   RETURNING VALUE(rt_result) TYPE tt_gl_accounts.
    METHODS get_partners      RETURNING VALUE(rt_result) TYPE tt_partners.
    METHODS get_cost_centers  RETURNING VALUE(rt_result) TYPE tt_cost_centers.
    METHODS get_journal_items RETURNING VALUE(rt_result) TYPE tt_journal_items.
    METHODS get_plan_values   RETURNING VALUE(rt_result) TYPE tt_plan_values.

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES:
      BEGIN OF ty_line,
        gl_account   TYPE zhk_jrnl_item-gl_account,
        account_type TYPE zhk_jrnl_item-account_type,
        customer     TYPE zhk_jrnl_item-customer,
        supplier     TYPE zhk_jrnl_item-supplier,
        cost_center  TYPE zhk_jrnl_item-cost_center,
        amount       TYPE zhk_jrnl_item-amount,
        net_due_date TYPE zhk_jrnl_item-net_due_date,
      END OF ty_line,
      tt_lines TYPE STANDARD TABLE OF ty_line WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_invoice,
        partner     TYPE zhk_jrnl_item-customer,
        amount      TYPE zhk_jrnl_item-amount,
        due_in_days TYPE i,
        paid        TYPE abap_bool,
        gl_account  TYPE zhk_jrnl_item-gl_account,
        cost_center TYPE zhk_jrnl_item-cost_center,
      END OF ty_invoice,
      tt_invoices TYPE STANDARD TABLE OF ty_invoice WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_cost_base,
        cost_center TYPE zhk_jrnl_item-cost_center,
        gl_account  TYPE zhk_jrnl_item-gl_account,
        amount      TYPE zhk_jrnl_item-amount,
      END OF ty_cost_base,
      tt_cost_base TYPE STANDARD TABLE OF ty_cost_base WITH EMPTY KEY.

    DATA mv_key_date    TYPE d.
    DATA mv_doc_counter TYPE i.
    DATA mt_items       TYPE tt_journal_items.

    METHODS get_cost_base RETURNING VALUE(rt_result) TYPE tt_cost_base.

    METHODS add_customer_invoices.
    METHODS add_supplier_invoices.
    METHODS add_monthly_costs.

    "! Posts one balanced document and returns its document number
    METHODS add_document
      IMPORTING iv_posting_date  TYPE d
                it_lines         TYPE tt_lines
      RETURNING VALUE(rv_doc_no) TYPE zhk_jrnl_item-accounting_doc.

    "! Marks the open item of iv_doc_no and the payment document as cleared
    METHODS clear_items
      IMPORTING iv_invoice_doc   TYPE zhk_jrnl_item-accounting_doc
                iv_payment_doc   TYPE zhk_jrnl_item-accounting_doc
                iv_clearing_date TYPE d.

    METHODS first_day_of_period
      IMPORTING iv_period      TYPE i
      RETURNING VALUE(rv_date) TYPE d.
ENDCLASS.



CLASS zcl_hk_fi_demo_data IMPLEMENTATION.

  METHOD constructor.
    mv_key_date = COND #( WHEN iv_key_date IS INITIAL
                          THEN cl_abap_context_info=>get_system_date( )
                          ELSE iv_key_date ).
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(lt_company_codes) = get_company_codes( ).
    DATA(lt_gl_accounts)   = get_gl_accounts( ).
    DATA(lt_partners)      = get_partners( ).
    DATA(lt_cost_centers)  = get_cost_centers( ).
    DATA(lt_journal_items) = get_journal_items( ).
    DATA(lt_plan_values)   = get_plan_values( ).

    DELETE FROM zhk_compcode.                             "#EC CI_NOWHERE
    DELETE FROM zhk_glaccount.                            "#EC CI_NOWHERE
    DELETE FROM zhk_partner.                              "#EC CI_NOWHERE
    DELETE FROM zhk_costcenter.                           "#EC CI_NOWHERE
    DELETE FROM zhk_jrnl_item.                            "#EC CI_NOWHERE
    DELETE FROM zhk_cc_plan.                              "#EC CI_NOWHERE

    INSERT zhk_compcode   FROM TABLE @lt_company_codes.
    INSERT zhk_glaccount  FROM TABLE @lt_gl_accounts.
    INSERT zhk_partner    FROM TABLE @lt_partners.
    INSERT zhk_costcenter FROM TABLE @lt_cost_centers.
    INSERT zhk_jrnl_item  FROM TABLE @lt_journal_items.
    INSERT zhk_cc_plan    FROM TABLE @lt_plan_values.
    COMMIT WORK.

    out->write( |Demo data created (key date { mv_key_date DATE = ISO }):| ).
    out->write( |  { lines( lt_company_codes ) } company codes| ).
    out->write( |  { lines( lt_gl_accounts ) } G/L accounts| ).
    out->write( |  { lines( lt_partners ) } customers/suppliers| ).
    out->write( |  { lines( lt_cost_centers ) } cost centers| ).
    out->write( |  { lines( lt_journal_items ) } journal entry items| ).
    out->write( |  { lines( lt_plan_values ) } plan values| ).
  ENDMETHOD.


  METHOD get_company_codes.
    rt_result = VALUE #( ( company_code = c_company_code
                           company_name = 'ZRAP Demo GmbH'
                           country      = 'DE'
                           currency     = c_currency ) ).
  ENDMETHOD.


  METHOD get_gl_accounts.
    " Account class: A = asset, L = liability, E = expense, R = revenue
    rt_result = VALUE #(
      ( gl_account = c_gl-receivables gl_account_name = 'Trade Receivables (Forderungen LuL)'      account_class = 'A' )
      ( gl_account = c_gl-payables    gl_account_name = 'Trade Payables (Verbindlichkeiten LuL)'   account_class = 'L' )
      ( gl_account = c_gl-bank        gl_account_name = 'Bank'                                     account_class = 'A' )
      ( gl_account = c_gl-office      gl_account_name = 'Office Supplies (Buerobedarf)'            account_class = 'E' )
      ( gl_account = c_gl-rent        gl_account_name = 'Rent (Miete)'                             account_class = 'E' )
      ( gl_account = c_gl-travel      gl_account_name = 'Travel Expenses (Reisekosten)'            account_class = 'E' )
      ( gl_account = c_gl-it_services gl_account_name = 'IT Services (EDV-Dienstleistungen)'       account_class = 'E' )
      ( gl_account = c_gl-revenue     gl_account_name = 'Sales Revenue (Umsatzerloese)'            account_class = 'R' ) ).
  ENDMETHOD.


  METHOD get_partners.
    " Role: C = customer (Debitor), S = supplier (Kreditor)
    rt_result = VALUE #(
      ( partner = 'C001' partner_role = 'C' partner_name = 'Nordlicht Handel GmbH'      country = 'DE' city = 'Hamburg' )
      ( partner = 'C002' partner_role = 'C' partner_name = 'Alpen Logistik AG'          country = 'AT' city = 'Innsbruck' )
      ( partner = 'C003' partner_role = 'C' partner_name = 'Rheinwerk Maschinenbau KG'  country = 'DE' city = 'Duisburg' )
      ( partner = 'C004' partner_role = 'C' partner_name = 'Sonnenfeld Bio GmbH'        country = 'DE' city = 'Freiburg' )
      ( partner = 'C005' partner_role = 'C' partner_name = 'Hafen Digital GmbH'         country = 'DE' city = 'Bremen' )
      ( partner = 'S001' partner_role = 'S' partner_name = 'Buerobedarf Weber OHG'      country = 'DE' city = 'Koeln' )
      ( partner = 'S002' partner_role = 'S' partner_name = 'Immobilien Kranz GmbH'      country = 'DE' city = 'Frankfurt' )
      ( partner = 'S003' partner_role = 'S' partner_name = 'CloudOps Solutions GmbH'    country = 'DE' city = 'Berlin' )
      ( partner = 'S004' partner_role = 'S' partner_name = 'Reisebuero Sonnenschein'    country = 'DE' city = 'Muenchen' ) ).
  ENDMETHOD.


  METHOD get_cost_centers.
    " Category: A = administration, S = sales, P = production, I = IT
    rt_result = VALUE #(
      ( cost_center = 'CC1000' cost_center_name = 'Verwaltung'  responsible = 'A. Becker'  category = 'A' )
      ( cost_center = 'CC2000' cost_center_name = 'Vertrieb'    responsible = 'S. Yilmaz'  category = 'S' )
      ( cost_center = 'CC3000' cost_center_name = 'Produktion'  responsible = 'M. Schulz'  category = 'P' )
      ( cost_center = 'CC4000' cost_center_name = 'IT'          responsible = 'K. Weber'   category = 'I' ) ).
  ENDMETHOD.


  METHOD get_journal_items.
    CLEAR: mv_doc_counter, mt_items.
    add_customer_invoices( ).
    add_supplier_invoices( ).
    add_monthly_costs( ).
    rt_result = mt_items.
  ENDMETHOD.


  METHOD get_plan_values.
    DATA(lv_year) = CONV zhk_cc_plan-fiscal_year( mv_key_date(4) ).

    LOOP AT get_cost_base( ) INTO DATA(ls_base).
      DO 12 TIMES.
        APPEND VALUE #( company_code  = c_company_code
                        fiscal_year   = lv_year
                        fiscal_period = sy-index
                        cost_center   = ls_base-cost_center
                        gl_account    = ls_base-gl_account
                        plan_amount   = ls_base-amount
                        currency      = c_currency ) TO rt_result.
      ENDDO.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_cost_base.
    " Monthly plan per cost center and cost element
    rt_result = VALUE #(
      ( cost_center = 'CC1000' gl_account = c_gl-office      amount = '1200.00' )
      ( cost_center = 'CC1000' gl_account = c_gl-rent        amount = '4000.00' )
      ( cost_center = 'CC2000' gl_account = c_gl-travel      amount = '2500.00' )
      ( cost_center = 'CC2000' gl_account = c_gl-office      amount = '600.00' )
      ( cost_center = 'CC3000' gl_account = c_gl-rent        amount = '8000.00' )
      ( cost_center = 'CC3000' gl_account = c_gl-office      amount = '400.00' )
      ( cost_center = 'CC4000' gl_account = c_gl-it_services amount = '5500.00' )
      ( cost_center = 'CC4000' gl_account = c_gl-office      amount = '300.00' ) ).
  ENDMETHOD.


  METHOD add_customer_invoices.
    " due_in_days < 0 means the invoice is already overdue
    DATA(lt_invoices) = VALUE tt_invoices(
      ( partner = 'C001' amount = '12500.00' due_in_days = 20   paid = abap_false )
      ( partner = 'C001' amount = '8300.00'  due_in_days = -15  paid = abap_false )
      ( partner = 'C001' amount = '4100.00'  due_in_days = -40  paid = abap_true )
      ( partner = 'C002' amount = '23800.00' due_in_days = -70  paid = abap_false )
      ( partner = 'C002' amount = '5600.00'  due_in_days = 5    paid = abap_false )
      ( partner = 'C003' amount = '47600.00' due_in_days = -120 paid = abap_false )
      ( partner = 'C003' amount = '15400.00' due_in_days = -25  paid = abap_false )
      ( partner = 'C004' amount = '3200.00'  due_in_days = 0    paid = abap_false )
      ( partner = 'C004' amount = '9900.00'  due_in_days = -50  paid = abap_true )
      ( partner = 'C005' amount = '18700.00' due_in_days = -95  paid = abap_false )
      ( partner = 'C005' amount = '7300.00'  due_in_days = 45   paid = abap_false ) ).

    LOOP AT lt_invoices INTO DATA(ls_invoice).
      DATA(lv_due_date)     = CONV d( mv_key_date + ls_invoice-due_in_days ).
      " Payment terms: 30 days net. Invoices are never posted in the future.
      DATA(lv_posting_date) = CONV d( lv_due_date - 30 ).
      IF lv_posting_date > mv_key_date.
        lv_posting_date = mv_key_date.
      ENDIF.

      " Invoice: receivable (debit) against revenue (credit)
      DATA(lv_invoice_doc) = add_document(
        iv_posting_date = lv_posting_date
        it_lines        = VALUE #(
          ( gl_account   = c_gl-receivables
            account_type = c_account_type-customer
            customer     = ls_invoice-partner
            amount       = ls_invoice-amount
            net_due_date = lv_due_date )
          ( gl_account   = c_gl-revenue
            account_type = c_account_type-gl
            amount       = - ls_invoice-amount ) ) ).

      IF ls_invoice-paid = abap_true.
        " Incoming payment: bank (debit) against receivable (credit)
        DATA(lv_payment_date) = CONV d( lv_due_date - 2 ).
        DATA(lv_payment_doc) = add_document(
          iv_posting_date = lv_payment_date
          it_lines        = VALUE #(
            ( gl_account   = c_gl-bank
              account_type = c_account_type-gl
              amount       = ls_invoice-amount )
            ( gl_account   = c_gl-receivables
              account_type = c_account_type-customer
              customer     = ls_invoice-partner
              amount       = - ls_invoice-amount
              net_due_date = lv_payment_date ) ) ).

        clear_items( iv_invoice_doc   = lv_invoice_doc
                     iv_payment_doc   = lv_payment_doc
                     iv_clearing_date = lv_payment_date ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD add_supplier_invoices.
    DATA(lt_invoices) = VALUE tt_invoices(
      ( partner = 'S001' amount = '1450.00' due_in_days = 10   paid = abap_false gl_account = c_gl-office      cost_center = 'CC1000' )
      ( partner = 'S001' amount = '980.00'  due_in_days = -35  paid = abap_true  gl_account = c_gl-office      cost_center = 'CC1000' )
      ( partner = 'S002' amount = '8000.00' due_in_days = -5   paid = abap_false gl_account = c_gl-rent        cost_center = 'CC3000' )
      ( partner = 'S003' amount = '5500.00' due_in_days = 25   paid = abap_false gl_account = c_gl-it_services cost_center = 'CC4000' )
      ( partner = 'S003' amount = '6200.00' due_in_days = -65  paid = abap_false gl_account = c_gl-it_services cost_center = 'CC4000' )
      ( partner = 'S004' amount = '2350.00' due_in_days = -100 paid = abap_false gl_account = c_gl-travel      cost_center = 'CC2000' )
      ( partner = 'S004' amount = '1800.00' due_in_days = 3    paid = abap_false gl_account = c_gl-travel      cost_center = 'CC2000' ) ).

    LOOP AT lt_invoices INTO DATA(ls_invoice).
      DATA(lv_due_date)     = CONV d( mv_key_date + ls_invoice-due_in_days ).
      " Payment terms: 30 days net. Invoices are never posted in the future.
      DATA(lv_posting_date) = CONV d( lv_due_date - 30 ).
      IF lv_posting_date > mv_key_date.
        lv_posting_date = mv_key_date.
      ENDIF.

      " Invoice: expense on cost center (debit) against payable (credit)
      DATA(lv_invoice_doc) = add_document(
        iv_posting_date = lv_posting_date
        it_lines        = VALUE #(
          ( gl_account   = ls_invoice-gl_account
            account_type = c_account_type-gl
            cost_center  = ls_invoice-cost_center
            amount       = ls_invoice-amount )
          ( gl_account   = c_gl-payables
            account_type = c_account_type-supplier
            supplier     = ls_invoice-partner
            amount       = - ls_invoice-amount
            net_due_date = lv_due_date ) ) ).

      IF ls_invoice-paid = abap_true.
        " Outgoing payment: payable (debit) against bank (credit)
        DATA(lv_payment_date) = CONV d( lv_due_date - 2 ).
        DATA(lv_payment_doc) = add_document(
          iv_posting_date = lv_payment_date
          it_lines        = VALUE #(
            ( gl_account   = c_gl-payables
              account_type = c_account_type-supplier
              supplier     = ls_invoice-partner
              amount       = ls_invoice-amount
              net_due_date = lv_payment_date )
            ( gl_account   = c_gl-bank
              account_type = c_account_type-gl
              amount       = - ls_invoice-amount ) ) ).

        clear_items( iv_invoice_doc   = lv_invoice_doc
                     iv_payment_doc   = lv_payment_doc
                     iv_clearing_date = lv_payment_date ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD add_monthly_costs.
    " Direct G/L postings (expense against bank) for every elapsed period
    " of the current year. Actuals deviate from plan by -10% .. +15%.
    DATA(lv_current_period) = CONV i( mv_key_date+4(2) ).

    DATA(lt_cost_base) = get_cost_base( ).
    DO lv_current_period TIMES.
      DATA(lv_period) = sy-index.
      LOOP AT lt_cost_base INTO DATA(ls_base).
        DATA(lv_factor) = 90 + ( lv_period * 7 + sy-tabix * 3 ) MOD 26.
        DATA(lv_amount) = CONV zhk_jrnl_item-amount( ls_base-amount * lv_factor / 100 ).

        add_document(
          iv_posting_date = first_day_of_period( lv_period )
          it_lines        = VALUE #(
            ( gl_account   = ls_base-gl_account
              account_type = c_account_type-gl
              cost_center  = ls_base-cost_center
              amount       = lv_amount )
            ( gl_account   = c_gl-bank
              account_type = c_account_type-gl
              amount       = - lv_amount ) ) ).
      ENDLOOP.
    ENDDO.
  ENDMETHOD.


  METHOD add_document.
    mv_doc_counter += 1.
    rv_doc_no = |{ mv_doc_counter WIDTH = 10 ALIGN = RIGHT PAD = '0' }|.

    LOOP AT it_lines INTO DATA(ls_line).
      APPEND VALUE #( company_code   = c_company_code
                      fiscal_year    = iv_posting_date(4)
                      accounting_doc = rv_doc_no
                      doc_item       = sy-tabix
                      posting_date   = iv_posting_date
                      fiscal_period  = iv_posting_date+4(2)
                      gl_account     = ls_line-gl_account
                      account_type   = ls_line-account_type
                      customer       = ls_line-customer
                      supplier       = ls_line-supplier
                      cost_center    = ls_line-cost_center
                      debit_credit   = COND #( WHEN ls_line-amount >= 0 THEN 'S' ELSE 'H' )
                      amount         = ls_line-amount
                      currency       = c_currency
                      net_due_date   = ls_line-net_due_date ) TO mt_items.
    ENDLOOP.
  ENDMETHOD.


  METHOD clear_items.
    LOOP AT mt_items ASSIGNING FIELD-SYMBOL(<ls_item>)
         WHERE ( accounting_doc = iv_invoice_doc OR accounting_doc = iv_payment_doc )
           AND ( account_type = c_account_type-customer OR account_type = c_account_type-supplier ).
      <ls_item>-clearing_date = iv_clearing_date.
      <ls_item>-clearing_doc  = iv_payment_doc.
    ENDLOOP.
  ENDMETHOD.


  METHOD first_day_of_period.
    rv_date = |{ mv_key_date(4) }{ iv_period WIDTH = 2 ALIGN = RIGHT PAD = '0' }01|.
  ENDMETHOD.

ENDCLASS.
