using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionBookingVisaRp : BaseRp {
        [DataMember]
        public List<ActionBookingVisaResult> wLst { get; set; }

        [DataMember]
        public long? pBookingRID { get; set; }

        [DataMember]
        public long? pVisaInfoRId { get; set; }
    }
}