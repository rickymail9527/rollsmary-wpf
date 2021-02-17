using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingPickUpRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}