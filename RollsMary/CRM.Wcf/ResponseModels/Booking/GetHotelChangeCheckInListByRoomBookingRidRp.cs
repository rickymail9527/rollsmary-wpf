using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelChangeCheckInListByRoomBookingRidRp : BaseRp {
        [DataMember]
        public List<GetHotelChangeCheckInListByRoomBookingRIdResult> wLst { get; set; }
    }
}