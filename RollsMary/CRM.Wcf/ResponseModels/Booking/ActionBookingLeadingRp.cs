using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    public class ActionBookingLeadingRp : BaseRp {

        [DataMember]
        public List<ActionBookingLeadingResult> wLst { get; set; }

        [DataMember]
        public long wBookingRid { get; set; }

        [DataMember]
        public long wBookingLeadingRid { get; set; }
    }
}
