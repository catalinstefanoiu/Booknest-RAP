CLASS lhc_Booking DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_instance_authorizations FOR INSTANCE AUTHORIZATION
        IMPORTING keys REQUEST requested_authorizations FOR Booking RESULT result,

      earlynumbering_create FOR NUMBERING
        IMPORTING entities FOR CREATE Booking,

      earlynumbering_cba_BookDet FOR NUMBERING
        IMPORTING entities FOR CREATE Booking\_BookingDetails,

      validateDates FOR VALIDATE ON SAVE
        IMPORTING keys FOR Booking~validateDates,

*      validatePrice FOR VALIDATE ON SAVE
*        IMPORTING keys FOR Booking~validatePrice,

      validateCustomerHotel FOR VALIDATE ON SAVE
        IMPORTING keys FOR Booking~validateCustomerHotel,

      validateStatus FOR VALIDATE ON SAVE
        IMPORTING keys FOR Booking~validateStatus,

      validateRoomAvailability FOR VALIDATE ON SAVE
        IMPORTING keys FOR Booking~validateRoomAvailability,

      setDefaultStatus FOR DETERMINE ON SAVE
        IMPORTING keys FOR Booking~SetDefaultStatus,

        calculateTotalPrice FOR DETERMINE ON MODIFY
        IMPORTING keys FOR Booking~calculateTotalPrice,
      validateCurrency FOR VALIDATE ON SAVE
            IMPORTING keys FOR Booking~validateCurrency.



ENDCLASS.

CLASS lhc_Booking IMPLEMENTATION.


  METHOD validateCurrency.
  " 📖 Citește booking-urile pentru validare
  READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY Booking
    FIELDS ( currency )
    WITH CORRESPONDING #( keys )
    RESULT DATA(bookings).

  LOOP AT bookings INTO DATA(booking).
    " ❌ Verifică dacă currency e gol
    IF booking-currency IS INITIAL.
      APPEND VALUE #(
       %tky = booking-%tky
       %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text = 'Currency is required for booking'
        )
       ) TO reported-booking.
    ENDIF.
  ENDLOOP.
ENDMETHOD.

METHOD calculateTotalPrice.
  " 📖 Citește booking-urile care trebuie calculate
  READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY Booking
    FIELDS ( booking_id check_in check_out currency )
    WITH CORRESPONDING #( keys )
    RESULT DATA(bookings).

  " 📖 Citește booking details pentru aceste booking-uri
  READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY Booking BY \_BookingDetails
    FIELDS ( booking_details_id booking_id room_type_id room_count )
    WITH CORRESPONDING #( keys )
    RESULT DATA(booking_details).

  " 🔄 Pregătește tabelul pentru update
  DATA: bookings_update TYPE TABLE FOR UPDATE zsc_i_booking_v5.

  LOOP AT bookings INTO DATA(booking).
    " ✅ Verifică că avem date valide pentru calcul
    IF booking-check_in IS INITIAL OR booking-check_out IS INITIAL.
      CONTINUE.
    ENDIF.

    " 📅 Calculează numărul de nopți
    DATA(nights) = booking-check_out - booking-check_in.
    IF nights <= 0.
      CONTINUE.
    ENDIF.

    " 💰 Calculează prețul total pentru acest booking
    DATA: total_price TYPE p LENGTH 13 DECIMALS 2 VALUE 0.

    " 🔍 Găsește toate booking details pentru acest booking
    LOOP AT booking_details INTO DATA(bd) WHERE booking_id = booking-booking_id.

      " 🏨 Citește prețul direct din tabelă
      SELECT SINGLE price_per_night
        FROM zsc_room_type_v5
        WHERE room_type_id = @bd-room_type_id
        INTO @DATA(room_price).

      " ✅ Fallback dacă nu găsește
      IF sy-subrc <> 0 OR room_price IS INITIAL.
        room_price = '100.00'.
      ENDIF.

      " 🔢 Calculează room_count (default 1 dacă e 0)
      DATA(current_room_count) = COND i( WHEN bd-room_count > 0
                                         THEN bd-room_count
                                         ELSE 1 ).

      " ✅ Adaugă la prețul total
      DATA(detail_total) = current_room_count * nights * room_price.
      total_price = total_price + detail_total.

    ENDLOOP.

    " 🔄 Pregătește update-ul
    APPEND VALUE #(
      %tky = booking-%tky
      total_price = total_price
    ) TO bookings_update.

  ENDLOOP.

  " 💾 Execută update-urile dacă sunt necesare
  IF bookings_update IS NOT INITIAL.
    MODIFY ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking
      UPDATE FIELDS ( total_price )
      WITH bookings_update.
  ENDIF.

