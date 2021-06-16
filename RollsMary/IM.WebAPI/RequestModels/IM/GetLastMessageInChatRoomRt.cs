using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetLastMessageInChatRoomRt : BaseRt {
        [DataMember]
        public string pRoomId { get; set; }


    }
}
