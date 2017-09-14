using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingTourRp : BaseRp {
        [DataMember]
        public List<ActionBookingTourResult> wLst { get; set; }

        [DataMember]
        public long wBookingRid { get; set; }

        [DataMember]
        public long wBookingTourRid { get; set; }
    }
}