ENDMETHOD.
METHOD validateRoomAvailability.

    " 📖 Citește booking-urile curente
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY Booking
    FIELDS ( booking_id check_in check_out )
    WITH CORRESPONDING #( keys )
    RESULT DATA(bookings).

    " 📖 Citește booking details pentru aceste booking-uri
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY Booking BY \_BookingDetails
    FIELDS ( booking_details_id booking_id room_id room_type_id )
    WITH CORRESPONDING #( keys )
    RESULT DATA(booking_details).

    LOOP AT bookings INTO DATA(booking).

      " 🔍 Găsește booking details pentru acest booking
      LOOP AT booking_details INTO DATA(detail) WHERE booking_id = booking-booking_id.

        " ✅ 1. Verifică dacă room_id există
        SELECT SINGLE room_id, is_available, room_number
        FROM zsc_room_v5
        WHERE room_id = @detail-room_id
        INTO @DATA(room_info).

        IF sy-subrc <> 0.
          " ❌ Camera nu există
          APPEND VALUE #(
           %tky = booking-%tky
           %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Room ID { detail-room_id } does not exist|
            )
           ) TO reported-booking.
          CONTINUE.
        ENDIF.

        " ✅ 2. Verifică dacă camera e disponibilă în general
        IF room_info-is_available = abap_false.
          APPEND VALUE #(
           %tky = booking-%tky
           %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Room { room_info-room_number } is currently unavailable|
            )
           ) TO reported-booking.
          CONTINUE.
        ENDIF.

        " ✅ 3. Verifică conflicte cu alte rezervări - CU DETALII!
        SELECT b~booking_id, bd~room_id, b~check_in, b~check_out
        FROM zsc_booking_v5 AS b
        INNER JOIN zsc_bookdet_v5 AS bd ON b~booking_id = bd~booking_id
        WHERE bd~room_id = @detail-room_id
          AND b~booking_id <> @booking-booking_id
          AND b~status <> 'CANCELLED'
          AND ( ( b~check_in <= @booking-check_out AND b~check_out >= @booking-check_in ) )
        INTO TABLE @DATA(conflicting_bookings).

        IF lines( conflicting_bookings ) > 0.
          " 📅 Construiește mesajul cu datele conflictuale
          DATA(conflict_details) = ||.
          LOOP AT conflicting_bookings INTO DATA(conflict).
            " Formatează datele pentru afișare
            DATA(check_in_formatted) = |{ conflict-check_in+6(2) }.{ conflict-check_in+4(2) }.{ conflict-check_in+0(4) }|.
            DATA(check_out_formatted) = |{ conflict-check_out+6(2) }.{ conflict-check_out+4(2) }.{ conflict-check_out+0(4) }|.

            IF conflict_details IS NOT INITIAL.
              conflict_details = |{ conflict_details }, |.
            ENDIF.
            conflict_details = |{ conflict_details }{ check_in_formatted } - { check_out_formatted }|.
          ENDLOOP.

          APPEND VALUE #(
           %tky = booking-%tky
           %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Room { room_info-room_number } is already booked for: { conflict_details }|
            )
           ) TO reported-booking.
        ENDIF.

      ENDLOOP.
    ENDLOOP.

ENDMETHOD.

