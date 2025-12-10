@isTest
public class MockHttpResponseSaasquatchUsers implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"id":"C_0033600001Z9h4YAAR","accountId":"C_0013600001tDxeIAAS","firstName":"Aaron","lastName":"Yager","lastInitial":"Y","referralCode":"AARONYAGER","referralCodes":{"classic":"AARONYAGER","9876":"AARONYAGER3","referrals":"AARONYAGER2"},"imageUrl":"","email":"ayager@hrblock.com","cookieId":null,"paymentProviderId":null,"locale":"en_US","referable":true,"firstSeenIP":null,"lastSeenIP":null,"dateCreated":1568627693631,"emailHash":"2d64f125971173ec52a1d95dbd11a583","referralSource":"UNKNOWN","shareLinks":{"shareLink":"http://brdeye.co/mvf2piy","facebookShareLink":"http://brdeye.co/mmf2piy","twitterShareLink":"http://brdeye.co/mRf2piy","emailShareLink":"http://brdeye.co/mLf2piy","linkedinShareLink":"http://brdeye.co/m6f2piy","mobileShareLink":"http://brdeye.co/mef2piy","mobileFacebookShareLink":"http://brdeye.co/mnf2piy","mobileTwitterShareLink":"http://brdeye.co/mCf2piy","mobileEmailShareLink":"http://brdeye.co/mEf2piy","EMBED":{"shareLink":"http://brdeye.co/mQf2piy","facebookShareLink":"http://brdeye.co/mwf2piy","twitterShareLink":"http://brdeye.co/mcf2piy","emailShareLink":"http://brdeye.co/mJf2piy","linkedinShareLink":"http://brdeye.co/mHf2piy"},"POPUP":{"shareLink":"http://brdeye.co/m5f2piy","facebookShareLink":"http://brdeye.co/m9f2piy","twitterShareLink":"http://brdeye.co/mMf2piy","emailShareLink":"http://brdeye.co/mof2piy","linkedinShareLink":"http://brdeye.co/m7f2piy"},"HOSTED":{"shareLink":"http://brdeye.co/mtf2piy","facebookShareLink":"http://brdeye.co/muf2piy","twitterShareLink":"http://brdeye.co/mSf2piy","emailShareLink":"http://brdeye.co/mlf2piy","linkedinShareLink":"http://brdeye.co/mYf2piy"},"MOBILE":{"shareLink":"http://brdeye.co/mef2piy","facebookShareLink":"http://brdeye.co/mnf2piy","twitterShareLink":"http://brdeye.co/mCf2piy","emailShareLink":"http://brdeye.co/mEf2piy","linkedinShareLink":"http://brdeye.co/m3f2piy"},"EMAIL":{"shareLink":"http://brdeye.co/mPf2piy","facebookShareLink":"http://brdeye.co/mTf2piy","twitterShareLink":"http://brdeye.co/mGf2piy","emailShareLink":"http://brdeye.co/mbf2piy","linkedinShareLink":"http://brdeye.co/m1f2piy"}},"customFields":{},"segments":[],"referredBy":{"isConverted":false,"code":null,"newlyReferred":false,"referredReward":null},"referredByCodes":[]}');
        res.setStatusCode(200);
              
        return res;
    }
}