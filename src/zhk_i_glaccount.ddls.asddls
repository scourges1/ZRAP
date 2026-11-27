@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'G/L Account'
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'GLAccount'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_DIMENSION, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_DIMENSION
}
define view entity ZHK_I_GLAccount
  as select from zhk_glaccount
{
      @ObjectModel.text.element: [ 'GLAccountName' ]
      @EndUserText.label: 'G/L Account'
  key gl_account      as GLAccount,

      @Semantics.text: true
      @EndUserText.label: 'G/L Account Name'
      gl_account_name as GLAccountName,

      // A = Asset, L = Liability, E = Expense, R = Revenue
      @EndUserText.label: 'Account Class'
      account_class   as AccountClass
}
