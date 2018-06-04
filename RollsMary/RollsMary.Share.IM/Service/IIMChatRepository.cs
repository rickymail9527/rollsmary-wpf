using RollsMary.Share.IM.IMChatService;

namespace RollsMary.Share.IM.Service {
    public interface IIMChatRepository {
        GetLastMessageInChatRoomRp GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt);

        GetMessageHistoryInChatRoomRp GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt);

        SetUserReadMessageRp SetUserReadMessage(SetUserReadMessageRt pRt);

        GetUserReadMessageRp GetUserReadMessage(GetUserReadMessageRt pRt);

        SetUserReadMessageRp SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt);

        GetUnreadMessageCountRp GetUnreadMessageCount(GetUnreadMessageCountRt pRt);

        GetUserRoomRp GetUserRoom(GetUserRoomRt pRt);

        EditMessageRp EditMessage(EditMessageRt pRt);

        GetChatFilesRp GetChatFiles(GetChatFilesRt pRt);

        SetChatFilesRp SetChatFiles(SetChatFilesRt pRt);
    }
}
