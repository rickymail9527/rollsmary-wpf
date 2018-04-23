using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingPickUpRp : BaseRp {
        [DataMember]
        public List<ActionBookingPickUpResult> wLst { get; set; }

        [DataMember]
        public long wBookingRid { get; set; }

        [DataMember]
        public long wBookingPickUpRid { get; set; }
    }
}