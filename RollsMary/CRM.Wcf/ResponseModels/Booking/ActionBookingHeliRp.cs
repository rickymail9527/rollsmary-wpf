using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingHeliRp : BaseRp {
        [DataMember]
        public List<ActionBookingHeliResult> wLst { get; set; }
        [DataMember]
        public long wBookingId { get; set; }
    }
}