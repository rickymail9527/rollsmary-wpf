using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionCheckInServiceRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}