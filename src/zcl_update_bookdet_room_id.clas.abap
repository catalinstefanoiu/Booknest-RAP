CLASS zcl_update_bookdet_room_id DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES: if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_update_bookdet_room_id IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.

    " Obține booking details existente
    SELECT booking_details_id, booking_id, room_type_id
      FROM zsc_bookdet_v5
      INTO TABLE @DATA(lt_bookdet).

    " Obține rooms disponibile
    SELECT room_id, hotel_id, room_type_id, room_number
      FROM zsc_room_v5
      INTO TABLE @DATA(lt_rooms).

    out->write( |Found { lines( lt_bookdet ) } booking details to update| ).
    out->write( |Found { lines( lt_rooms ) } rooms available| ).

    " Update logic simplu
    LOOP AT lt_bookdet INTO DATA(ls_bookdet).
      " Găsește prima cameră de tipul potrivit
      READ TABLE lt_rooms INTO DATA(ls_room)
        WITH KEY room_type_id = ls_bookdet-room_type_id.

      IF sy-subrc = 0.
        " Update booking detail cu room_id
        UPDATE zsc_bookdet_v5
          SET room_id = @ls_room-room_id
          WHERE booking_details_id = @ls_bookdet-booking_details_id.

        IF sy-subrc = 0.
          out->write( |Updated booking detail { ls_bookdet-booking_details_id } with room { ls_room-room_id }| ).
        ENDIF.
      ENDIF.
    ENDLOOP.

    COMMIT WORK.
    out->write( 'Update completed successfully!' ).

  ENDMETHOD.
ENDCLASS.
