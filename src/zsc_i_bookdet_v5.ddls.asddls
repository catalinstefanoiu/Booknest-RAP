@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Booking Details - CDS data model'
@Metadata.allowExtensions: true

define view entity ZSC_I_BOOKDET_V5
  as select from zsc_bookdet_v5 as BookingDetail

    association to parent ZSC_I_BOOKING_V5 as _Booking on $projection.booking_id = _Booking.booking_id
    association [0..1] to ZSC_I_ROOM_TYPE_V5 as _RoomType on $projection.room_type_id = _RoomType.room_type_id
    association [0..1] to ZSC_I_ROOM_V5 as _Rooms on $projection.room_id = _Rooms.room_id

{
  key booking_details_id,
  //key booking_id,
      booking_id,
      //room_type_id,
      case 
        when _Rooms.room_type_id is not null 
        then _Rooms.room_type_id
        else BookingDetail.room_type_id
      end as room_type_id,
      room_count,
      room_id,
      
      @Semantics.user.createdBy: true
      created_by,
      @Semantics.systemDateTime.createdAt: true
      created_at,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by,
      //local ETag field --> OData ETag
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      last_changed_at,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at,

      /* Associations */
     _Booking,
     _RoomType,
     _Rooms
}
