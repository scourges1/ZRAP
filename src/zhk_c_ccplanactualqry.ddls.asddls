@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Cost Center Plan/Actual Comparison'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_QUERY ],
  modelingPattern: #ANALYTICAL_QUERY
}
/* Plan/Ist-Vergleich je Kostenstelle mit absoluter und relativer
   Abweichung. Actual and plan are restricted measures on
   PlanActualCategory; variance columns are formulas. */
define transient view entity ZHK_C_CCPlanActualQry
  provider contract analytical_query
  with parameters
    @EndUserText.label: 'Fiscal Year'
    P_FiscalYear : abap.numc(4)
  as projection on ZHK_I_CCPlanActualCube
{
  // Rows
  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  @UI.textArrangement: #TEXT_FIRST
  CostCenter,

  // Free characteristics for drill-down
  @AnalyticsDetails.query.axis: #FREE
  GLAccount,

  @AnalyticsDetails.query.axis: #FREE
  FiscalPeriod,

  @AnalyticsDetails.query.axis: #FREE
  CompanyCode,

  // Measures
  virtual CurrencyActual : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyActual'
  @EndUserText.label: 'Actual (Ist)'
  case when PlanActualCategory = 'ACT' then curr_to_decfloat_amount( Amount ) else null end as ActualAmount,

  virtual CurrencyPlan : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyPlan'
  @EndUserText.label: 'Plan'
  case when PlanActualCategory = 'PLN' then curr_to_decfloat_amount( Amount ) else null end as PlanAmount,

  virtual CurrencyVariance : abap.cuky,
  @Aggregation.default: #FORMULA
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyVariance'
  @EndUserText.label: 'Variance (Abweichung)'
  $projection.ActualAmount - $projection.PlanAmount                                         as VarianceAmount,

  abap.unit'%'                                                                              as PercentUnit,
  @Aggregation.default: #FORMULA
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.quantity.unitOfMeasure: 'PercentUnit'
  @EndUserText.label: 'Variance %'
  deviation_ratio( portion => $projection.ActualAmount,
                   total   => $projection.PlanAmount ) * 100                               as VariancePercent
}
where
  FiscalYear = $parameters.P_FiscalYear
