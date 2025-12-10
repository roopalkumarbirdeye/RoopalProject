public class SelectProductCalloutHelperMock implements HttpCalloutMock {
    
    // Implement this interface method
    public HTTPResponse respond(HTTPRequest request) {
        // Create a fake response
        
        String responseXML = '';
        string sessionBody = '<?xml version="1.0" encoding="utf-8"?>' +
            '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/"' +
            'xmlns="urn:partner.soap.sforce.com"' +
            'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">' +
            '<soapenv:Body>' +
            '<loginResponse>' +
            '<result>' +
            '<userInfo>' +
            '<!-- ... -->' +
            '</userInfo>' +
            '</result>' +
            '</loginResponse>' +
            '</soapenv:Body>' +
            '</soapenv:Envelope>';
        
        String strXML = '<?xml version="1.0" encoding="UTF-8"?><coupon href="https://dev-birdeye.recurly.com/v2/coupons/d_400"><redemptions href="https://dev-birdeye.recurly.com/v2/coupons/d_400/redemptions" /><coupon_code>d_400</coupon_code><name>SMB Standard Annual</name><state>redeemable</state><description></description><discount_type>dollars</discount_type><discount_in_cents><USD type="integer">40000</USD></discount_in_cents><invoice_description></invoice_description><redeem_by_date nil="nil"></redeem_by_date><single_use type="boolean">false</single_use><applies_for_months nil="nil"></applies_for_months><max_redemptions nil="nil"></max_redemptions><applies_to_all_plans type="boolean">true</applies_to_all_plans><created_at type="datetime">2018-04-20T19:09:50Z</created_at><updated_at type="datetime">2019-06-27T07:53:04Z</updated_at><deleted_at nil="nil"></deleted_at><duration>forever</duration><temporal_unit nil="nil"></temporal_unit><temporal_amount nil="nil"></temporal_amount><applies_to_non_plan_charges type="boolean">false</applies_to_non_plan_charges><redemption_resource>account</redemption_resource><max_redemptions_per_account nil="nil"></max_redemptions_per_account><coupon_type>single_code</coupon_type><id type="integer">2461917113443021615</id><plan_codes type="array"><plan_code>smb_standard_annual</plan_code></plan_codes><a name="redeem" href="https://dev-birdeye.recurly.com/v2/coupons/d_400/redeem" method="post" /></coupon>';
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setBody(strXML);
        response.setStatusCode(200);
        return response; 
    }
}