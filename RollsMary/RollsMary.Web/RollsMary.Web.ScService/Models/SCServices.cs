using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using SCService.Service;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Text;
using System.Web;

namespace SCService.Models
{
    public class SCServices
    {

        public static string Encrypt(string publicKey, string plainText)
        {

            CspParameters cspParams = new CspParameters { ProviderType = 24 };
            RSACryptoServiceProvider rsaProvider = new RSACryptoServiceProvider(cspParams);

            rsaProvider.ImportCspBlob(Convert.FromBase64String(publicKey));

            byte[] plainBytes = Encoding.UTF8.GetBytes(plainText);
            byte[] encryptedBytes = rsaProvider.Encrypt(plainBytes, false);

            return Convert.ToBase64String(encryptedBytes);

        }

        public static VerifyResult GetRollsMaryWithIVR(string wRequestID, string wOneTimePassword, string sys_source, string ivrPassword, int retryCount, Guid scRequestId)
        {
            string publicKey = "";

            if (sys_source == "TG")
            {
                publicKey = "BgIAAACkAABSU0ExAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gqw==";
            }
            if (sys_source == "SUN")
            {
                publicKey = "BgIAAACkAABSU0ExAAQAAAEAAQCppNwfjHACWUP+UEAZ59EUgJp/8YrB/99hq7avhSCvcAK8LKuY0HxyScGLbOa+ezfY8S2RwGKFmBYQVV+BF60en8+dDqS2Dm4YeuvOP7REyjdxux8sDTI+xO6aPA1HmKgLl1P/uScRvpIAb7Bu0748Usuii9P4h26vOcJviU6goQ==";
            }
            if (sys_source == "SUNTRIP")
            {
                publicKey = "BgIAAACkAABSU0ExAAQAAAEAAQBHpmHGiJOnYAdxpvGJOEYw39WQwHFWtjAlEki+qS9KmDuaF/K4blZHpN3Woa9Q9YQgqF5XPon+J63Kdwpa8PDOy8m1z3u8NhToOJ7A4p8yMAhC+DBSaOcAMIhqCtfQsyiIN5sSQEUDRs5Qb1NnovD1W4nJn4BrblZ0ibXSnr6gqw==";
         
            }

            wOneTimePassword = Encrypt(publicKey, wOneTimePassword);
            string wIVRPassword = Encrypt(publicKey, ivrPassword);

            wOneTimePassword = wOneTimePassword.Replace("+", "%2B");
            wIVRPassword = wIVRPassword.Replace("+", "%2B");

            string URL = "http://" + ConfigurationManager.AppSettings["rollsMaryApi"] + "/ApiSC/v1/SetVerifyAllPass/?";

            //pData: { "license_key":"9cca66dc-7539-40b0-b2e2-e980c5402a5e","data":[{"wAgentCodeIn":"1000010188","wAmount":"1","wCurrCode":"HKD","wCompNo":"10","wDesc":"Testing","wGUID":"1552232"}]}

            string wLicenseKey = "";

            if (sys_source == "TG")
            {
                wLicenseKey = "9cca66dc-7539-40b0-b2e2-e980c5402a5e";
            }
            else if (sys_source == "SUN")
            {
                wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
            }
            else if (sys_source == "SUNTRIP")
            {
                wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
                //wIVRPassword = "";  //remove ivrpassword
            }

            AllPassRequestM requestM = new AllPassRequestM();
            requestM.license_key = wLicenseKey;
            requestM.sys_source = sys_source;
            requestM.sys_function = "CHECKING";
            requestM.wRequestID = wRequestID;
            requestM.wOneTimePassword = wOneTimePassword;
            requestM.wIVRPassword = wIVRPassword;

            //var postData = @"pData={""license_key"":""" + wLicenseKey + @""",";
            //postData += @"""data"":[{""wRequestID"":""" + wRequestID + @""",";
            //postData += @"""wOneTimePassword"":""" + wOneTimePassword + @""",";
            //postData += @"""wIVRPassword"":""" + wIVRPassword + @"""}]}";

            string json = JsonConvert.SerializeObject(requestM);

            var postData = @"pData=" + json;

            URL += postData;

            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";
            // Create POST data and convert it to a byte array.
            byte[] byteArray = Encoding.UTF8.GetBytes(postData);
            // Set the ContentType property of the WebRequest.
            request.ContentType = "application/x-www-form-urlencoded;charset=utf-8";
            // Set the ContentLength property of the WebRequest.
            request.ContentLength = byteArray.Length;
            // Get the request stream.
            Stream dataStream = request.GetRequestStream();
            // Write the data to the request stream.
            dataStream.Write(byteArray, 0, byteArray.Length);
            // Close the Stream object.
            dataStream.Close();

            VerifyResult VerifyResult = new VerifyResult();

            String responseFromServer = "";

            try
            {
                // Get the response.
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                responseFromServer = reader.ReadToEnd();

                VerifyResult = (VerifyResult)JsonConvert.DeserializeObject(responseFromServer, typeof(VerifyResult));

                //VerifyResult.scMsgNo = VerifyResult.wMsgNo;
                //VerifyResult.scMsg = VerifyResult.wMsg;

                VerifyResult.scMsgNo = Lookup.RequestSuccess;
                VerifyResult.scMsg = "Request RollsMary Success";

                reader.Close();
                dataStream.Close();
                response.Close();

                //insert log
                JObject obj = JObject.Parse(responseFromServer);
                
                log log = new log();
                log.scRequestId = scRequestId;
                log.requestId = requestM.wRequestID;
                log.sys_source = requestM.sys_source;
                log.sys_function = requestM.sys_function;
                log.requestUrl = URL;
                log.parameter = json;
                log.lastReturn = responseFromServer;
                log.retryCount = retryCount;
                log.exceptionMessage = "-";

                DefaultDTO<bool> result = Dbservice.insertLog(log);

                return VerifyResult;
            }
            catch (Exception e)
            {
                VerifyResult.scMsgNo = Lookup.RequestException;
                VerifyResult.scMsg = e.Message;

                int retry = retryCount + 1;

                log log = new log();
                log.scRequestId = scRequestId;
                log.requestId = requestM.wRequestID;
                log.sys_source = requestM.sys_source;
                log.sys_function = requestM.sys_function;
                log.requestUrl = URL;
                log.parameter = json;
                log.lastReturn = responseFromServer;
                log.retryCount = retryCount;
                log.exceptionMessage = e.Message;

                DefaultDTO<bool> result = Dbservice.insertLog(log);

                if (retry <= 3)
                {
                    VerifyResult = GetRollsMaryWithIVR(wRequestID, wOneTimePassword, sys_source, ivrPassword, retry, scRequestId);
                }
                else
                {               
                    Dbservice.sendExceptionEmail(log);
                }
                return VerifyResult;
            }
        }
        public static string sendNotify(VerifyResult verifyResult)
        {
            string URL = ConfigurationManager.AppSettings["notifyApi"] + "/suncitygroup/transfer/notify";



            string json = JsonConvert.SerializeObject(verifyResult, Newtonsoft.Json.Formatting.None,
                            new JsonSerializerSettings
                            {
                                NullValueHandling = NullValueHandling.Ignore
                            });

            //var postData = json;

            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";
            // Create POST data and convert it to a byte array.
            byte[] byteArray = Encoding.UTF8.GetBytes(json);
            // Set the ContentType property of the WebRequest.
            request.ContentType = "application/json;charset=UTF-8";

            request.Accept = "application/vnd.suncitygroup.v1.0+json";
            // Set the ContentLength property of the WebRequest.
            request.ContentLength = byteArray.Length;
            // Get the request stream.
            Stream dataStream = request.GetRequestStream();
            // Write the data to the request stream.
            dataStream.Write(byteArray, 0, byteArray.Length);
            // Close the Stream object.
            dataStream.Close();

            String responseFromServer = "";

            try
            {
                // Get the response.
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                responseFromServer = reader.ReadToEnd();

                reader.Close();
                dataStream.Close();
                response.Close();

                return responseFromServer;
            }
            catch (Exception e)
            {
                string exMsg = @"{scMsgNo:""" + Lookup.RequestException + @""",scMsg:""" + e.Message + @"""}";

                return exMsg;
            }
        }

        public static RemainTimeM GetRequestIDRemainTime(string RequestId, string sys_source)
        {
            string URL = "";

            string json = "";

            RemainTimeM RemainTimeM = new RemainTimeM();

            try
            {

                if (sys_source == "TG") //存卡
                {
                    URL = "http://" + ConfigurationManager.AppSettings["rollsMaryRemainTimeTG"] + "/apiTG/v1/GetRequestIDRemainTime";

                    RemainTimePostM postM = new RemainTimePostM();
                    postM.RequestID = RequestId;

                    json = JsonConvert.SerializeObject(postM);
                }
                else if (sys_source == "SUN")
                {
                    URL = "http://" + ConfigurationManager.AppSettings["rollsMaryRemainTimeSUN"] + "/apiSC/v1/GetRequestIDRemainTime";

                    //json = JsonConvert.SerializeObject(RequestId, Newtonsoft.Json.Formatting.None,  
                    //        new JsonSerializerSettings
                    //        {
                    //            NullValueHandling = NullValueHandling.Ignore
                    //        });

                    RemainTimePostM postM = new RemainTimePostM();
                    postM.RequestID = RequestId;

                    json = JsonConvert.SerializeObject(postM);
                }
                else if (sys_source == "SUNTRIP")  //積分消費 跟TG (1.1a)
                {
                    URL = "http://" + ConfigurationManager.AppSettings["rollsMaryRemainTimeTG"] + "/apiTG/v1/GetRequestIDRemainTime"; 

                    RemainTimePostM postM = new RemainTimePostM();
                    postM.RequestID = RequestId;

                    json = JsonConvert.SerializeObject(postM);
                }

                var postData = json;

                var request = (HttpWebRequest)WebRequest.Create(URL);

                request.Method = "POST";
                // Create POST data and convert it to a byte array.
                byte[] byteArray = Encoding.UTF8.GetBytes(postData);
                // Set the ContentType property of the WebRequest.

                //request.ContentType = "application/x-www-form-urlencoded;charset=utf-8";
                request.ContentType = "application/json;charset=utf-8";

                // Set the ContentLength property of the WebRequest.
                request.ContentLength = byteArray.Length;
                // Get the request stream.
                Stream dataStream = request.GetRequestStream();
                // Write the data to the request stream.
                dataStream.Write(byteArray, 0, byteArray.Length);
                // Close the Stream object.
                dataStream.Close();

                String responseFromServer = "";

                // Get the response.
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                responseFromServer = reader.ReadToEnd();

                RemainTimeM = (RemainTimeM)JsonConvert.DeserializeObject(responseFromServer, typeof(RemainTimeM));

                reader.Close();
                dataStream.Close();
                response.Close();

                return RemainTimeM;
            }
            catch (Exception e)
            {
                //string exMsg = @"{scMsgNo:""" + Lookup.RequestException + @""",scMsg:""" + e.Message + @"""}";

                return RemainTimeM;
            }
        }

        //resend msg
        public static VerifyResult SetResetOTP(string wRequestID, string sys_source)
        {

            string URL = "http://" + ConfigurationManager.AppSettings["rollsMaryApi"] + "/ApiSC/v1/SetResetOTP/?";

            string wLicenseKey = "";

            if (sys_source == "TG") //存卡 
            {
                wLicenseKey = "9cca66dc-7539-40b0-b2e2-e980c5402a5e";
            }
            else if (sys_source == "SUN")
            {
                wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
            }
            else if (sys_source == "SUNTRIP") //積分
            {
                wLicenseKey = "cc944270-fa49-404b-b602-1473f6e117dd";
            }

            ResetOTPPostM requestM = new ResetOTPPostM();
            requestM.license_key = wLicenseKey;
            requestM.sys_source = sys_source;
            requestM.wRequestID = wRequestID;

            string json = JsonConvert.SerializeObject(requestM);

            var postData = @"pData=" + json;

            URL += postData;

            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";
            // Create POST data and convert it to a byte array.
            byte[] byteArray = Encoding.UTF8.GetBytes(postData);
            // Set the ContentType property of the WebRequest.
            request.ContentType = "application/x-www-form-urlencoded;charset=utf-8";
            // Set the ContentLength property of the WebRequest.
            request.ContentLength = byteArray.Length;
            // Get the request stream.
            Stream dataStream = request.GetRequestStream();
            // Write the data to the request stream.
            dataStream.Write(byteArray, 0, byteArray.Length);
            // Close the Stream object.
            dataStream.Close();

            VerifyResult VerifyResult = new VerifyResult();

            try
            {
                // Get the response.
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                String responseFromServer = reader.ReadToEnd();

                VerifyResult = (VerifyResult)JsonConvert.DeserializeObject(responseFromServer, typeof(VerifyResult));

                //VerifyResult.scMsgNo = VerifyResult.wMsgNo;
                //VerifyResult.scMsg = VerifyResult.wMsg;

                VerifyResult.scMsgNo = Lookup.RequestSuccess;
                VerifyResult.scMsg = "Request RollsMary Success";

                reader.Close();
                dataStream.Close();
                response.Close();

                return VerifyResult;
            }
            catch (Exception e)
            {
                VerifyResult.scMsgNo = Lookup.RequestException;
                VerifyResult.scMsg = e.Message;

                return VerifyResult;
            }
        }

        //Reset Agent Lock
        public static ResetAgentLockResult SetResetAgentLock(ResetAgentLockPostM postM)
        {
            string URL = "http://" + ConfigurationManager.AppSettings["rollsMaryApi"] + "/ApiSC/v1/SetResetAgentLock/?";

            ResetAgentLockPostM requestM = new ResetAgentLockPostM();
            requestM.agent_codein = postM.agent_codein;
            requestM.agent_codein_auth = postM.agent_codein_auth;

            string json = JsonConvert.SerializeObject(requestM);

            var postData = @"pData=" + json;

            URL += postData;

            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";
            // Create POST data and convert it to a byte array.
            byte[] byteArray = Encoding.UTF8.GetBytes(postData);
            // Set the ContentType property of the WebRequest.
            request.ContentType = "application/x-www-form-urlencoded;charset=utf-8";
            // Set the ContentLength property of the WebRequest.
            request.ContentLength = byteArray.Length;
            // Get the request stream.
            Stream dataStream = request.GetRequestStream();
            // Write the data to the request stream.
            dataStream.Write(byteArray, 0, byteArray.Length);
            // Close the Stream object.
            dataStream.Close();

            ResetAgentLockResult VerifyResult = new ResetAgentLockResult();

            try
            {
                // Get the response.
                WebResponse response = request.GetResponse();

                dataStream = response.GetResponseStream();

                StreamReader reader = new StreamReader(dataStream, Encoding.UTF8, true);

                String responseFromServer = reader.ReadToEnd();

                VerifyResult = (ResetAgentLockResult)JsonConvert.DeserializeObject(responseFromServer, typeof(ResetAgentLockResult));

                //VerifyResult.scMsgNo = VerifyResult.wMsgNo;
                //VerifyResult.scMsg = VerifyResult.wMsg;

                VerifyResult.scMsgNo = Lookup.RequestSuccess;
                VerifyResult.scMsg = "Request RollsMary Success";

                reader.Close();
                dataStream.Close();
                response.Close();

                return VerifyResult;
            }
            catch (Exception e)
            {
                VerifyResult.scMsgNo = Lookup.RequestException;
                VerifyResult.scMsg = e.Message;

                return VerifyResult;
            }
        }
    }
}