METHOD validateStatus.

    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY Booking
    FIELDS ( status )
    WITH CORRESPONDING #( keys )
    RESULT DATA(bookings).

    LOOP AT bookings INTO DATA(booking).
      " ✅ Validare pentru valori invalide
      CASE booking-status.
        WHEN 'PENDING'.
          " ℹ️ MESAJ INFORMATIV pentru PENDING (poate fi default)
          APPEND VALUE #(
           %tky = booking-%tky
           %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-information
              text = |Booking status set to PENDING|
            )
           ) TO reported-booking.

        WHEN 'CONFIRMED' OR 'CANCELLED'.
          " Valid - no message needed

        WHEN OTHERS.
          " ❌ ERROR pentru valori invalide
          APPEND VALUE #(
           %tky = booking-%tky
           %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Invalid status: { booking-status }. Valid values: PENDING, CONFIRMED, CANCELLED|
            )
           ) TO reported-booking.
      ENDCASE.
     ENDLOOP.
ENDMETHOD.

  METHOD setDefaultStatus.
    " Citește booking-urile care se creează
    READ ENTITIES OF ZSC_I_BOOKING_V5 IN LOCAL MODE
      ENTITY Booking
      FIELDS ( status )
      WITH CORRESPONDING #( keys )
      RESULT DATA(bookings).

    " Pregătește update-urile
    DATA: bookings_update TYPE TABLE FOR UPDATE ZSC_I_BOOKING_V5.

    LOOP AT bookings INTO DATA(booking).
      " Dacă status-ul e gol, setează-l la PENDING
      IF booking-status IS INITIAL.
        APPEND VALUE #(
          %tky = booking-%tky
          status = 'PENDING'
        ) TO bookings_update.
      ENDIF.
    ENDLOOP.

    " Execută update-urile dacă sunt necesare
    IF bookings_update IS NOT INITIAL.
      MODIFY ENTITIES OF ZSC_I_BOOKING_V5 IN LOCAL MODE
        ENTITY Booking
        UPDATE FIELDS ( status )
        WITH bookings_update.
    ENDIF.
  ENDMETHOD.

METHOD ValidateDates.
    " Read the booking data
    READ ENTITIES OF ZSC_I_BOOKING_V5 IN LOCAL MODE
      ENTITY Booking
      FIELDS ( check_in check_out )
      WITH CORRESPONDING #( keys )
      RESULT DATA(bookings).

    LOOP AT bookings INTO DATA(booking).
      " Check if check_in is in the past
      IF booking-check_in < cl_abap_context_info=>get_system_date( ).
        APPEND VALUE #( %tky = booking-%tky
                       %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = 'Check-in date cannot be in the past' ) )
               TO reported-booking.
      ENDIF.

      " Check if check_out is before check_in
      IF booking-check_out <= booking-check_in.
        APPEND VALUE #( %tky = booking-%tky
                       %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = 'Check-out date must be after check-in date' ) )
               TO reported-booking.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

