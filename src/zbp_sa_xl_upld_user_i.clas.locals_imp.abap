CLASS lhc_XLUser DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR XLUser RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR XLUser RESULT result.
    METHODS uploadExcelData FOR MODIFY
      IMPORTING keys FOR ACTION XLUser~uploadExcelData RESULT result.
    METHODS FillFileStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR XLUser~FillFileStatus.

    METHODS FillSelectedStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR XLUser~FillSelectedStatus.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE XLUser.
*


    METHODS: delete_existing_data,
      replace_existing_data.
    METHODS:read_Excel_sheet
      IMPORTING iv_sheet_no      TYPE i
      RETURNING VALUE(rv_failed) TYPE abap_boolean.

    METHODS:upload_excel_contact_sheet
      RETURNING VALUE(rv_failed) TYPE abap_boolean.
    METHODS:upload_excel_student_sheet
      RETURNING VALUE(rv_failed) TYPE abap_boolean.

    METHODS : validate_excel_contact_header
      RETURNING VALUE(rv_failed) TYPE abap_boolean.
    METHODS : validate_excel_student_header
      RETURNING VALUE(rv_value) TYPE abap_boolean.

    METHODS:fill_excel_contact_header
      RETURNING VALUE(rv_failed) TYPE abap_boolean.
    METHODS:fill_excel_student_header
      RETURNING VALUE(rv_value) TYPE abap_boolean.
    METHODS: convert_date
      IMPORTING iv_datestr     TYPE string
      RETURNING VALUE(rv_date) TYPE zsa_xl_contact-dob.
    METHODS calculate_age
      IMPORTING iv_dob        TYPE zsa_xl_contact-age
      RETURNING VALUE(rv_age) TYPE zsa_xl_contact-age.
    METHODS fill_excel_contact_data
      RETURNING
        VALUE(r_result) TYPE abap_boolean.
    METHODS fill_excel_student_data
      RETURNING
        VALUE(r_result) TYPE abap_boolean.

    CONSTANTS:BEGIN OF lc_xl_contact_col_header,
                first_name   TYPE abap_compname VALUE 'FIRST NAME',
                middle_name  TYPE abap_compname VALUE 'MIDDLE NAME',
                last_name    TYPE abap_compname VALUE 'LAST NAME',
                gender       TYPE abap_compname VALUE 'GENDER',
                dob          TYPE abap_compname VALUE 'DATE OF BIRTH',
                phone_number TYPE abap_compname VALUE 'PHONE NUMBER',
                email        TYPE abap_compname VALUE 'EMAIL',
              END OF lC_XL_CONTACT_COL_HEADER.

    CONSTANTS:BEGIN OF lc_xl_student_col_header,
                first_name TYPE abap_compname VALUE 'FIRST NAME',
                gender     TYPE abap_compname VALUE 'GENDER',
                dob        TYPE abap_compname VALUE 'DATE OF BIRTH',
                doj        TYPE abap_compname VALUE 'DATE OF JOINING',
              END OF lC_XL_STUDENT_COL_HEADER.


    DATA: gt_keys         TYPE TABLE FOR ACTION IMPORT zsa_xl_upld_user_i\\XLUser~uploadExcelData,
          gt_file_entity  TYPE TABLE FOR READ RESULT zsa_xl_upld_user_i\\XLUser,
          gt_data_contact TYPE TABLE FOR CREATE zsa_xl_upld_user_i\_XLContact,
          gt_data_student TYPE TABLE FOR CREATE zsa_xl_upld_user_i\_XlStudent,
          gt_xl_contact   TYPE STANDARD TABLE OF zbp_sa_xl_upld_user_i=>gty_excel_contact,
          gt_xl_student   TYPE STANDARD TABLE OF zbp_sa_xl_upld_user_i=>gty_excel_student.



ENDCLASS.

CLASS lhc_XLUser IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.

    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name(  ).
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<lfs_entities>).
      APPEND CORRESPONDING #( <lfs_entities> ) TO mapped-xluser
      ASSIGNING FIELD-SYMBOL(<lfs_xluser>).
      <lfs_xluser>-EndUser = lv_user.
      IF <lfs_xluser>-FileId IS  INITIAL.
        TRY.

            <lfs_xluser>-FileId = cl_system_uuid=>create_uuid_x16_static(  ).
          CATCH cx_uuid_error.
        ENDTRY.
      ENDIF.
    ENDLOOP.



  ENDMETHOD.

  METHOD uploadExcelData.

