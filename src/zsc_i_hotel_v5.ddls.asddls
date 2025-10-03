@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Hotel - Master Data'
@Metadata.allowExtensions: true

define root view entity ZSC_I_HOTEL_V5
  as select from zsc_hotel_v5 as Hotel

   association [0..*] to ZSC_I_ROOM_V5     as _Rooms    on $projection.hotel_id = _Rooms.hotel_id
   association [0..*] to ZSC_I_BOOKING_V5  as _Bookings on $projection.hotel_id = _Bookings.hotel_id

{
  key hotel_id,
      hotel_name,
      address,
      city,
      country,
      rating,
      amenities,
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
      _Bookings
}
