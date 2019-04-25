using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class GetLastMessageInChatRoomRt : BaseListRt {
        [DataMember]
        public string pRoomId { get; set; }


    }
}
