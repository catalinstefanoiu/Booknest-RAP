CLASS lhc_Hotel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Hotel RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE Hotel.

ENDCLASS.

CLASS lhc_Hotel IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    " Ensure Hotel ID is not set yet (idempotent)
    LOOP AT entities INTO DATA(entity) WHERE hotel_id IS NOT INITIAL.
      APPEND CORRESPONDING #( entity ) TO mapped-Hotel.
    ENDLOOP.

    DATA(entities_wo_hotelid) = entities.
    DELETE entities_wo_hotelid WHERE hotel_id IS NOT INITIAL.

    " Set Hotel ID for entities without ID
    LOOP AT entities_wo_hotelid INTO entity.
      DATA(new_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
      entity-hotel_id = new_uuid.

      APPEND VALUE #( %cid = entity-%cid
                      %key = entity-%key
                      %is_draft = entity-%is_draft
                    ) TO mapped-Hotel.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
