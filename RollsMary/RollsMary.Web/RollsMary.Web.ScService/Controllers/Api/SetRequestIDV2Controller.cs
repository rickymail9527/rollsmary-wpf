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
    public class SetRequestIDV2Controller : ApiController
    {
        public string SCLink = "https://iapplication.suncity-group.com/" + ConfigurationManager.AppSettings["subFolder"] + "/Customer/Input?requestId=";

        [HttpPost]
        public IHttpActionResult SetRequestIDV2()
        {
            HttpContent content = Request.Content;
            string body = content.ReadAsStringAsync().Result;

            RequestM RequestM = JsonConvert.DeserializeObject<RequestM>(body);

            string rfailURL = RequestM.failURL;
            string rsuccessURL = RequestM.successURL;

            RequestM.failURL = "";
            RequestM.successURL = "";
       
            Guid scRequestId = Guid.NewGuid();

            string returnJson = GetRollsMaryV2(RequestM, 0, scRequestId);

            if (returnJson != null)
            {
                JObject obj = JObject.Parse(returnJson);

                string RequestID = (string)obj["RequestID"];
                string verify_digits = (string)obj["verify_digits"];

                string scMsgNo = (string)obj["scMsgNo"];

                if (scMsgNo == Lookup.RequestException) //call API Fail
                {
                    return Ok(JObject.Parse(returnJson));
                }

                if (RequestID == "0")
                {
                    returnJson = returnJson.Remove(returnJson.Length - 1);

                    returnJson += @",""failURL"":""" + rfailURL + @""",""successURL"":""" + rsuccessURL + @""",""scMsgNo"":""" + Lookup.RecordAlreadyExist + @""",scMsg:""Record Already Exist""}";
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
   
        public string GetRollsMaryV2(RequestM RequestM, int retryCount, Guid scRequestId)
        {
            string URL = "http://" + ConfigurationManager.AppSettings["rollsMaryApi"] + "/ApiSC/v1/SetRequestIDV2";

            string json = JsonConvert.SerializeObject(RequestM, Newtonsoft.Json.Formatting.None,
                            new JsonSerializerSettings
                            {
                                NullValueHandling = NullValueHandling.Ignore
                            });
       
            var request = (HttpWebRequest)WebRequest.Create(URL);

            request.Method = "POST";
            byte[] byteArray = Encoding.UTF8.GetBytes(json);
            request.ContentType = "application/json;charset=utf-8";
            request.ContentLength = byteArray.Length;     
            Stream dataStream = request.GetRequestStream();
            dataStream.Write(byteArray, 0, byteArray.Length);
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
                    exMsg = GetRollsMaryV2(RequestM, retry, scRequestId);
                }
                else
                {
                    Dbservice.sendExceptionEmail(log);
                }
                return exMsg;
            }
        }
    }
}
