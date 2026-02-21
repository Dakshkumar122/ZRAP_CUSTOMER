*buffer class
CLASS lcl_data_buffer DEFINITION.
  PUBLIC SECTION.
    CLASS-DATA gt_create TYPE TABLE OF zrap_s_customer.
    CLASS-DATA gt_update TYPE TABLE OF zrap_s_customer.
    CLASS-DATA gt_delete TYPE TABLE OF zrap_t_customer.

ENDCLASS.









* HANDLER CLASS
CLASS lhc_Customer DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Customer RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Customer RESULT result.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Customer.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Customer.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Customer.

    METHODS read FOR READ
      IMPORTING keys FOR READ Customer RESULT result.

    METHODS lock FOR LOCK
      IMPORTING keys FOR LOCK Customer.

ENDCLASS.


* HANDLER CLASS IMPLEMNETATION
CLASS lhc_Customer IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD create.

DATA ls_customer TYPE zrap_s_customer.

*********** THIS CODE IS ALSO CORRECT *************
*  data(ls_entity) = entities[ 1 ].
*  lcl_data_buffer=>gt_create = CORRESPONDING #( entities ).
*********** THIS CODE IS ALSO CORRECT *************

  LOOP AT entities INTO DATA(ls_entity).

**************❌ VALIDATION: firstname blank hai?*****************
    IF ls_entity-firstname IS INITIAL.

*****************UI ko error dikhao*****************
      APPEND VALUE #(
        %cid = ls_entity-%cid
        %msg = new_message(
                 id   = 'ZRAP_C_MSG'          " message class
                 number = '001'         " message number
                 severity = if_abap_behv_message=>severity-error
                 v1 = 'name cannot be empty'               )
      ) TO reported-Customer.

*****************Save ko fail karo*************
      APPEND VALUE #(
        %cid = ls_entity-%cid
      ) TO failed-Customer.

      CONTINUE.
    ENDIF.

************Normal create flow*************
    ls_customer = CORRESPONDING #( ls_entity ).

*************Capital first name***************
    TRANSLATE ls_customer-firstname TO UPPER CASE.

    INSERT ls_customer INTO TABLE lcl_data_buffer=>gt_create.


  ENDLOOP.

  ENDMETHOD.

  METHOD update.

  DATA: ls_customer TYPE zrap_s_customer.
   SELECT *
      FROM zrap_t_customer
      FOR ALL ENTRIES IN @entities
      WHERE customerid = @entities-customerid
      INTO TABLE @DATA(lt_existing_customers).

    IF lt_existing_customers IS NOT INITIAL.

    LOOP AT entities INTO DATA(ls_entity).
     ls_customer = CORRESPONDING #(
             lt_existing_customers[
               customerid = ls_entity-customerid
             ]
           ).

        IF ls_entity-%control-firstname = if_abap_behv=>mk-on.
          ls_customer-firstname = ls_entity-firstname.
        ENDIF.

        IF ls_entity-%control-lastname = if_abap_behv=>mk-on.
          ls_customer-lastname = ls_entity-lastname.
        ENDIF.

        IF ls_entity-%control-title = if_abap_behv=>mk-on.
          ls_customer-title = ls_entity-title.
        ENDIF.

        IF ls_entity-%control-street = if_abap_behv=>mk-on.
          ls_customer-street = ls_entity-street.
        ENDIF.

        IF ls_entity-%control-postalcode = if_abap_behv=>mk-on.
          ls_customer-postalcode = ls_entity-postalcode.
        ENDIF.

        IF ls_entity-%control-city = if_abap_behv=>mk-on.
          ls_customer-city = ls_entity-city.
        ENDIF.

           IF ls_entity-%control-countrycode = if_abap_behv=>mk-on.
          ls_customer-countrycode = ls_entity-countrycode.
        ENDIF.

           IF ls_customer-city IS NOT INITIAL.
          TRANSLATE ls_customer-city TO UPPER CASE.
        ENDIF.

           INSERT ls_customer
          INTO TABLE lcl_data_buffer=>gt_update.

      ENDLOOP.

    ENDIF.

  ENDMETHOD.

  METHOD delete.
  DATA: ls_customer TYPE zrap_t_customer.

    CLEAR lcl_data_buffer=>gt_delete.

    LOOP AT keys INTO DATA(ls_key).

      SELECT SINGLE *
        FROM zrap_t_customer
        WHERE customerid = @ls_key-customerid
        INTO @DATA(ls_db).

      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      ls_customer = CORRESPONDING #( ls_db ).
      INSERT ls_customer INTO TABLE lcl_data_buffer=>gt_delete.

    ENDLOOP.
  ENDMETHOD.

  METHOD read.
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.

ENDCLASS.


* SAVER CLASS
CLASS lsc_ZI_CUSTOMER_CDS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.


* SAVER CLASS IMPLEMENTATION
CLASS lsc_ZI_CUSTOMER_CDS IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    DATA: lt_create_db TYPE TABLE OF zrap_s_customer,
          lt_update_db TYPE TABLE OF zrap_s_customer,
        lt_delete_db TYPE TABLE OF zrap_t_customer.
*  FOR CREATE
    IF lcl_data_buffer=>gt_create IS NOT INITIAL.
         lt_create_db = CORRESPONDING #( lcl_data_buffer=>gt_create ).
         INSERT zrap_t_customer FROM TABLE @lt_create_db.
    ENDIF.

* FOR UPDATE
    IF lcl_data_buffer=>gt_update IS NOT INITIAL.
         lt_update_db = CORRESPONDING #( lcl_data_buffer=>gt_update ).
         MODIFY zrap_t_customer FROM TABLE @lt_update_db.
    ENDIF.

* FOR DELETE
    IF lcl_data_buffer=>gt_delete IS NOT INITIAL.
         lt_delete_db = CORRESPONDING #( lcl_data_buffer=>gt_delete ).
         DELETE zrap_t_customer FROM TABLE @lt_delete_db.
    ENDIF.

  ENDMETHOD.

  METHOD cleanup.

  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
