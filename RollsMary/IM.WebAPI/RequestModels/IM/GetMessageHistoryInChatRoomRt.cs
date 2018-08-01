using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetMessageHistoryInChatRoomRt : BaseRt {
        [DataMember]
        public string pRoomId { get; set; }


    }
}
