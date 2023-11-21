using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetBookingVisaByTravelPkgRidRp : BaseRp {
        [DataMember]
        public List<GetBookingVisaByTravelPkgRidResult> wLst { get; set; }
    }
}