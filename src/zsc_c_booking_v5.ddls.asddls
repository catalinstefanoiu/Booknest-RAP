@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Hotel Booking'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZSC_C_BOOKING_V5 
  provider contract transactional_query
  as projection on ZSC_I_BOOKING_V5
{
    key booking_id,
    
    @ObjectModel.text.element: ['CustomerName']
    @ObjectModel.foreignKey.association: '_Customer'
    customer_id,
    @ObjectModel.text.element: [ 'HotelName' ]
    @ObjectModel.foreignKey.association: '_Hotel'
    hotel_id,
    check_in,
    check_out,
    @Semantics.amount.currencyCode: 'currency'
    total_price,
    @Consumption.valueHelpDefinition: [{ 
        entity: { name: 'I_Currency', element: 'Currency' }
      }]
      @Semantics.currencyCode: true
      currency,
      StatusCriticality,
    status,
    created_by,
    created_at,
    last_changed_by,
    last_changed_at,
    local_last_changed_at,
    
    // 🎯 Adaugă text fields pentru display
    _Customer.first_name as CustomerName,
    _Hotel.hotel_name as HotelName,
    
    /* Associations */
    _BookingDetails : redirected to composition child ZSC_C_BOOKDET_V5,
    _Customer,
    _Hotel : redirected to ZSC_C_HOTEL_V5
}
