CLASS zbp_sa_xl_upld_user_i DEFINITION PUBLIC ABSTRACT FINAL FOR BEHAVIOR OF zsa_xl_upld_user_i.

  TYPES: BEGIN OF gty_excel_contact,
           first_name   TYPE string,
           middle_name  TYPE string,
           last_name    TYPE string,
           gender       TYPE string,
           dob          TYPE string,
           phone_number TYPE string,
           email        TYPE string,
         END OF gty_excel_CONTACT.

  TYPES :BEGIN OF gty_actual_contact,
           contact_id   TYPE zsa_xl_contact-contact_id,
           first_name   TYPE zsa_xl_contact-first_name,
           middle_name  TYPE zsa_xl_contact-middle_name,
           last_name    TYPE zsa_xl_contact-last_name,
           gender       TYPE zsa_xl_contact-gender,
           age          TYPE zsa_xl_contact-age,
           phone_number TYPE zsa_xl_contact-phone_number,
           email        TYPE zsa_xl_contact-email,
           active       TYPE zsa_xl_contact-active,
         END OF gty_ACTUAL_CONTACT.


  TYPES:BEGIN OF gty_excel_student,
          full_name TYPE string,
          gender    TYPE string,
          dob       TYPE string,
          doj       TYPE string,
        END OF gty_excel_student.

  TYPES:BEGIN OF gty_actual_student,
          student_id TYPE zsa_xl_student-student_id,
          full_name  TYPE zsa_xl_student-full_name,
          gender     TYPE zsa_xl_student-gender,
          dob        TYPE zsa_xl_student-dob,
          doj        TYPE zsa_xl_student-doj,
          active     TYPE zsa_xl_student-active,
        END OF gtY_ACTUAL_STUDENT.


ENDCLASS.

CLASS zbp_sa_xl_upld_user_i IMPLEMENTATION.


ENDCLASS.
