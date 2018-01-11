using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptRespRoomByRequestNoRt : BaseListRt {
        [DataMember]
        public string pRequestNo { get; set; }
    }
}
