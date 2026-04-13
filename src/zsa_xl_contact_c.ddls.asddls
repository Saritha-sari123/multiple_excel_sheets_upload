@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection -XLContact'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZSA_XL_CONTACT_C as projection on ZSA_XL_CONTACT_I
{
    key EndUser,
    key FileId,
    key ContactId,
    FirstName,
    MiddleName,
    LastName,
    Gender,
    Dob,
    Age,
    PhoneNumber,
    Email,
    Active,
    LastChangeAt,
    /* Associations */
    _XLUser:redirected to parent ZSA_XL_UPLD_USER_C
}
