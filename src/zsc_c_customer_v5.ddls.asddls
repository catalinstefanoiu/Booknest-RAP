@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Management'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSC_C_CUSTOMER_V5
  as select from ZSC_I_CUSTOMER_V5
{
    key customer_id,
    first_name,
    last_name,
    email,
    phone,
    address,
    created_by,
    created_at,
    last_changed_by,
    last_changed_at,
    local_last_changed_at,
    
    /* Associations */
    _Bookings
}
