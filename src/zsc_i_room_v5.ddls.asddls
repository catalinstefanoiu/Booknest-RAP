@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Room - Master Data'
@Metadata.allowExtensions: true
define view entity ZSC_I_ROOM_V5
  as select from zsc_room_v5 as Room

  association [1..1] to ZSC_I_HOTEL_V5     as _Hotel    on $projection.hotel_id = _Hotel.hotel_id
  association [1..1] to ZSC_I_ROOM_TYPE_V5 as _RoomType on $projection.room_type_id = _RoomType.room_type_id
  association [0..*] to ZSC_I_BOOKDET_V5   as _BookingDetails on $projection.room_id = _BookingDetails.room_id

{
  key room_id,
      hotel_id,
      room_type_id,
      room_number,
      is_available,
      
      @Semantics.user.createdBy: true
      created_by,
      @Semantics.systemDateTime.createdAt: true
      created_at,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at,
      /* Associations */
      _Hotel,
      _RoomType,
      _BookingDetails
}
