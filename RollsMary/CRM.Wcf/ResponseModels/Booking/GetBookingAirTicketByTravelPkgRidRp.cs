using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingAirTicketByTravelPkgRidRp : BaseListRp {
        [DataMember]
        public List<GetBookingAirTicketByTravelPkgRidResult> wLst { get; set; }
    }
}