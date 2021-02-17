using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingCheckInServiceByTravelPkgRidRp : BaseRp {
        [DataMember]
        public List<GetBookingCheckInServiceByTravelPkgRidResult> wLst { get; set; }
    }
}