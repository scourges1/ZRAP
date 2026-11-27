@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cost Center Plan/Actual'
@Analytics: {
  dataCategory: #CUBE,
  internalName: #LOCAL
}
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_CUBE
}
define view entity ZHK_I_CCPlanActualCube
  as select from ZHK_I_CCPlanActual

  association [1..1] to ZHK_I_CompanyCode as _CompanyCode on $projection.CompanyCode = _CompanyCode.CompanyCode
  association [0..1] to ZHK_I_CostCenter  as _CostCenter  on $projection.CostCenter = _CostCenter.CostCenter
  association [0..1] to ZHK_I_GLAccount   as _GLAccount   on $projection.GLAccount = _GLAccount.GLAccount
{
      @EndUserText.label: 'Plan/Actual Category'
  key PlanActualCategory,

      @ObjectModel.foreignKey.association: '_CompanyCode'
  key CompanyCode,

      @EndUserText.label: 'Fiscal Year'
  key FiscalYear,

      @EndUserText.label: 'Fiscal Period'
  key FiscalPeriod,

      @ObjectModel.foreignKey.association: '_CostCenter'
  key CostCenter,

      @ObjectModel.foreignKey.association: '_GLAccount'
  key GLAccount,

      Currency,

      @Semantics.amount.currencyCode: 'Currency'
      @Aggregation.default: #SUM
      @EndUserText.label: 'Amount'
      Amount,

      _CompanyCode,
      _CostCenter,
      _GLAccount
}
