using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomPricingDetailsByRoomIdAllotmentIdRt : BaseListRt {
        [DataMember]
        public long pwRoomRid { get; set; }
        [DataMember]
        public long pwAllotmentGroupId { get; set; }

        [DataMember]
        public DateTime pwStartDate { get; set; }

        [DataMember]
        public DateTime pwEndDate { get; set; }
    }
}
