
using RollsMary.Share.IM.IMChatService;
using System;
using System.Collections.Generic;
using System.ServiceModel;
using System.Threading.Tasks;

namespace RollsMary.Share.IM.Service {
    public class IMChatRepository : IIMChatRepository {

        //bool __isUseHttps;
        string __IM_EndPointAddress;
        //public const string WCF_USERNAME = "RollsmaryWCFUser";
        //public const string WCF_PASSWORD = "@cs7788";
        private const int SIZE = 2147483647;
        // P0: must match host AppSettings ImServiceToken (same key as IM.WebAPI)
        private static string TOKEN {
            get {
                var t = System.Configuration.ConfigurationManager.AppSettings["ImServiceToken"];
                return t ?? string.Empty;
            }
        }
        public IMChatRepository() {
            //if (System.Configuration.ConfigurationManager.AppSettings["UseHttps"] != null) {
            //    __isUseHttps = Convert.ToBoolean(System.Configuration.ConfigurationManager.AppSettings["UseHttps"].ToString());
            //}
            if (System.Configuration.ConfigurationManager.AppSettings["IM_EndPointAddress"] != null) {
                __IM_EndPointAddress = System.Configuration.ConfigurationManager.AppSettings["IM_EndPointAddress"].ToString();
            }

        }

        private IMChatService.MChatServiceSoapClient CreateClient() {
            BasicHttpBinding binding = new BasicHttpBinding();
            binding.MaxReceivedMessageSize = SIZE;
            binding.MaxBufferSize = SIZE;
            binding.MaxBufferPoolSize = SIZE;
            IMChatService.MChatServiceSoapClient _client = new IMChatService.MChatServiceSoapClient(binding, new EndpointAddress(__IM_EndPointAddress + "IMChatService.asmx"));
            return _client;
        }

        //public static void ConfigureCustomBinding<T>(ClientBase<T> client) where T : class {
        //    client.ClientCredentials.UserName.UserName = WCF_USERNAME;
        //    client.ClientCredentials.UserName.Password = WCF_PASSWORD;
        //}

        public List<ofMessageArchive> GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt) {
            List<ofMessageArchive> _rtn = new List<ofMessageArchive>();
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLastMessageInChatRoom(pRt, ref pMsg);
                    if (pMsg != "OK") {
                        return null;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public List<ofMessageArchive> GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt) {
            List<ofMessageArchive> _rtn = new List<ofMessageArchive>();
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMessageHistoryInChatRoom(pRt, ref pMsg);
                    if (pMsg != "OK") {
                        return null;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public bool SetUserReadMessage(SetUserReadMessageRt pRt) {
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _client.SetUserReadMessage(pRt, ref pMsg);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return pMsg == "OK";
        }

        public bool SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt) {
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _client.SetUserReadMessageByRoomId(pRt, ref pMsg);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return pMsg == "OK";
        }

        public List<ofUserReadMessage> GetUserReadMessage(GetUserReadMessageRt pRt) {
            List<ofUserReadMessage> _rtn = new List<ofUserReadMessage>();
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUserReadMessage(pRt, ref pMsg);
                    if (pMsg != "OK") {
                        return null;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public int GetUnreadMessageCount(GetUnreadMessageCountRt pRt) {
            int _rtn = 0;
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUnreadMessageCount(pRt, ref pMsg);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public int GetUnreadMessageCount_User(GetUnreadMessageCountRt pRt) {
            int _rtn = 0;
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUnreadMessageCount_User(pRt, ref pMsg);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public List<string> GetUserRoom(GetUserRoomRt pRt) {
            List<string> _rtn = new List<string>();
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUserRoom(pRt, ref pMsg);
                    if (pMsg != "OK") {
                        return null;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //public bool EditMessage(EditMessageRt pRt) {
        //    string pMsg = "";
        //    using (var _client = CreateClient()) {
        //        try {
        //            _client.EditMessage(pRt, ref pMsg);
        //        } catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return pMsg == "OK";
        //}

        public List<eFile> GetChatFiles(GetChatFilesRt pRt) {
            List<eFile> _rtn = new List<eFile>();
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetChatFiles(pRt, ref pMsg);
                    if (pMsg != "OK") {
                        return null;
                    }
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public bool SetChatFiles(SetChatFilesRt pRt) {
            string pMsg = "";
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    _client.SetChatFiles(pRt, ref pMsg);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return pMsg == "OK";
        }

        public async Task<bool> SetXmppLog(SetXmppLogRt pRt) {
            pRt.pToken = TOKEN;
            using (var _client = CreateClient()) {
                try {
                    await _client.SetXmppLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return true;
        }

        public SetDeptRoomSunPeopleIMMessageRp SetDeptRoomSunPeopleIMMessage(SetDeptRoomSunPeopleIMMessageRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.SetDeptRoomSunPeopleIMMessage(pRt);
                } catch (Exception e) {
                    return new SetDeptRoomSunPeopleIMMessageRp { wMsg = e.Message };
                }
            }
        }
    }
}
