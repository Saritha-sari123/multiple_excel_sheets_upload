@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection -XLStudent'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZSA_XL_STUDENT_C as projection on ZSA_XL_STUDENT_I
{
    key EndUser,
    key FileId,
    key StudentId,
    FullName,
    Gender,
    Dob,
    Doj,
    Active,
    LastChangedAt,
    /* Associations */
    _XLUser:redirected to parent ZSA_XL_UPLD_USER_C
}
