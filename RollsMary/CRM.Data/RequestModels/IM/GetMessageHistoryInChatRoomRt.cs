using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class GetMessageHistoryInChatRoomRt : BaseListRt {
        [DataMember]
        public string pRoomId { get; set; }


    }
}
