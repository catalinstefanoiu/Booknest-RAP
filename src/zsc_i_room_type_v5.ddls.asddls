@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Room Type - Master Data'
@Metadata.allowExtensions: true

define view entity ZSC_I_ROOM_TYPE_V5
  as select from zsc_room_type_v5 as RoomType

  association [0..*] to ZSC_I_ROOM_V5     as _Rooms       on $projection.room_type_id = _Rooms.room_type_id
  association [0..*] to ZSC_I_BOOKDET_V5  as _BookingDetails on $projection.room_type_id = _BookingDetails.room_type_id

{
  key room_type_id,
      name,
      capacity,
      @Semantics.amount.currencyCode: 'currency'
      price_per_night,
      currency,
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
      _Rooms,
      _BookingDetails
}
