using System.Runtime.Serialization;

namespace IM.WebAPI.ResponseModels {
    [DataContract]
    public class SetDeptRoomSunPeopleIMMessageRp {
        [DataMember]
        public string wMsg { get; set; }
    }
}