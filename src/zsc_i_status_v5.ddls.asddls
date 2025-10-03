@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value Help View Entity'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory:#XS
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZSC_I_STATUS_V5
  as select from zsc_booking_v5
{
  key status as StatusId,
      case status
        when 'CONFIRMED'  then 'Confirmed'
        when 'CANCELLED'  then 'Cancelled'
        when 'PENDING'    then 'Pending'
        else 'Unknown'
      end as StatusText
}
where status = 'CONFIRMED' 
   or status = 'CANCELLED'
group by status
