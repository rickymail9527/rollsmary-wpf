using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetChangeCheckInListByRoomBookingRIdRp : BaseListRp {
        [DataMember]
        public List<GetHotelChangeCheckInListByRoomBookingRIdResult> wLst { get; set; }
    }
}