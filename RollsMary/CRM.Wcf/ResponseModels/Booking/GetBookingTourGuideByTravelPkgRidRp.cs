using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingTourGuideByTravelPkgRidRp : BaseRp {
        [DataMember]
        public List<GetBookingTourGuideByTravelPkgRidResult> wLst { get; set; }
    }
}