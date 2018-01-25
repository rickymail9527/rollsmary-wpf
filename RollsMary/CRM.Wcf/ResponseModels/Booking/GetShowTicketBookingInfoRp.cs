using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetShowTicketBookingInfoRp : BaseListRp {
        [DataMember]
        public List<GetBookingShowTicketResult> wLst { get; set; }
    }
}