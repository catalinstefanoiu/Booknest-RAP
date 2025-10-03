@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Room Management'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSC_C_ROOM_V5
  as select from ZSC_I_ROOM_V5
{
    key room_id,
    
    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZSC_I_HOTEL_V5', element: 'hotel_id' } }]
    @ObjectModel.text.element: ['HotelName']
    hotel_id,
    
    @Consumption.valueHelpDefinition: [{ entity: { name: 'ZSC_I_ROOM_TYPE_V5', element: 'room_type_id' } }]
    @ObjectModel.text.element: ['RoomTypeName']
    room_type_id,
    
    room_number,
    is_available,
    created_by,
    created_at,
    last_changed_by,
    last_changed_at,
    local_last_changed_at,
    
    // Text fields pentru display
    _Hotel.hotel_name as HotelName,
    _RoomType.name as RoomTypeName,
    
    /* Associations */
    _Hotel,
    _RoomType,
    _BookingDetails
}
