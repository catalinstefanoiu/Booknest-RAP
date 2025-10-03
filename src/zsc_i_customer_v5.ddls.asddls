@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer - Master Data'
@Metadata.allowExtensions: true

define view entity ZSC_I_CUSTOMER_V5
  as select from zsc_customer_v5 as Customer

  association [0..*] to ZSC_I_BOOKING_V5 as _Bookings on $projection.customer_id = _Bookings.customer_id

{
  key customer_id,
      first_name,
      last_name,
      email,
      phone,
      address,
      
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
      _Bookings
}
