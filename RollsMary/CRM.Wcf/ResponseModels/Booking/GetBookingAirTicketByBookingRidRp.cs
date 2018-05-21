using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingAirTicketByBookingRidRp : BaseListRp {
        [DataMember]
        public List<GetBookingAirTicketByBookingRidResult> wLst { get; set; }
    }
}