using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingRestaurantByBookingRidRp : BaseRp {
        [DataMember]
        public List<GetBookingRestaurantByBookingRidResult> wLst { get; set; }
    }
}