*  METHOD ValidatePrice.
*    " Read the booking data
*    READ ENTITIES OF ZSC_I_BOOKING_V5 IN LOCAL MODE
*      ENTITY Booking
*      FIELDS ( total_price )
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(bookings).
*
*    LOOP AT bookings INTO DATA(booking).
*      IF booking-total_price IS INITIAL.
*      APPEND VALUE #( %tky = booking-%tky
*                     %msg = new_message_with_text(
*                       severity = if_abap_behv_message=>severity-error
*                       text = 'Total price is required' ) )
*             TO reported-booking.
*    ELSEIF booking-total_price <= 0.
*      APPEND VALUE #( %tky = booking-%tky
*                     %msg = new_message_with_text(
*                       severity = if_abap_behv_message=>severity-error
*                       text = 'Total price must be greater than zero' ) )
*             TO reported-booking.
*    ENDIF.
*    ENDLOOP.
*  ENDMETHOD.

  METHOD ValidateCustomerHotel.
    " Read the booking data
    READ ENTITIES OF ZSC_I_BOOKING_V5 IN LOCAL MODE
      ENTITY Booking
      FIELDS ( customer_id hotel_id )
      WITH CORRESPONDING #( keys )
      RESULT DATA(bookings).

    LOOP AT bookings INTO DATA(booking).
      IF booking-customer_id IS INITIAL.
        APPEND VALUE #( %tky = booking-%tky
                       %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = 'Customer ID is required' ) )
               TO reported-booking.
      ENDIF.

      IF booking-hotel_id IS INITIAL.
        APPEND VALUE #( %tky = booking-%tky
                       %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = 'Hotel ID is required' ) )
               TO reported-booking.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

 METHOD get_instance_authorizations.
    " Empty implementation for now
  ENDMETHOD.

  METHOD earlynumbering_create.
    DATA:
      booking_id_max TYPE sysuuid_x16.

    " Ensure Booking ID is not set yet (idempotent)- must be checked when BO is draft-enabled
    LOOP AT entities INTO DATA(entity) WHERE booking_id IS NOT INITIAL.
      APPEND CORRESPONDING #( entity ) TO mapped-Booking.
    ENDLOOP.

    DATA(entities_wo_bookingid) = entities.
    DELETE entities_wo_bookingid WHERE booking_id IS NOT INITIAL.

    " Get max booking_id from main table
    SELECT SINGLE FROM zsc_booking_v5 FIELDS MAX( booking_id ) INTO @DATA(max_bookingid).

    " Select from draft table
    SELECT SINGLE FROM ZSC_D_BOOKING_V5 FIELDS MAX( booking_id ) INTO @DATA(max_bookingid_draft).

    " Set Booking ID for entities without ID
    LOOP AT entities_wo_bookingid INTO entity.
      DATA(new_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
      entity-booking_id = new_uuid.

      APPEND VALUE #( %cid = entity-%cid
                      %key = entity-%key
                      %is_draft = entity-%is_draft
                    ) TO mapped-Booking.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_BookDet.
    " Handle BookingDetails created via association
    LOOP AT entities INTO DATA(entity).
      LOOP AT entity-%target INTO DATA(bookingdetail_entity).
        " Check if booking_details_id is already set
        IF bookingdetail_entity-booking_details_id IS NOT INITIAL.
          APPEND VALUE #( %cid = bookingdetail_entity-%cid
                         %key = bookingdetail_entity-%key
                         %is_draft = bookingdetail_entity-%is_draft
                       ) TO mapped-BookingDetail.
        ELSE.
          " Generate new UUID
          DATA(new_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
          bookingdetail_entity-booking_details_id = new_uuid.

          APPEND VALUE #( %cid = bookingdetail_entity-%cid
                         %key = bookingdetail_entity-%key
                         %is_draft = bookingdetail_entity-%is_draft
                       ) TO mapped-BookingDetail.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.




ENDCLASS.


CLASS lhc_BookingDetail DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      setDefaultRoomCount FOR DETERMINE ON MODIFY
        IMPORTING keys FOR BookingDetail~setDefaultRoomCount,
      calculateDetailPrice FOR DETERMINE ON MODIFY
        IMPORTING keys FOR BookingDetail~calculateDetailPrice,
      setRoomTypeFromRoom FOR DETERMINE ON MODIFY
        IMPORTING keys FOR BookingDetail~setRoomTypeFromRoom,
      calculatePriceOnRoomChange FOR DETERMINE ON MODIFY
            IMPORTING keys FOR BookingDetail~calculatePriceOnRoomChange.
ENDCLASS.

CLASS lhc_BookingDetail IMPLEMENTATION.

