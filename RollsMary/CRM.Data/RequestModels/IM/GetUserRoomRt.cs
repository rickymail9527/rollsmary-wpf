using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.IM {
    [DataContract]
    public class GetUserRoomRt : BaseListRt {
        [DataMember]
        public string pUserID { get; set; }


    }
}
