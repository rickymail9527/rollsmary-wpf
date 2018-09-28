using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingVisaRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}