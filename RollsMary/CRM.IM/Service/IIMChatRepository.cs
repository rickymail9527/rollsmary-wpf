using CRM.IM.IMChatService;

namespace CRM.IM.Service {
    public interface IIMChatRepository {
        GetLastMessageInChatRoomRp GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt);

        GetMessageHistoryInChatRoomRp GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt);
    }
}
