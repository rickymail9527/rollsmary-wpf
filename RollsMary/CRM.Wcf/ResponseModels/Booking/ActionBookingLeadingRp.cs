using CRM.Wcf.ResponseModels;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class ActionBookingLeadingRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}
