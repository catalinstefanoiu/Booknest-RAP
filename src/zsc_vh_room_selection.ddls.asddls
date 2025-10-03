@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Room Selection Value Help V5'

define view entity ZSC_VH_ROOM_SELECTION 
  as select from ZSC_I_ROOM_V5 as Room
  left outer join ZSC_I_ROOM_TYPE_V5 as RoomType 
    on Room.room_type_id = RoomType.room_type_id
  left outer join ZSC_I_HOTEL_V5 as Hotel 
    on Room.hotel_id = Hotel.hotel_id
{
  @EndUserText.label: 'Room ID'
  key Room.room_id,
  
  @EndUserText.label: 'Hotel ID'
  @UI.hidden: false  // ✅ Forțează să fie vizibil
  Room.hotel_id,  // ✅ Acum va fi vizibil în filtre
  
  @EndUserText.label: 'Room Type ID'
  Room.room_type_id,
  
  @EndUserText.label: 'Room Number'
  Room.room_number,
  
  @EndUserText.label: 'Room Type'
  case 
    when RoomType.name is not null 
    then RoomType.name 
    else 'Unknown Type' 
  end as room_type_name,
  
  @EndUserText.label: 'Hotel Name'
  case 
    when Hotel.hotel_name is not null 
    then Hotel.hotel_name 
    else 'Unknown Hotel' 
  end as hotel_name,
  
  @EndUserText.label: 'Available'
  Room.is_available
}
