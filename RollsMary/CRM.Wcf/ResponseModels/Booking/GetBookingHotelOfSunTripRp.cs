using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingHotelOfSunTripRp : BaseRp {
        [DataMember]
        public List<GetBookingHotelOfSunTripResult> wLst { get; set; }
    }
}