@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZSC_C_HOTEL_V5
  provider contract transactional_query
  as projection on ZSC_I_HOTEL_V5
{
    key hotel_id,
    hotel_name,
    address,
    city,
    country,
    rating,
    amenities,
    created_by,
    created_at,
    last_changed_by,
    last_changed_at,
    local_last_changed_at,
    
    /* Associations */
    _Rooms,
    _Bookings : redirected to ZSC_C_BOOKING_V5
}
