@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Items AR/AP'
@Analytics: {
  dataCategory: #CUBE,
  internalName: #LOCAL
}
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_CUBE
}
/* Open (uncleared) customer and supplier items with an aging bucket
   relative to today (Stichtag = system date):
     0 = not yet due, 1 = 1-30 days, 2 = 31-60 days,
     3 = 61-90 days, 4 = more than 90 days overdue */
define view entity ZHK_I_OpenItemCube
  as select from ZHK_I_JournalEntryItem

  association [0..1] to ZHK_I_BusinessPartner as _BusinessPartner on $projection.BusinessPartner = _BusinessPartner.BusinessPartner
{
      @ObjectModel.foreignKey.association: '_CompanyCode'
  key CompanyCode,
  key FiscalYear,
  key AccountingDocument,
  key AccountingDocumentItem,

      @EndUserText.label: 'Account Type (D/K)'
      FinancialAccountType,

      @ObjectModel.foreignKey.association: '_BusinessPartner'
      @EndUserText.label: 'Customer / Supplier'
      case FinancialAccountType
        when 'D' then Customer
        else Supplier
      end                                                 as BusinessPartner,

      @ObjectModel.foreignKey.association: '_GLAccount'
      GLAccount,

      PostingDate,
      NetDueDate,

      @EndUserText.label: 'Days Overdue'
      dats_days_between( NetDueDate, $session.system_date ) as DaysOverdue,

      @EndUserText.label: 'Aging Bucket'
      case
        when dats_days_between( NetDueDate, $session.system_date ) <= 0  then '0'
        when dats_days_between( NetDueDate, $session.system_date ) <= 30 then '1'
        when dats_days_between( NetDueDate, $session.system_date ) <= 60 then '2'
        when dats_days_between( NetDueDate, $session.system_date ) <= 90 then '3'
        else '4'
      end                                                 as AgingBucket,

      CompanyCodeCurrency,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @Aggregation.default: #SUM
      @EndUserText.label: 'Open Amount'
      AmountInCompanyCodeCurrency                         as OpenAmount,

      @Aggregation.default: #SUM
      @EndUserText.label: 'Number of Open Items'
      abap.int8'1'                                        as NumberOfOpenItems,

      _CompanyCode,
      _GLAccount,
      _BusinessPartner
}
where
  (
       FinancialAccountType = 'D'
    or FinancialAccountType = 'K'
  )
  and  ClearingDate is initial
