using RollsMary.Share.IM.IMChatService;
using System;
using System.ServiceModel;

namespace RollsMary.Share.IM.Service {
    public class IMChatRepository : IIMChatRepository {

        bool __isUseHttps;
        string __CRM_EndPointAddress;
        public const string WCF_USERNAME = "RollsmaryWCFUser";
        public const string WCF_PASSWORD = "@cs7788";
        public IMChatRepository() {
            if (System.Configuration.ConfigurationManager.AppSettings["UseHttps"] != null) {
                __isUseHttps = Convert.ToBoolean(System.Configuration.ConfigurationManager.AppSettings["UseHttps"].ToString());
            }
            if (System.Configuration.ConfigurationManager.AppSettings["CRM_EndPointAddress"] != null) {
                __CRM_EndPointAddress = System.Configuration.ConfigurationManager.AppSettings["CRM_EndPointAddress"].ToString();
            }

        }

        private IMServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(__isUseHttps);
            IMServiceClient _client = new IMServiceClient(_certBaseBinding, new EndpointAddress(__CRM_EndPointAddress + "IMService.svc"));

            ConfigureCustomBinding<IIMService>(_client);
            return _client;
        }

        public static void ConfigureCustomBinding<T>(ClientBase<T> client) where T : class {
            client.ClientCredentials.UserName.UserName = WCF_USERNAME;
            client.ClientCredentials.UserName.Password = WCF_PASSWORD;
        }

        public GetLastMessageInChatRoomRp GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt) {
            GetLastMessageInChatRoomRp _rtn = new GetLastMessageInChatRoomRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLastMessageInChatRoom(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetMessageHistoryInChatRoomRp GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt) {
            GetMessageHistoryInChatRoomRp _rtn = new GetMessageHistoryInChatRoomRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMessageHistoryInChatRoom(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUserReadMessageRp SetUserReadMessage(SetUserReadMessageRt pRt) {
            SetUserReadMessageRp _rtn = new SetUserReadMessageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUserReadMessage(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUserReadMessageRp SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt) {
            SetUserReadMessageRp _rtn = new SetUserReadMessageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUserReadMessageByRoomId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUserReadMessageRp GetUserReadMessage(GetUserReadMessageRt pRt) {
            GetUserReadMessageRp _rtn = new GetUserReadMessageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUserReadMessage(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUnreadMessageCountRp GetUnreadMessageCount(GetUnreadMessageCountRt pRt) {
            GetUnreadMessageCountRp _rtn = new GetUnreadMessageCountRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUnreadMessageCount(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUserRoomRp GetUserRoom(GetUserRoomRt pRt) {
            GetUserRoomRp _rtn = new GetUserRoomRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUserRoom(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public EditMessageRp EditMessage(EditMessageRt pRt) {
            EditMessageRp _rtn = new EditMessageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.EditMessage(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetChatFilesRp GetChatFiles(GetChatFilesRt pRt) {
            GetChatFilesRp _rtn = new GetChatFilesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetChatFiles(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetChatFilesRp SetChatFiles(SetChatFilesRt pRt) {
            SetChatFilesRp _rtn = new SetChatFilesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetChatFiles(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
