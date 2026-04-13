@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection for XLUser'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZSA_XL_UPLD_USER_C
  provider contract transactional_query as projection on ZSA_XL_UPLD_USER_I
{
    key EndUser,
    key FileId,
    FileStatus,
    @Semantics.largeObject:
    {
    mimeType: 'Mimetype',
    fileName: 'Filename',
    acceptableMimeTypes: [ 
    'application/vnd.ms_excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' ],
    contentDispositionPreference: #INLINE
    }
     Attachment,
    Mimetype,
    Filename,
    LastChangedAt,
    /* Associations */
    _XLContact: redirected to composition child ZSA_XL_CONTACT_C ,
    _XlStudent: redirected to composition child ZSA_XL_STUDENT_C
}
