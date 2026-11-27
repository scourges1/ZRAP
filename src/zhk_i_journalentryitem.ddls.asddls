@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Journal Entry Item'
@ObjectModel.usageType: {
  serviceQuality: #A,
  sizeCategory: #L,
  dataClass: #TRANSACTIONAL
}
/* Basic interface view on the ACDOCA-like journal entry table.
   Renames technical fields to semantic names and defines the
   associations that the analytical cubes reuse. */
define view entity ZHK_I_JournalEntryItem
  as select from zhk_jrnl_item

  association [1..1] to ZHK_I_CompanyCode     as _CompanyCode on $projection.CompanyCode = _CompanyCode.CompanyCode
  association [0..1] to ZHK_I_GLAccount       as _GLAccount   on $projection.GLAccount = _GLAccount.GLAccount
  association [0..1] to ZHK_I_BusinessPartner as _Customer    on $projection.Customer = _Customer.BusinessPartner
  association [0..1] to ZHK_I_BusinessPartner as _Supplier    on $projection.Supplier = _Supplier.BusinessPartner
  association [0..1] to ZHK_I_CostCenter      as _CostCenter  on $projection.CostCenter = _CostCenter.CostCenter
{
  key company_code   as CompanyCode,
  key fiscal_year    as FiscalYear,
  key accounting_doc as AccountingDocument,
  key doc_item       as AccountingDocumentItem,

      posting_date   as PostingDate,
      fiscal_period  as FiscalPeriod,
      gl_account     as GLAccount,

      // D = Customer (Debitor), K = Supplier (Kreditor), S = G/L account
      account_type   as FinancialAccountType,
      customer       as Customer,
      supplier       as Supplier,
      cost_center    as CostCenter,

      // S = Debit (Soll), H = Credit (Haben)
      debit_credit   as DebitCreditCode,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      amount         as AmountInCompanyCodeCurrency,
      currency       as CompanyCodeCurrency,

      net_due_date   as NetDueDate,
      clearing_date  as ClearingDate,
      clearing_doc   as ClearingAccountingDocument,

      _CompanyCode,
      _GLAccount,
      _Customer,
      _Supplier,
      _CostCenter
}
