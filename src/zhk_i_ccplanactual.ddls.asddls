@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cost Center Plan and Actual Amounts'
/* Brings actual postings (from the journal) and plan values onto one
   granularity: company code / year / period / cost center / G/L account.
   PlanActualCategory: ACT = actual (Ist), PLN = plan */
define view entity ZHK_I_CCPlanActual
  as select from zhk_jrnl_item
{
  key 'ACT'         as PlanActualCategory,
  key company_code  as CompanyCode,
  key fiscal_year   as FiscalYear,
  key fiscal_period as FiscalPeriod,
  key cost_center   as CostCenter,
  key gl_account    as GLAccount,
      currency      as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      sum( amount ) as Amount
}
where
  cost_center is not initial
group by
  company_code,
  fiscal_year,
  fiscal_period,
  cost_center,
  gl_account,
  currency

union all

select from zhk_cc_plan
{
  key 'PLN'              as PlanActualCategory,
  key company_code       as CompanyCode,
  key fiscal_year        as FiscalYear,
  key fiscal_period      as FiscalPeriod,
  key cost_center        as CostCenter,
  key gl_account         as GLAccount,
      currency           as Currency,
      sum( plan_amount ) as Amount
}
group by
  company_code,
  fiscal_year,
  fiscal_period,
  cost_center,
  gl_account,
  currency
