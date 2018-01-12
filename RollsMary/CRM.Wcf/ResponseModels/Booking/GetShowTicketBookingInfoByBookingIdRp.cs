using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetShowTicketBookingInfoByBookingIdRp : BaseListRp
    {
        [DataMember]
        public List<GetShowTicketBookingInfoByBookingIdResult> wLst { get; set; }
    }
}