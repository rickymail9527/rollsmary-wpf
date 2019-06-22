
using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetUnreadMessageCountRt : BaseRt {
        [DataMember]
        public long pUserRid { get; set; }

        [DataMember]
        public long pRequestRid { get; set; }

        [DataMember]
        public string pRoomId { get; set; }

        [DataMember]
        public string pUserId { get; set; }

        [DataMember]
        public string pDept { get; set; }
    }
}
