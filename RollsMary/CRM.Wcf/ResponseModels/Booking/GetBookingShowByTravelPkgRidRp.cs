using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingShowByTravelPkgRidRp : BaseListRp {
        [DataMember]
        public List<GetBookingShowByTravelPkgRidResult> wLst { get; set; }
    }
}