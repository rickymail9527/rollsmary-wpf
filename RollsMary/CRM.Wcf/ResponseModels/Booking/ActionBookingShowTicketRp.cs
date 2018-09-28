using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingShowTicketRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}