@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface entity for XL_User'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
serviceQuality: #X,
dataClass: #MIXED,
sizeCategory: #S
}
define root view entity ZSA_XL_UPLD_USER_I 
as select from ZSA_XL_UPLD_USER

composition[1..*] of zsa_Xl_contact_I as _XLContact 
composition[1..*] of zsa_xl_student_I as _XlStudent


{
    key end_user as EndUser,
    key file_id as FileId,
    file_status as FileStatus,
    attachment as Attachment,
    mimetype as Mimetype,
    filename as Filename,
    @Semantics.systemDateTime.lastChangedAt: true
    last_changed_at as LastChangedAt,
    _XLContact ,
    _XlStudent
}
