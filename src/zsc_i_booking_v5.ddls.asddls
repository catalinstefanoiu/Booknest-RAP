@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Hotel Booking - CDS data model'
@Metadata.allowExtensions: true

define root view entity ZSC_I_BOOKING_V5
  as select from zsc_booking_v5 as Booking

  composition [0..*] of ZSC_I_BOOKDET_V5 as _BookingDetails

  association [0..1] to ZSC_I_CUSTOMER_V5 as _Customer on $projection.customer_id = _Customer.customer_id
  association [0..1] to ZSC_I_HOTEL_V5    as _Hotel    on $projection.hotel_id = _Hotel.hotel_id

{
  key booking_id,
      customer_id,
      // ✅ Adaugă text annotation pentru hotel
      hotel_id,
      check_in,
      check_out,
      @Semantics.amount.currencyCode: 'currency'
      total_price,
      currency,      
          case status
        when 'PENDING' then 2      // Yellow
        when 'CONFIRMED' then 3    // Green  
        when 'CANCELLED' then 1    // Red
        else 0                     // No icon
      end as StatusCriticality,
      status,
      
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
     _BookingDetails,
     _Customer,
     _Hotel
}
