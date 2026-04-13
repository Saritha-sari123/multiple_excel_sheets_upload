@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for XL Contact'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
dataClass: #MIXED,
sizeCategory: #S
}

define view entity ZSA_XL_CONTACT_I 
as select from ZSA_XL_CONTACT
association to parent ZSA_XL_UPLD_USER_I as _XLUser
on $projection.EndUser = _XLUser.EndUser
and $projection.FileId = _XLUser.FileId

{
    key end_user as EndUser,
    key file_id as FileId,
    key contact_id as ContactId,
    first_name as FirstName,
    middle_name as MiddleName,
    last_name as LastName,
    gender as Gender,
    dob as Dob,
    age as Age,
    phone_number as PhoneNumber,
    email as Email,
    active as Active,
    last_change_at as LastChangeAt,
    _XLUser
}
