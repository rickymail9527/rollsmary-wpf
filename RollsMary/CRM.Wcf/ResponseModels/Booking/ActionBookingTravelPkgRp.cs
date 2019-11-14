using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingTravelPkgRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}