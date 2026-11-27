@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Company Code'
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'CompanyCode'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_DIMENSION, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_DIMENSION
}
define view entity ZHK_I_CompanyCode
  as select from zhk_compcode
{
      @ObjectModel.text.element: [ 'CompanyCodeName' ]
      @EndUserText.label: 'Company Code'
  key company_code as CompanyCode,

      @Semantics.text: true
      @EndUserText.label: 'Company Name'
      company_name as CompanyCodeName,

      @EndUserText.label: 'Country'
      country      as Country,

      @EndUserText.label: 'Company Code Currency'
      currency     as CompanyCodeCurrency
}
