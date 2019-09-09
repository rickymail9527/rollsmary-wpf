using CRM.IM.IMChatService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System;

namespace CRM.IM.Service {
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
    }
}
