using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionBookingFerryRp : BaseRp {
        [DataMember]
        public List<ActionBookingFerryResult> wLst { get; set; }
        [DataMember]
        public long wBookingId { get; set; }
    }
}