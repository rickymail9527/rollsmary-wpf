using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetMessageHistoryInChatRoomRt {
        [DataMember]
        public string pRoomId { get; set; }


    }
}
