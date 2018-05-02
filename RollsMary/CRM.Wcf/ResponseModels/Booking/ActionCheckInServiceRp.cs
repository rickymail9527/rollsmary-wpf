using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class ActionCheckInServiceRp : BaseRp {
        [DataMember]
        public List<ActionCheckInServiceResult> wLst { get; set; }

        [DataMember]
        public long? pBookingRID { get; set; }

        [DataMember]
        public long? pTicketCollRId { get; set; }

        [DataMember]
        public long? pCheckinServiceRid { get; set; }
    }
}