METHOD setRoomTypeFromRoom.
    " 📖 Citește booking details cu room_id modificat
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY BookingDetail
      FIELDS ( booking_details_id room_id )
      WITH CORRESPONDING #( keys )
      RESULT DATA(booking_details).

    DATA: details_update TYPE TABLE FOR UPDATE zsc_i_booking_v5\\BookingDetail.

    LOOP AT booking_details INTO DATA(detail) WHERE room_id IS NOT INITIAL.
      " 🔍 Găsește room_type_id pentru camera selectată
      SELECT SINGLE room_type_id
        FROM zsc_room_v5
        WHERE room_id = @detail-room_id
        INTO @DATA(lv_room_type_id).

      IF sy-subrc = 0 AND lv_room_type_id IS NOT INITIAL.
        " ✅ Actualizează room_type_id
        APPEND VALUE #(
          %tky = detail-%tky
          room_type_id = lv_room_type_id
        ) TO details_update.
      ENDIF.
    ENDLOOP.

    " 💾 Execută update-urile
    IF details_update IS NOT INITIAL.
      MODIFY ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
        ENTITY BookingDetail
        UPDATE FIELDS ( room_type_id )
        WITH details_update.
    ENDIF.
  ENDMETHOD.

  METHOD setDefaultRoomCount.
    " 🎯 Setează automat room_count = 1 pentru booking details noi
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY BookingDetail
      FIELDS ( booking_details_id room_count )
      WITH CORRESPONDING #( keys )
      RESULT DATA(booking_details).

    DATA: details_update TYPE TABLE FOR UPDATE zsc_i_booking_v5\\BookingDetail.

    LOOP AT booking_details INTO DATA(detail).
      " 📝 ÎNTOTDEAUNA setează 1 pentru create
      APPEND VALUE #(
        %tky = detail-%tky
        room_count = 1
      ) TO details_update.
    ENDLOOP.

    " 💾 Update room_count
    IF details_update IS NOT INITIAL.
      MODIFY ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
        ENTITY BookingDetail
        UPDATE FIELDS ( room_count )
        WITH details_update.
    ENDIF.
  ENDMETHOD.

METHOD calculateDetailPrice.
  " 📖 Citește booking details modificate
  READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY BookingDetail
    FIELDS ( booking_details_id booking_id room_type_id room_count )
    WITH CORRESPONDING #( keys )
    RESULT DATA(booking_details).

  CHECK booking_details IS NOT INITIAL.

  " 📋 Colectează booking_id-urile unice pentru recalculare
  DATA: unique_booking_ids TYPE TABLE OF sysuuid_x16.
  LOOP AT booking_details INTO DATA(detail).
    READ TABLE unique_booking_ids TRANSPORTING NO FIELDS
      WITH KEY table_line = detail-booking_id.
    IF sy-subrc <> 0.
      APPEND detail-booking_id TO unique_booking_ids.
    ENDIF.
  ENDLOOP.

  " 🔄 Pentru fiecare booking unic, recalculează totalul
  DATA: bookings_update TYPE TABLE FOR UPDATE zsc_i_booking_v5.

  LOOP AT unique_booking_ids INTO DATA(booking_id).

    " 📖 Citește booking-ul parent
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking
      FIELDS ( booking_id check_in check_out currency )
      WITH VALUE #( ( booking_id = booking_id ) )
      RESULT DATA(bookings).

    CHECK bookings IS NOT INITIAL.
    DATA(booking) = bookings[ 1 ].

    " ✅ Validează datele
    CHECK booking-check_in IS NOT INITIAL AND booking-check_out IS NOT INITIAL.
    DATA(nights) = booking-check_out - booking-check_in.
    CHECK nights > 0.

    " 📖 Citește TOATE booking details pentru acest booking
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking BY \_BookingDetails
      FIELDS ( booking_details_id room_type_id room_count )
      WITH VALUE #( ( booking_id = booking_id ) )
      RESULT DATA(all_details).

    " 💰 Calculează prețul total cu prețuri reale
    DATA: total_price TYPE p LENGTH 13 DECIMALS 2 VALUE 0.

    LOOP AT all_details INTO DATA(room_detail).
      " 🏨 Citește prețul direct pentru fiecare room_type_id
      SELECT SINGLE price_per_night
        FROM zsc_room_type_v5
        WHERE room_type_id = @room_detail-room_type_id
        INTO @DATA(room_price).

      " ✅ Dacă nu găsește preț, folosește fallback
      IF sy-subrc <> 0 OR room_price IS INITIAL.
        room_price = '100.00'.
      ENDIF.

      " 🔢 Folosește room_count (default 1 dacă e 0)
      DATA(current_room_count) = COND i( WHEN room_detail-room_count > 0
                                        THEN room_detail-room_count
                                        ELSE 1 ).

      " ✅ Calculează și adaugă
      total_price = total_price + ( current_room_count * nights * room_price ).
    ENDLOOP.

    " 🔄 Pregătește update-ul
    APPEND VALUE #(
      %tky-booking_id = booking_id
      total_price = total_price
    ) TO bookings_update.

  ENDLOOP.

  " 💾 Execută update-urile
  IF bookings_update IS NOT INITIAL.
    MODIFY ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking
      UPDATE FIELDS ( total_price )
      WITH bookings_update.
  ENDIF.

