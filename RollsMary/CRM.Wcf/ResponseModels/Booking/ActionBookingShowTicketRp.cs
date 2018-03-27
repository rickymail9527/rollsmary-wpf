using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingShowTicketRp : BaseRp {
        [DataMember]
        public List<ActionBookingShowTicketResult> wLst { get; set; }

        [DataMember]
        public long wBookingRid { get; set; }

        [DataMember]
        public long wBookingShowRid { get; set; }
    }
}