using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetBookingHotelByBookingRidRp : BaseListRp {
        [DataMember]
        public List<GetBookingHotelByBookingRidResult> wLst { get; set; }
    }
}