using IM.WebAPI.DataContext;
using IM.WebAPI.IMService;
using IM.WebAPI.RequestModels.API;
using IM.WebAPI.ResponseModels;
using Newtonsoft.Json;
using System;
using System.Threading;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Results;

namespace IM.WebAPI.Controllers.V1 {
    public class ApiSUNVIPController : ApiController {
        [HttpPost]
        public async Task<JsonResult<sendGroupMessageRp>> sendGroupMessage([FromBody]sendGroupMessageRt pRt) {
            DateTime _requestTime = DateTime.UtcNow;
            var test = ModelState.IsValid;
            var _rp = new sendGroupMessageRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };


            if (!ModelState.IsValid) {
                _rp.wSuccess = false;
                foreach (var value in ModelState.Values) {
                    if (value.Errors.Count > 0) {
                        _rp.wMessage += (value.Errors[0].ErrorMessage + " ");
                    }
                }
            }

            var data = Convert.FromBase64String(pRt.pImageData);
            if (data.Length > 1024 * 1024) {
                _rp.wSuccess = false;
                _rp.wMessage = "Image data is too large! please use less than 1MB image file";
            }

            if (_rp.wSuccess) {
                try {
                    //int timeout = 2 * 60 * 1000;
                    var returnMsg = "";
                    var task = SendMessage(pRt.pRequestNo, pRt.pDeptCd_CRM, pRt.pUserId, pRt.pUserName, pRt.pMessage, pRt.pImageData, pRt.pImageExt, pRt.pImageName, _requestTime);
                    using (var timeoutCancellationTokenSource = new CancellationTokenSource()) {
                        if (await Task.WhenAny(task, Task.Delay(TimeSpan.FromSeconds(90), timeoutCancellationTokenSource.Token)) == task) {
                            timeoutCancellationTokenSource.Cancel();
                            returnMsg = task.Result;
                        } else {
                            returnMsg = "time out";
                        }
                    }

                    if (returnMsg != "OK") {
                        _rp.wSuccess = false;
                        _rp.wMessage = returnMsg;
                    }

                    Data.Infos.IMInfo.Logging("sendGroupMessage", _requestTime, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(new { returnMsg = returnMsg }), 200, 0, "");
                }
                catch (Exception ex) {
                    Data.Infos.IMInfo.Logging("sendGroupMessage", _requestTime, JsonConvert.SerializeObject(pRt), JsonConvert.SerializeObject(new { ExceptionMsg = ex.Message }), 400, 0, "");
                    _rp.wSuccess = false;
                    _rp.wMessage = ex.Message;
                }
            }

            return Json(_rp);
        }

        private async Task<string> SendMessage(string requestNo, string deptCd, string userId, string userCName, string message, string imageData, string imageExt, string imageName, DateTime requestTime) {
            var xmpp = XMPPChatService.GetSingleton();
            var returnMessage = "";
            var isSuccess = false;
            try {
                var nickname = deptCd + "_" + userId + "_" + userCName + "_imapi";//加上_imapi区别resource name，能够mary，sun, imapi同时在线
                returnMessage = await xmpp.Login(userId, XMPPHelper.LoginKey);

                if (returnMessage.StartsWith("SocketError")) {
                    return returnMessage;
                } else if (returnMessage != "OK") {
                    Data.Infos.IMInfo.Logging("sendGroupMessage", requestTime, JsonConvert.SerializeObject(new { Function = "SendMessage--XMPPHelper.CreateUser" }), JsonConvert.SerializeObject(new { }), 400, 0, "");
                    //========================================= 
                    //workaround, no idea why create user here
                    XMPPHelper.ReleaseResource();
                    isSuccess = await XMPPHelper.CreateUser(userId, XMPPHelper.LoginKey);
                    XMPPHelper.ReleaseResource();
                    //=========================================
                    xmpp = XMPPChatService.GetSingleton();
                    returnMessage = await xmpp.Login(userId, XMPPHelper.LoginKey);
                }

                if (returnMessage == "OK") {
                    await xmpp.EnterRoom(nickname, XMPPHelper.RoomId_Prefix + requestNo);
                    if (!String.IsNullOrWhiteSpace(imageData)) {
                        var data = Convert.FromBase64String(imageData);

                        returnMessage = await xmpp.SendGroupChatMessageWithFile(message, new[] { new eFile() {
                            wFileDataStreamID = Guid.NewGuid(),
                            wFileData = data,
                            wStatus = 'A',
                            wType = "PHOTO",
                            wDocExt = imageExt,
                            wDocName = imageName
                        } });
                    } else {
                        returnMessage = await xmpp.SendGroupChatMessage(message);
                    }
                }
            } finally {
                xmpp.Logout();
            }

            if (isSuccess) {
                Utils.WebAPI.SendSunPeopleIMMessage(requestNo, userId);
            }

            return returnMessage;
        }
    }
}