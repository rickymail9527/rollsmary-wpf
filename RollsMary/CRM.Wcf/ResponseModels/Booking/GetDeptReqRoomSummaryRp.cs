using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptReqRoomSummaryRp : BaseRp {
        [DataMember]
        public int wUnFollowedQty { get; set; }

        [DataMember]
        public int wUnCompletedQty { get; set; }

        [DataMember]
        public int wUnGetKeyQty { get; set; }
    }
}