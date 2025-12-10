@isTest
public class MockHttpResponseUsageVf implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('[{"accountNumber":"149097601504612","sfdcId":"0013600001lZMxtAAG","accountName":"Smiley Dental","webchatInitiated":1,"customerSent":13,"businessSentWeb":1,"businessSentMob":14},{"accountNumber":"153609265461999","sfdcId":"0013600001tDdTq","accountName":"Noel Furniture","webchatInitiated":1,"customerSent":1,"businessSentWeb":2,"businessSentMob":0},{"accountNumber":"146654155638376","sfdcId":"0013600000Pi562AAB","accountName":"McGuire Group","webchatInitiated":1,"customerSent":2,"businessSentWeb":2,"businessSentMob":0},{"accountNumber":"153806182854231","sfdcId":"0013600001votcm","accountName":"LodeStar Inspection Services, LLC","webchatInitiated":1,"customerSent":3,"businessSentWeb":1,"businessSentMob":3},{"accountNumber":"152339271093792","sfdcId":"0013600001hom3M","accountName":"Park View Dental","webchatInitiated":1,"customerSent":0,"businessSentWeb":1,"businessSentMob":0},{"accountNumber":"150463424442350","sfdcId":"00136000016Oo6MAAS","accountName":"SkinSpaMed","webchatInitiated":3,"customerSent":1,"businessSentWeb":3,"businessSentMob":2},{"accountNumber":"149823276178763","sfdcId":"00136000018FanuAAC","accountName":"Oral Hygiene Dental","webchatInitiated":0,"customerSent":1,"businessSentWeb":0,"businessSentMob":0},{"accountNumber":"152641240110516","sfdcId":"0013600001kfEIz","accountName":"daily DENTAL & bracesbar","webchatInitiated":0,"customerSent":6,"businessSentWeb":6,"businessSentMob":0},{"accountNumber":"152088638508418","sfdcId":"0013600001eT6Yc","accountName":"Main Street Heating & Cooling","webchatInitiated":1,"customerSent":3,"businessSentWeb":3,"businessSentMob":1},{"accountNumber":"153911868801702","sfdcId":"0013600000shJKL","accountName":"Next Star Productions","webchatInitiated":2,"customerSent":5,"businessSentWeb":2,"businessSentMob":3}]');
        res.setStatusCode(200);
              
        return res;
    }
}