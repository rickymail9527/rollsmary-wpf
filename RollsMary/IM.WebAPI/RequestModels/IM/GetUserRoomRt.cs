using System.Runtime.Serialization;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class GetUserRoomRt : BaseRt {
        [DataMember]
        public string pUserID { get; set; }


    }
}
