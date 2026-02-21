@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view for customer'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_CUSTOMER_CDS as select from zrap_t_customer
{
    key customerid as Customerid,
    firstname as Firstname,
    lastname as Lastname,
    title as Title,
    street as Street,
    postalcode as Postalcode,
    city as City,
    countrycode as Countrycode
}
