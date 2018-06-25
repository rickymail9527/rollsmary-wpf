using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingRestaurantByTravelPkgRidRp : BaseRp {
        [DataMember]
        public List<GetBookingRestaurantByTravelPkgRidResult> wLst { get; set; }
    }
}