@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Room Type Management'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSC_C_ROOM_TYPE_V5
  as select from ZSC_I_ROOM_TYPE_V5
{
    key room_type_id,
    name,
    capacity,
    created_by,
    created_at,
    last_changed_by,
    last_changed_at,
    local_last_changed_at,
    
    /* Associations */
    _Rooms,
    _BookingDetails
}
