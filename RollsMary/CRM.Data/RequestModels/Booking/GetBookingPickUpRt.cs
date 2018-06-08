using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetBookingPickUpRt : BaseListRt {
        [DataMember]
        public long pBookingRid { get; set; }
        [DataMember]
        public Int64 pTravelPackageRid { get; set; }

    }
}