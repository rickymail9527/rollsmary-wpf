using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class SetDeptRoomSunPeopleIMMessageRt : BaseRt {
        [DataMember]
        public string pRequestNo { get; set; }

        [DataMember]
        public string pSender { get; set; }
    }
}