using IM.WebAPI.DataContext;
using IM.WebAPI.IMService;
using IM.WebAPI.RequestModels.API;
using IM.WebAPI.ResponseModels;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using System.Web.Http;
using System.Web.Http.Results;

namespace IM.WebAPI.Controllers.V1 {
    public class ApiSUNVIPController : ApiController {
        [HttpPost]
        public JsonResult<sendGroupMessageRp> sendGroupMessage([FromBody]sendGroupMessageRt pRt) {
            var test = ModelState.IsValid;
            var _rp = new sendGroupMessageRp() {
                wCode = 0,
                wSuccess = true,
                wMessage = string.Empty
            };


            if (!ModelState.IsValid) {
                _rp.wSuccess = false;
                foreach (var value in ModelState.Values) {
                    if(value.Errors.Count > 0) {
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
                SendMessage(pRt.pRequestNo, pRt.pDeptCd_CRM, pRt.pUserId, pRt.pUserName, pRt.pMessage, pRt.pImageData, pRt.pImageExt, pRt.pImageName);

            }
            
            return Json(_rp);
        }

        private async void SendMessage(string requestNo, string deptCd, string userId, string userCName, string message, string imageData, string imageExt, string imageName) {
            var xmpp = XMPPChatService.GetSingleton();
            var nickname = deptCd + "_" + userId + "_" + userCName + "_imapi";//加上_imapi区别resource name，能够mary，sun, imapi同时在线
            var isSuccess = await xmpp.Login(userId, XMPPHelper.LoginKey);
            if (!isSuccess) {
                await XMPPHelper.CreateUser(userId, XMPPHelper.LoginKey);
                isSuccess = await xmpp.Login(userId, XMPPHelper.LoginKey);
            }
            if (isSuccess) {
                await xmpp.EnterRoom(nickname, XMPPHelper.RoomId_Prefix + requestNo);
                if (!String.IsNullOrWhiteSpace(imageData)) {
                    var data = Convert.FromBase64String(imageData);

                    isSuccess = await xmpp.SendGroupChatMessageWithFile(message, new[] { new eFile() {
                        wFileDataStreamID = Guid.NewGuid(),
                        wFileData = data,
                        wStatus = 'A',
                        wType = "PHOTO",
                        wDocExt = imageExt,
                        wDocName = imageName
                    } });
                } else {
                    isSuccess = await xmpp.SendGroupChatMessage(message);
                }
                
                xmpp.Logout();
            }

            //return isSuccess;
        }
    }
}