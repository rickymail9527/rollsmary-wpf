using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetRoomBookingLstRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingLstResult> wLst { get; set; }
        [DataMember]
        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> wHotelCheckInList { get; set; }
    }
}