ENDMETHOD.

METHOD calculatePriceOnRoomChange.
  " 🎯 Când se schimbă room_id, trebuie să recalculăm prețul

  " 📖 Citește booking details cu room_id modificat
  READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
    ENTITY BookingDetail
    FIELDS ( booking_details_id booking_id room_id room_type_id )
    WITH CORRESPONDING #( keys )
    RESULT DATA(booking_details).

  CHECK booking_details IS NOT INITIAL.

  " 📋 Colectează booking_id-urile unice pentru recalculare
  DATA: unique_booking_ids TYPE TABLE OF sysuuid_x16.

  LOOP AT booking_details INTO DATA(detail) WHERE room_id IS NOT INITIAL.
    " 🔄 Adaugă booking-ul pentru recalculare (evită duplicate)
    READ TABLE unique_booking_ids TRANSPORTING NO FIELDS
      WITH KEY table_line = detail-booking_id.
    IF sy-subrc <> 0.
      APPEND detail-booking_id TO unique_booking_ids.
    ENDIF.
  ENDLOOP.

  " 🔄 Pentru fiecare booking afectat, recalculează direct
  LOOP AT unique_booking_ids INTO DATA(booking_id).

    " 📖 Citește booking-ul
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking
      FIELDS ( booking_id check_in check_out )
      WITH VALUE #( ( booking_id = booking_id ) )
      RESULT DATA(bookings).

    CHECK bookings IS NOT INITIAL.
    DATA(booking) = bookings[ 1 ].

    CHECK booking-check_in IS NOT INITIAL AND booking-check_out IS NOT INITIAL.
    DATA(nights) = booking-check_out - booking-check_in.
    CHECK nights > 0.

    " 📖 Citește toate booking details pentru acest booking
    READ ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking BY \_BookingDetails
      FIELDS ( booking_details_id room_type_id room_count )
      WITH VALUE #( ( booking_id = booking_id ) )
      RESULT DATA(all_details).

    " 💰 Calculează noul preț total
    DATA: total_price TYPE p LENGTH 13 DECIMALS 2 VALUE 0.

    LOOP AT all_details INTO DATA(room_detail).
      " 🏨 Citește prețul pentru room_type_id
      SELECT SINGLE price_per_night
        FROM zsc_room_type_v5
        WHERE room_type_id = @room_detail-room_type_id
        INTO @DATA(room_price).

      IF sy-subrc <> 0 OR room_price IS INITIAL.
        room_price = '100.00'.
      ENDIF.

      DATA(current_room_count) = COND i( WHEN room_detail-room_count > 0
                                        THEN room_detail-room_count
                                        ELSE 1 ).

      total_price = total_price + ( current_room_count * nights * room_price ).
    ENDLOOP.

    " 💾 Actualizează prețul
    MODIFY ENTITIES OF zsc_i_booking_v5 IN LOCAL MODE
      ENTITY Booking
      UPDATE FIELDS ( total_price )
      WITH VALUE #( ( %tky-booking_id = booking_id
                      total_price = total_price ) ).

  ENDLOOP.

ENDMETHOD.

ENDCLASS.
