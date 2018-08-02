using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomPricingDetailsByRoomIdAllotmentIdRt : BaseRt {
        [DataMember]
        public long pRoomRid { get; set; }

        [DataMember]
        public long pAllotmentGroupId { get; set; }

        [DataMember]
        public DateTime pStartDate { get; set; }

        [DataMember]
        public DateTime pEndDate { get; set; }
    }
}
