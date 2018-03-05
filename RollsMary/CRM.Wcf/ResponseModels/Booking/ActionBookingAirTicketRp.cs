using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingAirTicketRp : BaseRp {
        [DataMember]
        public List<ActionBookingAirTicketResult> wLst { get; set; }
        [DataMember]
        public long wBookingId { get; set; }
    }
}