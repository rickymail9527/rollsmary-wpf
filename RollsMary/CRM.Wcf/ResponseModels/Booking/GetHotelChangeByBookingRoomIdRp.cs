using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelChangeByBookingRoomIdRp : BaseListRp {
        [DataMember]
        public List<GetHotelChangeDateCheckInByBookingRoomIdResult> wLst { get; set; }
    }
}