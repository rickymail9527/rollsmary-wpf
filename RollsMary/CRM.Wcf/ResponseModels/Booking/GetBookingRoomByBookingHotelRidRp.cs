using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetBookingRoomByBookingHotelRidRp : BaseRp {

        [DataMember]
        public List<GetBookingRoomByBookingHotelRidResult> wLst { get; set; }
    }
}