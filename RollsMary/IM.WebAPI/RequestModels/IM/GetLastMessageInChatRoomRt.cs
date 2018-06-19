using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetLastMessageInChatRoomRt {
        [DataMember]
        public string pRoomId { get; set; }


    }
}
