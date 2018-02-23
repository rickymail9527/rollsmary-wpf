using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetShowTicketBookingLstRp : BaseListRp
    {
        [DataMember]
        public List<GetBookingShowTicketLstResult> wLst { get; set; }
    }
}