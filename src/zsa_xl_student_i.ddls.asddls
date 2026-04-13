@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for XL Student'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZSA_XL_STUDENT_I 
as select from zsa_xl_student
association to  parent ZSA_XL_UPLD_USER_I as _XLUser
on $projection.EndUser = _XLUser.EndUser
and $projection.FileId = _XLUser.FileId
{
    key end_user as EndUser,
    key file_id as FileId,
    key student_id as StudentId,
    full_name as FullName,
    gender as Gender,
    dob as Dob,
    doj as Doj,
    active as Active,
    last_changed_at as LastChangedAt,
    _XLUser
}
