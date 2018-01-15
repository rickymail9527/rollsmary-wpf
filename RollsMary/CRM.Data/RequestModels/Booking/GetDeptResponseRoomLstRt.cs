using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetDeptResponseRoomLstRt : BaseListRt {
        [DataMember]
        public long? pDeptReqRoomRid { get; set; }
    }
}
