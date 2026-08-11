using IM.Data.Infos;
using IM.WebAPI.DataContext;
using IM.WebAPI.RequestModels;
using IM.WebAPI.ResponseModels;
using System.Collections.Generic;
using System.Configuration;
using System.Web.Script.Services;
using System.Web.Services;

namespace IM.WebAPI.WebServices {
    /// <summary>
    /// Summary description for IMChatService
    /// </summary>
    [WebService(Namespace = "http://tempuri.org/")]
    [WebServiceBinding(ConformsTo = WsiProfiles.BasicProfile1_1)]
    [System.ComponentModel.ToolboxItem(false)]
    // To allow this Web Service to be called from script, using ASP.NET AJAX, uncomment the following line. 
    // [System.Web.Script.Services.ScriptService]
    public class IMChatService : System.Web.Services.WebService {
        // P0: service token must come from appSettings ImServiceToken (deploy secret), not source
        private static string ExpectedToken {
            get {
                var t = ConfigurationManager.AppSettings["ImServiceToken"];
                return t ?? string.Empty;
            }
        }

        private static bool IsValidToken(string pToken) {
            var expected = ExpectedToken;
            return !string.IsNullOrEmpty(expected) && expected == pToken;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<ofMessageArchive> GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            List<ofMessageArchive> _rtn = _imInfo.GetLastMessageInChatRoom(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<ofMessageArchive> GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            List<ofMessageArchive> _rtn = _imInfo.GetMessageHistoryInChatRoom(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int GetUnreadMessageCount(GetUnreadMessageCountRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            var _rtn = _imInfo.GetUnreadMessageCount(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public int GetUnreadMessageCount_User(GetUnreadMessageCountRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            var _rtn = _imInfo.GetUnreadMessageCount_User(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            _imInfo.SetUserReadMessageByRoomId(pRt, ref pMsg);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void SetUserReadMessage(SetUserReadMessageRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            _imInfo.SetUserReadMessage(pRt, ref pMsg);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<ofUserReadMessage> GetUserReadMessage(GetUserReadMessageRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            var _rtn = _imInfo.GetUserReadMessage(pRt, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<string> GetUserRoom(GetUserRoomRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            var _rtn = _imInfo.GetUserRoom(pRt, ref pMsg);
            return _rtn;
        }

        //[WebMethod]
        //[ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        //public void EditMessage(EditMessageRt pRt, ref string pMsg) {
        //    IMInfo _imInfo = new IMInfo();
        //    _imInfo.EditMessage(pRt, ref pMsg);
        //}

        //[WebMethod]
        //[ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        //public void DeleteMessage(EditMessageRt pRt, ref string pMsg) {
        //    IMInfo _imInfo = new IMInfo();
        //    _imInfo.DeleteMessage(pRt, ref pMsg);
        //}

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public List<eFile> GetChatFiles(GetChatFilesRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            var _rtn = _imInfo.GetChatFiles(pRt.pFileIDs, ref pMsg);
            return _rtn;
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void SetChatFiles(SetChatFilesRt pRt, ref string pMsg) {
            if (!IsValidToken(pRt.pToken)) {
                pMsg = "Invalid Token";
                throw new System.Exception(pMsg);
            }
            IMInfo _imInfo = new IMInfo();
            _imInfo.SetChatFiles(pRt, ref pMsg);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public void SetXmppLog(SetXmppLogRt pRt) {
            if (TOKEN != pRt.pToken) {
                //pMsg = "Invalid Token";
                throw new System.Exception("Invalid Token");
            }
            IMInfo _imInfo = new IMInfo();
            _imInfo.SetXmppLog(pRt);
        }

        [WebMethod]
        [ScriptMethod(ResponseFormat = ResponseFormat.Json)]
        public SetDeptRoomSunPeopleIMMessageRp SetDeptRoomSunPeopleIMMessage(SetDeptRoomSunPeopleIMMessageRt pRt) {
            Utils.WebAPI.SendSunPeopleIMMessage(pRt?.pRequestNo, pRt?.pSender);

            return new SetDeptRoomSunPeopleIMMessageRp { wMsg = "OK" };
        }
    }
}
