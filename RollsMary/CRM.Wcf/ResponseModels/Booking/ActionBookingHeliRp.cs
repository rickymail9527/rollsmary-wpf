using CRM.Wcf.ResponseModels;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingHeliRp : BaseRp {
        [DataMember]
        public long wBookingRid { get; set; }
    }
}