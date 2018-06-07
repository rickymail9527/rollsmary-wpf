using CRM.Data.RequestModels.IM;
using CRM.Wcf.Behaviors;
using CRM.Wcf.ResponseModels.IM;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace CRM.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IIMService" in both code and config file together.
    [ServiceContract]
    public interface IIMService {
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserLstForIM")]
        GetUserLstForIM_Rp GetUserLstForIM(GetUserLstForIM_Rt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLastMessageInChatRoom")]
        GetLastMessageInChatRoomRp GetLastMessageInChatRoom(GetLastMessageInChatRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMessageHistoryInChatRoom")]
        GetMessageHistoryInChatRoomRp GetMessageHistoryInChatRoom(GetMessageHistoryInChatRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUserReadMessage")]
        SetUserReadMessageRp SetUserReadMessage(SetUserReadMessageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetUserReadMessageByRoomId")]
        SetUserReadMessageRp SetUserReadMessageByRoomId(SetUserReadMessageByRoomIdRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserReadMessage")]
        GetUserReadMessageRp GetUserReadMessage(GetUserReadMessageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUnreadMessageCount")]
        GetUnreadMessageCountRp GetUnreadMessageCount(GetUnreadMessageCountRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetUserRoom")]
        GetUserRoomRp GetUserRoom(GetUserRoomRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/EditMessage")]
        EditMessageRp EditMessage(EditMessageRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetChatFiles")]
        GetChatFilesRp GetChatFiles(GetChatFilesRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetChatFiles")]
        SetChatFilesRp SetChatFiles(SetChatFilesRt pRt);
    }
}
