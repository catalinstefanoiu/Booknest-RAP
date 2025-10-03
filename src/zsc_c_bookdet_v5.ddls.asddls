@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View for Booking Details'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSC_C_BOOKDET_V5
  as projection on ZSC_I_BOOKDET_V5 
{
    key booking_details_id,
    booking_id,
    room_type_id,
    @ObjectModel.text.element: ['RoomNumber']
    room_id,
    room_count,
    created_by,
    created_at,
    last_changed_by,
    last_changed_at,
    local_last_changed_at,

    _Booking.hotel_id as hotel_id,
    _Booking._Hotel.hotel_name as HotelName,
    
     _RoomType.name as RoomType,
    _Rooms.room_number as RoomNumber,

    /* Associations */
    _Booking : redirected to parent ZSC_C_BOOKING_V5,
    _RoomType,  
    _Rooms
}
