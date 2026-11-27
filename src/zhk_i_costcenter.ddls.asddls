@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cost Center'
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'CostCenter'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_DIMENSION, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_DIMENSION
}
define view entity ZHK_I_CostCenter
  as select from zhk_costcenter
{
      @ObjectModel.text.element: [ 'CostCenterName' ]
      @EndUserText.label: 'Cost Center'
  key cost_center      as CostCenter,

      @Semantics.text: true
      @EndUserText.label: 'Cost Center Name'
      cost_center_name as CostCenterName,

      @EndUserText.label: 'Person Responsible'
      responsible      as PersonResponsible,

      // A = Administration, S = Sales, P = Production, I = IT
      @EndUserText.label: 'Cost Center Category'
      category         as CostCenterCategory
}
