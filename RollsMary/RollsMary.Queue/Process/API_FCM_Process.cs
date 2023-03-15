using FirebaseAdmin.Messaging;
using Newtonsoft.Json;
using RollsMary.Queue.Model;
using System.Collections.Generic;
using System.Net;

namespace RollsMary.Queue {
    public partial class ApiProcess {
        public void ProcessFCM(FCMModel data, ref int? pErrCode, ref string pErrMsg, ref string pResponse) {
            //SDK
            var registrationTokens = new List<string>();
            //{
            //    "cVT53NVfnUXtlUILpUj8Hz:APA91bELLiZ-EUG_bCkwIOeo2XC4WAPH6ddZZFH4ZD-kmH3uDvVM7JZkARvl6KsoZEgwKZ9WV_uFryAb4Bs1V0zRQ9n7IxRejhhI8bGVNmkyf0tixSw3Eo3Itk7feepjjr87x_YRuTBw",
            //    "cVT53NVfnUXtlUILpUj8Hz:APA91bELLiZ-EUG_bCkwIOeo2XC4WAPH6ddZZFH4ZD-kmH3uDvVM7JZkARvl6KsoZEgwKZ9WV_uFryAb4Bs1V0zRQ9n7IxRejhhI8bGVNmkyf0tixSw3Eo3Itk7feepjjr87x_YRuTBw",
            //};

            foreach (var item in data.Tokens) {
                registrationTokens.Add(item);
            }

            var message = new MulticastMessage() {
                Notification = new Notification {
                    Body = "",
                    Title = "你有新訊息"
                },
                Tokens = registrationTokens,
            };
            var response = FirebaseMessaging.DefaultInstance.SendMulticastAsync(message).Result;

            pResponse = JsonConvert.SerializeObject(response);


            //Delete token when 
            //UNREGISTERED (HTTP 404)
            //INVALID_ARGUMENT(HTTP 400)
            try {
                if (response.FailureCount > 0) {
                    List<HttpStatusCode> errorStatusCodeList = new List<HttpStatusCode>() { HttpStatusCode.NotFound, HttpStatusCode.BadRequest };
                    List<SetAgentAppFCMTokenModel> failedTokens = new List<SetAgentAppFCMTokenModel>();
                    for (int i = 0; i < response.Responses.Count; i++) {
                        if (!response.Responses[i].IsSuccess && errorStatusCodeList.Contains(response.Responses[i].Exception.HttpResponse.StatusCode)) {
                            failedTokens.Add(new SetAgentAppFCMTokenModel() { FCMToken = registrationTokens[i], RecordState = "D" });
                        }
                    }
                    int? _errCode_del = 0;
                    string _errMsg_del = "";
                    __info.SetAgentAppFCMToken(failedTokens, ref _errCode_del, ref _errMsg_del);
                }
            }
            catch (System.Exception) {

            }


            //API
            //try {
            //    //FCM伺服器金鑰
            //    string applicationID = "AAAA35KyiWU:APA91bF9K7w0_L1f23vzHAaMG30WWMy4jQMcX8xwwsjTbeS6PEjw7Rf-eb2JZUQQ3MeqrmYseMVAG4RVGi-0Xbo_ybYXxqwuWfVYD4OSuXtvWeKwNKaDBdou2plOokD1pi3VoYMLpNfG";
            //    //SenderId
            //    string senderId = "960238881125";
            //    //Service url
            //    string url = "https://fcm.googleapis.com/fcm/send";
            //    //設備ID
            //    string deviceId = "cVT53NVfnUXtlUILpUj8Hz:APA91bELLiZ-EUG_bCkwIOeo2XC4WAPH6ddZZFH4ZD-kmH3uDvVM7JZkARvl6KsoZEgwKZ9WV_uFryAb4Bs1V0zRQ9n7IxRejhhI8bGVNmkyf0tixSw3Eo3Itk7feepjjr87x_YRuTBw";


            //    //要推播的資料
            //    var MsgData = new {
            //        to = deviceId,
            //        notification = new {
            //            body = "你有一條新訊息",
            //            title = "Msg",
            //            sound = "Enabled"
            //        },
            //    };
            //    var json = JsonConvert.SerializeObject(MsgData);
            //    Byte[] byteArray = Encoding.UTF8.GetBytes(json);
            //    HttpClient client = new HttpClient();
            //    var httpRequestMessage = new HttpRequestMessage();
            //    httpRequestMessage.Method = HttpMethod.Post;
            //    httpRequestMessage.RequestUri = new Uri(url);
            //    httpRequestMessage.Content = new StringContent(json, Encoding.UTF8, "application/json");
            //    httpRequestMessage.Headers.Add(HttpRequestHeader.ContentType.ToString(), "application/json");
            //    httpRequestMessage.Headers.TryAddWithoutValidation("Authorization", string.Format("key={0}", applicationID));
            //    httpRequestMessage.Headers.TryAddWithoutValidation("Sender", string.Format("id={0}", senderId)); //Sender沒有也沒關係，為了防止之後需要一樣寫出來註記
            //    httpRequestMessage.Headers.Add(HttpRequestHeader.ContentLength.ToString(), byteArray.Length.ToString());
            //    HttpResponseMessage response = client.SendAsync(httpRequestMessage).Result;
            //    if (response.StatusCode == HttpStatusCode.OK) {
            //        //return "推播成功";
            //        pErrMsg = "OK";
            //    }
            //    else {
            //        pErrMsg = "Push Fail";
            //    }

            //}
            //catch (Exception ex) {
            //    pErrMsg = "Push Fail";
            //}

        }
    }
}
