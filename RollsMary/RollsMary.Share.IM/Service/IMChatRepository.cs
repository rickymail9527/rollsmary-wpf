using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.IM.IMChatService;
using System;

namespace RollsMary.Share.IM.Service {
    public class IMChatRepository : IIMChatRepository {

        private IMServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            IMServiceClient _client = new IMServiceClient(_certBaseBinding, ConnectionSet.CRM_IMEndpointAddress);

            RollsMary.Share.Utils.ConfigureCustomBinding<IIMService>(_client);
            return _client;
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
    }
}
