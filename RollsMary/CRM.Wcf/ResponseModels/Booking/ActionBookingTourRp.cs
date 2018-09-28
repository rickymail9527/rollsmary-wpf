using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingTourRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}