using RollsMary.Share.IM.IMChatService;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace RollsMary.Share.IM.Service {
    public interface IIMChatRepository {
        List<ofMessageArchive> GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt);

        List<ofMessageArchive> GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt);

        bool SetUserReadMessage(SetUserReadMessageRt pRt);

        bool SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt);

        List<ofUserReadMessage> GetUserReadMessage(GetUserReadMessageRt pRt);

        int GetUnreadMessageCount(GetUnreadMessageCountRt pRt);

        int GetUnreadMessageCount_User(GetUnreadMessageCountRt pRt);

        List<string> GetUserRoom(GetUserRoomRt pRt);

        //bool EditMessage(EditMessageRt pRt);

        List<eFile> GetChatFiles(GetChatFilesRt pRt);

        bool SetChatFiles(SetChatFilesRt pRt);

        Task<bool> SetXmppLog(SetXmppLogRt pRt);

        SetDeptRoomSunPeopleIMMessageRp SetDeptRoomSunPeopleIMMessage(SetDeptRoomSunPeopleIMMessageRt pRt);
    }
}
