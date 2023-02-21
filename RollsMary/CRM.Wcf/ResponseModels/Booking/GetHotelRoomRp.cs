using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelRoomRp : BaseRp {

        [DataMember]
        public List<GetHotelRoom_BookingResult> wLst { get; set; }
    }
}