*    TYPES: BEGIN OF gty_excel_contact,
*             first_name   TYPE string,
*             middle_name  TYPE string,
*             last_name    TYPE string,
*             gender       TYPE string,
*             dob          TYPE string,
*             phone_number TYPE string,
*             email        TYPE string,
*           END OF gty_excel_CONTACT.
*
*    TYPES :BEGIN OF gty_actual_contact,
*             contact_id   TYPE zsa_xl_contact-contact_id,
*             first_name   TYPE zsa_xl_contact-first_name,
*             middle_name  TYPE zsa_xl_contact-middle_name,
*             last_name    TYPE zsa_xl_contact-last_name,
*             gender       TYPE zsa_xl_contact-gender,
*             age          TYPE zsa_xl_contact-age,
*             phone_number TYPE zsa_xl_contact-phone_number,
*             email        TYPE zsa_xl_contact-email,
*             active       TYPE zsa_xl_contact-active,
*           END OF gty_ACTUAL_CONTACT.
*
*
*    TYPES:BEGIN OF gty_excel_student,
*            full_name TYPE string,
*            gender    TYPE string,
*            dob       TYPE string,
*            doj       TYPE string,
*          END OF gty_excel_student.
*
*    TYPES:BEGIN OF gty_actual_student,
*            student_id TYPE zsa_xl_student-student_id,
*            full_name  TYPE zsa_xl_student-full_name,
*            gender     TYPE zsa_xl_student-gender,
*            dob        TYPE zsa_xl_student-dob,
*            doj        TYPE zsa_xl_student-doj,
*            active     TYPE zsa_xl_student-active,
*          END OF gtY_ACTUAL_STUDENT.
*
*    DATA:gt_xl_contact TYPE STANDARD TABLE OF gty_excel_contact,
*         gt_xl_student TYPE STANDARD TABLE OF gty_excel_student.

    DATA : lv_message  TYPE msgtx.

    READ ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser
    ALL FIELDS WITH CORRESPONDING #( keys )
  RESULT gt_file_entity.

    DATA(lv_attachment) = gt_file_entity[ 1 ]-Attachment.
    IF lv_attachment IS INITIAL.
      APPEND VALUE #( %tky = gt_file_entity[ 1 ]-%tky ) TO failed-xluser.
      APPEND VALUE #(
      %tky = gt_file_entity[ 1 ]-%tky
      %msg = new_message_with_text(
             severity = if_abap_behv_message=>severity-information
             text = 'Select a file to Upload' )
            ) TO reported-xluser.
      RETURN.
    ENDIF.
    gt_keys = keys.


    "Upload Contact Sheet Data

    IF   upload_excel_contact_sheet(  ) = abap_true.
      APPEND VALUE #( %tky = gt_file_entity[ 1 ]-%tky ) TO failed-xluser.
      APPEND VALUE #(
      %tky = gt_file_entity[ 1 ]-%tky
      %state_area = 'Worng Format'
      %msg = new_message_with_text(
             severity = if_abap_behv_message=>severity-error
             text = 'Wrong format for Contact Data!!'  )
            ) TO reported-xluser.
      RETURN.

    ENDIF.

    "Upload Student Sheet Data

    IF   upload_excel_student_sheet(  ) = abap_true.
      APPEND VALUE #( %tky = gt_file_entity[ 1 ]-%tky ) TO failed-xluser.
      APPEND VALUE #(
      %tky = gt_file_entity[ 1 ]-%tky
      %state_area = 'Worng Format'
      %msg = new_message_with_text(
             severity = if_abap_behv_message=>severity-error
             text = 'Wrong format '  )
            ) TO reported-xluser.
      RETURN.

    ENDIF.



  ENDMETHOD.

  METHOD FillFileStatus.

    "read the entities to be modified
    READ ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser
    FIELDS ( EndUser FileId )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_user).

    "Update the file status
    LOOP AT lt_user INTO DATA(ls_user).
      MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
      ENTITY XLUser
      UPDATE FIELDS ( FileStatus )
      WITH VALUE #( (
      %tky =  ls_user-%tky
      %data-FileStatus = 'File Not Selected'
      %control-FileStatus = if_abap_behv=>mk-on
       )
       ).

    ENDLOOP.

  ENDMETHOD.

  METHOD FillSelectedStatus.
    gt_keys = CORRESPONDING #( keys ).
    delETE_existing_data(  ).
    "Update the File status
    READ ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_XLUser).
    LOOP AT lt_XLUser INTO DATA(ls_XLUser).
      MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
      ENTITY XLUser
      UPDATE FIELDS ( FileStatus )
      WITH VALUE #( (
      %tky  = ls_xluser-%tky
      %data-FileStatus = COND #(
                      WHEN ls_XLUser-Attachment IS INITIAL
                      THEN 'File is not Selected'
                      ELSE 'File is Selelcted' )
      %control-FileStatus = if_abap_behv=>mk-on
       ) ) .

    ENDLOOP.


  ENDMETHOD.

  METHOD delete_existing_data.

    READ ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser BY \_XLContact
    ALL FIELDS WITH CORRESPONDING #( gt_keys )
    RESULT DATA(lt_existing_contact).
    IF lt_existing_contact IS NOT INITIAL.

      MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
      ENTITY XLContact
      DELETE FROM VALUE #(
      FOR lwa_data_cont IN lt_existing_contact (
      %key = lwa_data_cont-%key
      %is_draft = lwa_data_cont-%is_draft ) ).
    ENDIF.

    "Deleting if student data exist if any
    READ ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser BY \_XlStudent
    ALL FIELDS WITH CORRESPONDING #( gt_keys )
 RESULT DATA(lt_existing_student).
    IF lt_existing_student IS NOT INITIAL.

      MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
      ENTITY XLStudent
      DELETE FROM VALUE #(
      FOR lwa_data_stud IN lt_existing_student (
      %key = lwa_data_stud-%key
      %is_draft = lwa_data_stud-%is_draft ) ).
    ENDIF.
  ENDMETHOD.

  METHOD fill_excel_contact_header.

  ENDMETHOD.

  METHOD fill_excel_student_header.

  ENDMETHOD.

  METHOD read_excel_sheet.
    DATA(lv_excel_content) = gt_file_entity[ 1 ]-Attachment.

    "move excel data to internal table
    DATA(lo_xlsx) = xco_cp_xlsx=>document->for_file_content(
    iv_file_content = lv_excel_content )->read_access(  ).

    "get no of work sheets in excel
    DATA(lt_worksheets) = lo_xlsx->get_workbook(  )->worksheet->all->get(  ).
    IF lines( lt_worksheets ) <> 2.
      rv_failed = abap_true.
      RETURN.
    ENDIF.


    DATA(lo_worksheet) = lo_xlsx->get_workbook(  )->worksheet->at_position( iv_sheet_no ).
    DATA(lo_selection_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(  )->get_pattern(  ).
*    DATA:gt_xl_contact TYPE STANDARD TABLE OF gty_excel_contact,
*         gt_xl_student TYPE STANDARD TABLE OF gty_excel_student.

    CASE iv_sheet_no.
      WHEN 1.
        DATA(lo_execute) = lo_worksheet->select(
        lo_selection_pattern  )->row_stream(  )->operation->write_to(
        REF #( gt_xl_contact ) ).


      WHEN 2.
        lo_execute = lo_worksheet->select(
            lo_selection_pattern  )->row_stream(  )->operation->write_to(
            REF #( gt_xl_student ) ).

    ENDCASE.
*    lo_execute->set_value_transformation( xco_cp_xlsx_read_access=>value_transformation->string_value )->if_xco_xlsx_ra_operation~execute.

  ENDMETHOD.

  METHOD replace_existing_data.
    "add new entry for contact (association)
    MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser CREATE BY \_XLContact
    AUTO FILL CID WITH gt_data_contact.

    "add new entry for student (association)
    MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser CREATE BY \_XlStudent
    AUTO FILL CID WITH gt_data_student.

    "modify the status
    MODIFY ENTITIES OF zsa_xl_upld_user_i IN LOCAL MODE
    ENTITY XLUser
    UPDATE FROM VALUE #(   (
    %tky = gt_file_entity[ 1 ]-%tky
    FileStatus = 'File Uploaded'
    %control-FileStatus = if_abap_behv=>mk-on ) ).



  ENDMETHOD.

  METHOD upload_excel_contact_sheet.

    rv_failed = abap_true.
    IF  read_excel_sheet( iv_sheet_no = '1' ) = abap_false.
      IF validate_excel_contact_header(  ) = abap_false.
        rv_failed = fill_excel_contact_data(  ).
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD upload_excel_student_sheet.
    rv_failed = read_excel_sheet( iv_sheet_no = '2' ) .
    CHECK rv_failed = abap_false.
    rv_failed = validate_excel_student_header(  ).
    rv_failed = fill_excel_student_data(  ).


  ENDMETHOD.

  METHOD validate_excel_contact_header.

  ENDMETHOD.

  METHOD validate_excel_student_header.

  ENDMETHOD.

  METHOD calculate_age.

    DATA(lv_today) = cl_abap_context_info=>get_system_date(  ).
    DATA(lv_age) = COND #(
    WHEN iv_dob IS INITIAL THEN 0
    ELSE lv_today(4) - iv_dob(4)  ).
    IF  lv_today+4(4) < iv_dob(4).
      lv_age -= 1.
    ENDIF.
    rv_age = lv_age.

  ENDMETHOD.

  METHOD convert_date.
    CHECK iv_datestr IS NOT INITIAL.
    DATA(lv_length)  = strlen( iv_datestr  ).
    CHECK lv_length >= 10.
    rv_date = |{ iv_datestr+6(4) }{ iv_datestr+3(2) }{ iv_datestr+0(2) }|.


  ENDMETHOD.


  METHOD fill_excel_contact_data.

  ENDMETHOD.


  METHOD fill_excel_student_data.

  ENDMETHOD.

ENDCLASS.
