using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRoomBookingLstByHotelRidRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingLstByHotelRidResult> wLst { get; set; }
    }
}