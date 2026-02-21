@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'projection for customer'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_CUSTOMER_CDS 
provider contract transactional_query
as projection on ZI_CUSTOMER_CDS
{
    key Customerid,
    Firstname,
    Lastname,
    Title,
    Street,
    Postalcode,
    City,
    Countrycode
}
