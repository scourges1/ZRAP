@AccessControl.authorizationCheck: #NOT_ALLOWED
@EndUserText.label: 'Open Items Aging (AR/AP)'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_QUERY ],
  modelingPattern: #ANALYTICAL_QUERY
}
/* Altersstrukturanalyse der offenen Posten (Debitoren und Kreditoren).
   Each aging column is a restricted measure on the AgingBucket
   characteristic of the cube. */
define transient view entity ZHK_C_OpenItemAgingQry
  provider contract analytical_query
  as projection on ZHK_I_OpenItemCube
{
  // Rows
  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  FinancialAccountType,

  @AnalyticsDetails.query: { axis: #ROWS, totals: #SHOW }
  @UI.textArrangement: #TEXT_FIRST
  BusinessPartner,

  // Free characteristics for drill-down
  @AnalyticsDetails.query.axis: #FREE
  CompanyCode,

  @AnalyticsDetails.query.axis: #FREE
  GLAccount,

  @AnalyticsDetails.query.axis: #FREE
  AgingBucket,

  // Measures
  virtual CurrencyTotal : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyTotal'
  @EndUserText.label: 'Total Open'
  curr_to_decfloat_amount( OpenAmount )                                                        as TotalOpenAmount,

  virtual CurrencyNotDue : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyNotDue'
  @EndUserText.label: 'Not Due'
  case when AgingBucket = '0' then curr_to_decfloat_amount( OpenAmount ) else null end           as NotDueAmount,

  virtual Currency1To30 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency1To30'
  @EndUserText.label: '1-30 Days'
  case when AgingBucket = '1' then curr_to_decfloat_amount( OpenAmount ) else null end           as Overdue1To30Amount,

  virtual Currency31To60 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency31To60'
  @EndUserText.label: '31-60 Days'
  case when AgingBucket = '2' then curr_to_decfloat_amount( OpenAmount ) else null end           as Overdue31To60Amount,

  virtual Currency61To90 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'Currency61To90'
  @EndUserText.label: '61-90 Days'
  case when AgingBucket = '3' then curr_to_decfloat_amount( OpenAmount ) else null end           as Overdue61To90Amount,

  virtual CurrencyOver90 : abap.cuky,
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.amount.currencyCode: 'CurrencyOver90'
  @EndUserText.label: '> 90 Days'
  case when AgingBucket = '4' then curr_to_decfloat_amount( OpenAmount ) else null end           as OverdueOver90Amount,

  virtual CurrencyOverdue : abap.cuky,
  @Consumption.hidden: true
  @Semantics.amount.currencyCode: 'CurrencyOverdue'
  @EndUserText.label: 'Overdue Total'
  case when AgingBucket <> '0' then curr_to_decfloat_amount( OpenAmount ) else null end          as OverdueAmount,

  abap.unit'%'                                                                                 as PercentUnit,
  @Aggregation.default: #FORMULA
  @AnalyticsDetails.query.axis: #COLUMNS
  @Semantics.quantity.unitOfMeasure: 'PercentUnit'
  @EndUserText.label: 'Overdue Share'
  ratio_of( portion => $projection.OverdueAmount, total => $projection.TotalOpenAmount ) * 100 as OverdueSharePercent,

  @AnalyticsDetails.query.axis: #COLUMNS
  NumberOfOpenItems
}
