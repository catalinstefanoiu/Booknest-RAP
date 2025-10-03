    CLASS zcl_generate_test_data_v5 DEFINITION
      PUBLIC
      FINAL
      CREATE PUBLIC .

      PUBLIC SECTION.
        INTERFACES if_oo_adt_classrun .
      PROTECTED SECTION.
      PRIVATE SECTION.
    ENDCLASS.

    CLASS zcl_generate_test_data_v5 IMPLEMENTATION.

      METHOD if_oo_adt_classrun~main.

        " Clear existing data
        DELETE FROM zsc_bookdet_v5.
        DELETE FROM zsc_booking_v5.
        DELETE FROM zsc_customer_v5.
        DELETE FROM zsc_room_v5.
        DELETE FROM zsc_room_type_v5.
        DELETE FROM zsc_hotel_v5.

        " Get current timestamp
        DATA: lv_timestamp TYPE timestampl.
        GET TIME STAMP FIELD lv_timestamp.

        " Generate Hotels
        DATA: lt_hotels TYPE TABLE OF zsc_hotel_v5.

        TRY.
            lt_hotels = VALUE #(
              ( client = sy-mandt hotel_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_name = 'Grand Palace Hotel V5' address = '123 Main Street'
                city = 'New York' country = 'USA' rating = 5
                amenities = 'WiFi,Pool,Gym,Spa,Restaurant,Bar,Parking,Conference Rooms'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt hotel_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_name = 'Luxury Beach Resort V5' address = '456 Beach Avenue'
                city = 'Miami' country = 'USA' rating = 4
                amenities = 'WiFi,Pool,Beach Access,Restaurant,Spa,Water Sports'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt hotel_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_name = 'Mountain View Lodge V5' address = '789 Mountain Road'
                city = 'Denver' country = 'USA' rating = 3
                amenities = 'WiFi,Parking,Restaurant,Mountain View,Hiking Trails'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt hotel_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_name = 'City Business Hotel V5' address = '321 Business District'
                city = 'Chicago' country = 'USA' rating = 4
                amenities = 'WiFi,Business Center,Gym,Restaurant,Meeting Rooms'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )
            ).
          CATCH cx_uuid_error.
            out->write( 'Error generating hotel UUIDs' ).
            RETURN.
        ENDTRY.

        INSERT zsc_hotel_v5 FROM TABLE @lt_hotels.

        " Generate Room Types - DOAR 4 TIPURI
        DATA: lt_room_types TYPE TABLE OF zsc_room_type_v5.

        TRY.
            lt_room_types = VALUE #(
              ( client = sy-mandt room_type_id = cl_system_uuid=>create_uuid_x16_static( )
                name = 'Standard' capacity = 2
                price_per_night = '89.99' currency = 'USD'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt room_type_id = cl_system_uuid=>create_uuid_x16_static( )
                name = 'Double' capacity = 2
                price_per_night = '119.99' currency = 'USD'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt room_type_id = cl_system_uuid=>create_uuid_x16_static( )
                name = 'Family' capacity = 4
                price_per_night = '159.99' currency = 'USD'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt room_type_id = cl_system_uuid=>create_uuid_x16_static( )
                name = 'Deluxe' capacity = 3
                price_per_night = '199.99' currency = 'USD'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )
            ).
          CATCH cx_uuid_error.
            out->write( 'Error generating room type UUIDs' ).
            RETURN.
        ENDTRY.

        INSERT zsc_room_type_v5 FROM TABLE @lt_room_types.

        " Generate Rooms - MAI MULTE PENTRU FIECARE HOTEL
        DATA: lt_rooms TYPE TABLE OF zsc_room_v5.
        DATA: lt_hotel_ids TYPE TABLE OF sysuuid_x16,
              lt_room_type_ids TYPE TABLE OF sysuuid_x16.

        " Get hotel and room type IDs
        SELECT hotel_id FROM zsc_hotel_v5 INTO TABLE @lt_hotel_ids.
        SELECT room_type_id FROM zsc_room_type_v5 INTO TABLE @lt_room_type_ids.

        IF lines( lt_hotel_ids ) = 0 OR lines( lt_room_type_ids ) = 0.
          out->write( 'No hotels or room types found for room generation' ).
          RETURN.
        ENDIF.

        TRY.
            lt_rooms = VALUE #(
              " ===== GRAND PALACE HOTEL V5 - 12 CAMERE =====
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '101' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '102' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '103' is_available = abap_false
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '201' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '202' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '203' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '301' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '302' is_available = abap_false
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '401' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '402' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 1 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '403' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )

              " ===== LUXURY BEACH RESORT V5 - 10 CAMERE =====
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '101' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '102' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '201' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '202' is_available = abap_false
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '203' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '301' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '302' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '401' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '402' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 2 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '403' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )

              " ===== MOUNTAIN VIEW LODGE V5 - 8 CAMERE =====
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '101' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '102' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '201' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '202' is_available = abap_false
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '301' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '302' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '401' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 3 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '402' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )

              " ===== CITY BUSINESS HOTEL V5 - 10 CAMERE =====
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '101' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '102' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 1 ]
                room_number = '103' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '201' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '202' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 2 ]
                room_number = '203' is_available = abap_false
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '301' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 3 ]
                room_number = '302' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '401' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
              ( client = sy-mandt room_id = cl_system_uuid=>create_uuid_x16_static( )
                hotel_id = lt_hotel_ids[ 4 ] room_type_id = lt_room_type_ids[ 4 ]
                room_number = '402' is_available = abap_true
                created_at = lv_timestamp created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp local_last_changed_at = lv_timestamp )
            ).
          CATCH cx_uuid_error.
            out->write( 'Error generating room UUIDs' ).
            RETURN.
        ENDTRY.

        INSERT zsc_room_v5 FROM TABLE @lt_rooms.

        " Generate Customers
        DATA: lt_customers TYPE TABLE OF zsc_customer_v5.

        TRY.
            lt_customers = VALUE #(
              ( client = sy-mandt customer_id = cl_system_uuid=>create_uuid_x16_static( )
                first_name = 'John' last_name = 'Smith'
                email = 'john.smith@email.com' phone = '+1-555-0101'
                address = '123 Customer Street, New York, NY 10001'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt customer_id = cl_system_uuid=>create_uuid_x16_static( )
                first_name = 'Maria' last_name = 'Garcia'
                email = 'maria.garcia@email.com' phone = '+1-555-0102'
                address = '456 Client Avenue, Miami, FL 33101'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt customer_id = cl_system_uuid=>create_uuid_x16_static( )
                first_name = 'David' last_name = 'Johnson'
                email = 'david.johnson@email.com' phone = '+1-555-0103'
                address = '789 Patron Road, Denver, CO 80202'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt customer_id = cl_system_uuid=>create_uuid_x16_static( )
                first_name = 'Sarah' last_name = 'Williams'
                email = 'sarah.williams@email.com' phone = '+1-555-0104'
                address = '321 Business Lane, Chicago, IL 60601'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt customer_id = cl_system_uuid=>create_uuid_x16_static( )
                first_name = 'Michael' last_name = 'Brown'
                email = 'michael.brown@email.com' phone = '+1-555-0105'
                address = '654 Family Street, Los Angeles, CA 90210'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )
            ).
          CATCH cx_uuid_error.
            out->write( 'Error generating customer UUIDs' ).
            RETURN.
        ENDTRY.

        INSERT zsc_customer_v5 FROM TABLE @lt_customers.

        " Generate Bookings
        DATA: lt_bookings TYPE TABLE OF zsc_booking_v5.
        DATA: lt_customer_ids TYPE TABLE OF sysuuid_x16.

        SELECT customer_id FROM zsc_customer_v5 INTO TABLE @lt_customer_ids.

        IF lines( lt_customer_ids ) = 0.
          out->write( 'No customers found for booking generation' ).
          RETURN.
        ENDIF.

        TRY.
            lt_bookings = VALUE #(
              ( client = sy-mandt booking_id = cl_system_uuid=>create_uuid_x16_static( )
                customer_id = lt_customer_ids[ 1 ] hotel_id = lt_hotel_ids[ 1 ]
                check_in = '20241210' check_out = '20241215'
                total_price = '1250.00' currency = 'USD' status = 'CONFIRMED'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt booking_id = cl_system_uuid=>create_uuid_x16_static( )
                customer_id = lt_customer_ids[ 2 ] hotel_id = lt_hotel_ids[ 2 ]
                check_in = '20241220' check_out = '20241225'
                total_price = '2500.00' currency = 'USD' status = 'PENDING'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt booking_id = cl_system_uuid=>create_uuid_x16_static( )
                customer_id = lt_customer_ids[ 3 ] hotel_id = lt_hotel_ids[ 3 ]
                check_in = '20250101' check_out = '20250105'
                total_price = '1800.00' currency = 'USD' status = 'CONFIRMED'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt booking_id = cl_system_uuid=>create_uuid_x16_static( )
                customer_id = lt_customer_ids[ 4 ] hotel_id = lt_hotel_ids[ 4 ]
                check_in = '20250115' check_out = '20250120'
                total_price = '950.00' currency = 'USD' status = 'CANCELLED'
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )
            ).
          CATCH cx_uuid_error.
            out->write( 'Error generating booking UUIDs' ).
            RETURN.
        ENDTRY.

        INSERT zsc_booking_v5 FROM TABLE @lt_bookings.

        " Generate Booking Details
        DATA: lt_booking_details TYPE TABLE OF zsc_bookdet_v5.
        DATA: lt_booking_ids TYPE TABLE OF sysuuid_x16.
        DATA: lt_room_ids TYPE TABLE OF sysuuid_x16.

        SELECT booking_id FROM zsc_booking_v5 INTO TABLE @lt_booking_ids.
        SELECT room_id FROM zsc_room_v5 WHERE is_available = 'X' INTO TABLE @lt_room_ids.

        IF lines( lt_booking_ids ) = 0 OR lines( lt_room_ids ) = 0.
          out->write( 'No bookings or available rooms found for booking details generation' ).
          RETURN.
        ENDIF.

        TRY.
            lt_booking_details = VALUE #(
              " Details for first booking
              ( client = sy-mandt booking_details_id = cl_system_uuid=>create_uuid_x16_static( )
                booking_id = lt_booking_ids[ 1 ]
                room_type_id = lt_room_type_ids[ 1 ]
                room_id = lt_room_ids[ 1 ]
                room_count = 1
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt booking_details_id = cl_system_uuid=>create_uuid_x16_static( )
                booking_id = lt_booking_ids[ 2 ]
                room_type_id = lt_room_type_ids[ 2 ]
                room_id = lt_room_ids[ 2 ]
                room_count = 1
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt booking_details_id = cl_system_uuid=>create_uuid_x16_static( )
                booking_id = lt_booking_ids[ 3 ]
                room_type_id = lt_room_type_ids[ 3 ]
                room_id = lt_room_ids[ 3 ]
                room_count = 1
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )

              ( client = sy-mandt booking_details_id = cl_system_uuid=>create_uuid_x16_static( )
                booking_id = lt_booking_ids[ 4 ]
                room_type_id = lt_room_type_ids[ 4 ]
                room_id = lt_room_ids[ 4 ]
                room_count = 1
                created_at = lv_timestamp
                created_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_by = cl_abap_context_info=>get_user_technical_name( )
                last_changed_at = lv_timestamp
                local_last_changed_at = lv_timestamp )
            ).
          CATCH cx_uuid_error.
            out->write( 'Error generating booking details UUIDs' ).
            RETURN.
          CATCH cx_sy_itab_line_not_found.
            out->write( 'Error: Not enough rooms available for booking details' ).
            RETURN.
        ENDTRY.

        INSERT zsc_bookdet_v5 FROM TABLE @lt_booking_details.

        " Output results
        out->write( |Hotels created: { lines( lt_hotels ) }| ).
        out->write( |Room Types created: { lines( lt_room_types ) } (Standard, Double, Family, Deluxe)| ).
        out->write( |Rooms created: { lines( lt_rooms ) }| ).
        out->write( |  - Grand Palace Hotel: 12 rooms| ).
        out->write( |  - Luxury Beach Resort: 10 rooms| ).
        out->write( |  - Mountain View Lodge: 8 rooms| ).
        out->write( |  - City Business Hotel: 10 rooms| ).
        out->write( |Customers created: { lines( lt_customers ) }| ).
        out->write( |Bookings created: { lines( lt_bookings ) }| ).
        out->write( |Booking Details created: { lines( lt_booking_details ) }| ).
        out->write( '✅ Enhanced test data generation V5 completed successfully!' ).
        out->write( '🎯 All hotels now have multiple rooms with 4 room types!' ).
        out->write( '🏨 Perfect for testing Room Selection Value Help!' ).

      ENDMETHOD.

    ENDCLASS.
