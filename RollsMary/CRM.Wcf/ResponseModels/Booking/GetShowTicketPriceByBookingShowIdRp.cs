using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetShowTicketPriceByBookingShowIdRp : BaseListRp
    {
        [DataMember]
        public List<GetShowTicketPriceByBookingShowIdResult> wLst { get; set; }
    }
}