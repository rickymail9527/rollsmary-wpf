using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using SCService.Models;
using SCService.Service;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Web.Http;
using static SCService.Models.RequestM;

namespace SCService.Controllers.Api
{
    public class SetRequestIDController : ApiController
    {
        //public const string SCLink = "http://localhost:36643/Customer/Input?requestId=";

        //public const string SCLink = "http://intranet2.suncity-group.com/SC/Customer/Input?requestId=";

        public string SCLink = "https://iapplication.suncity-group.com/" + ConfigurationManager.AppSettings["subFolder"] +  "/Customer/Input?requestId=";

        [HttpPost]
        public IHttpActionResult SetRequestID()
        {
            HttpContent content = Request.Content;
            string body = content.ReadAsStringAsync().Result;

            RequestM RequestM = JsonConvert.DeserializeObject<RequestM>(body);

            string rfailURL = RequestM.failURL;
            string rsuccessURL = RequestM.successURL;
            
            RequestM.failURL = "";
            RequestM.successURL = "";

            //string returnJson = GetRollsMary(RequestM.license_key, RequestM.sys_source, RequestM.sys_function, RequestM.agentcodein, RequestM.agentcodein_auth, RequestM.dial_code, RequestM.tel, RequestM.guid, RequestM.SUN_SetTransferCentre_Data);

            Guid scRequestId = Guid.NewGuid();

            string returnJson = GetRollsMary(RequestM,0,scRequestId);
      
            if (returnJson != null)
            {             
                JObject obj = JObject.Parse(returnJson);

                string RequestID = (string)obj["RequestID"];
                string verify_digits = (string)obj["verify_digits"];

                string scMsgNo = (string)obj["scMsgNo"];

                if(scMsgNo == Lookup.RequestException) //call API Fail
                {
                    return Ok(JObject.Parse(returnJson));
                }

                if (RequestID == "0")
                {
                    returnJson = returnJson.Remove(returnJson.Length - 1);

                    returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL +  @""",""scMsgNo"":""" + Lookup.RecordAlreadyExist + @""",scMsg:""Record Already Exist""}";
                }
                else
                {
                    string failUrl = System.Web.HttpUtility.UrlEncode(rfailURL);
                    string successUrl = System.Web.HttpUtility.UrlEncode(rsuccessURL);

                    string remark = System.Web.HttpUtility.UrlEncode(RequestM.scRemark);

                    returnJson = returnJson.Remove(returnJson.Length - 1);

                    if (!string.IsNullOrEmpty(verify_digits))
                    {
                        if (!string.IsNullOrEmpty(RequestM.lang_code))
                        {
                            if (!string.IsNullOrEmpty(remark))
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&lang_code=" + RequestM.lang_code + @"&verify_digits=" + verify_digits + @"&scRemark=" + remark + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                            else
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&lang_code=" + RequestM.lang_code + @"&verify_digits=" + verify_digits + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                        }
                        else
                        {
                            if (!string.IsNullOrEmpty(remark))
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&verify_digits=" + verify_digits + @"&scRemark=" + remark + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                            else
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&verify_digits=" + verify_digits + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                        }                              
                    }
                    else
                    {
                        if (!string.IsNullOrEmpty(RequestM.lang_code))
                        {
                            if (!string.IsNullOrEmpty(remark))
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&lang_code=" + RequestM.lang_code + @"&scRemark=" + remark + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                            else
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&lang_code=" + RequestM.lang_code + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                        }
                        else
                        {
                            if (!string.IsNullOrEmpty(remark))
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&scRemark=" + remark + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                            else
                            {
                                returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RequestSuccess + @""",scMsg:""Request RollsMary Success"",scLink:""" + SCLink + RequestID + @"&sys_source=" + RequestM.sys_source + @"&failurl=" + failUrl + @"&successurl=" + successUrl + @"""}";
                            }
                        }                         
                    }
                }
                return Ok(JObject.Parse(returnJson));
            }
            return Ok(JObject.Parse(@"{scMsgNo:""" + Lookup.RollsMaryNoResponse + @""",scMsg:""RollsMary No Response""}")); 
        }



        //public string GetRollsMary(string license_key, string sys_source, string sys_function, string agentcodein, string agentcodein_auth, string dial_code, string tel,string guid,List<SUN_SetTransferCentre_DataM> SUN_SetTransferCentre_Data )
        public string GetRollsMary(RequestM RequestM,int retryCount,Guid scRequestId)
        {           
            string URL = "http://" + ConfigurationManager.AppSettings["rollsMaryApi"] + "/ApiSC/v1/SetRequestID/?";

            //pData: { "license_key":"9cca66dc-7539-40b0-b2e2-e980c5402a5e","data":[{"wAgentCodeIn":"1000010188","wAmount":"1","wCurrCode":"HKD","wCompNo":"10","wDesc":"Testing","wGUID":"1552232"}]}

            string json = JsonConvert.SerializeObject(RequestM, Newtonsoft.Json.Formatting.None,
                            new JsonSerializerSettings
                            {
                                NullValueHandling = NullValueHandling.Ignore
                            });

            var postData = @"pData=" + json;

            //var postData = @"pData={""license_key"":""" + license_key + @""",";
            //postData += @"""data"":[{""sys_source"":""" + sys_source + @""",";
            //postData += @"""sys_function"":""" + sys_function + @""",";
            //postData += @"""agentcodein"":""" + agentcodein + @""",";
            //postData += @"""agentcodein_auth"":""" + agentcodein_auth + @""",";
            //postData += @"""dial_code"":""" + dial_code + @""",";
            //postData += @"""tel"":""" + tel + @""",";
            //postData += @"""guid"":""" + guid + @""",";
            //postData += @"""SUN_SetTransferCentre_Data"":""" + SUN_SetTransferCentre_Data + @"""}]}";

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

                //insert log
                JObject obj = JObject.Parse(responseFromServer);

                string RequestID = (string)obj["RequestID"];

                log log = new log();
                log.scRequestId = scRequestId;
                log.requestId = RequestID;
                log.sys_source = RequestM.sys_source;
                log.sys_function = RequestM.sys_function;
                log.requestUrl = URL;
                log.parameter = json;
                log.lastReturn = responseFromServer;
                log.retryCount = retryCount;
                log.exceptionMessage = "-";

                DefaultDTO<bool> result = Dbservice.insertLog(log);
          
                return responseFromServer;

            }
            catch (Exception e)
            {
                string exMsg = @"{scMsgNo:""" + Lookup.RequestException + @""",scMsg:""" + e.Message + @"""}";

                int retry = retryCount + 1;

                log log = new log();
                log.scRequestId = scRequestId;
                log.requestId = "-";
                log.sys_source = RequestM.sys_source;
                log.sys_function = RequestM.sys_function;
                log.requestUrl = URL;
                log.parameter = json;
                log.lastReturn = responseFromServer;
                log.retryCount = retryCount;
                log.exceptionMessage = e.Message;

                DefaultDTO<bool> result = Dbservice.insertLog(log);

                if (retry <= 3)
                {
                    exMsg = GetRollsMary(RequestM, retry, scRequestId);
                }
                else {           
                    Dbservice.sendExceptionEmail(log);
                }                                             
                return exMsg;
            }
        }
    }
}
