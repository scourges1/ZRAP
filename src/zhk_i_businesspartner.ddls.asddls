@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer / Supplier'
@Analytics.dataCategory: #DIMENSION
@ObjectModel.representativeKey: 'BusinessPartner'
@ObjectModel: {
  supportedCapabilities: [ #ANALYTICAL_DIMENSION, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE ],
  modelingPattern: #ANALYTICAL_DIMENSION
}
define view entity ZHK_I_BusinessPartner
  as select from zhk_partner
{
      @ObjectModel.text.element: [ 'BusinessPartnerName' ]
      @EndUserText.label: 'Business Partner'
  key partner      as BusinessPartner,

      @Semantics.text: true
      @EndUserText.label: 'Partner Name'
      partner_name as BusinessPartnerName,

      // C = Customer (Debitor), S = Supplier (Kreditor)
      @EndUserText.label: 'Partner Role'
      partner_role as BusinessPartnerRole,

      @EndUserText.label: 'Country'
      country      as Country,

      @EndUserText.label: 'City'
      city         as CityName
}
