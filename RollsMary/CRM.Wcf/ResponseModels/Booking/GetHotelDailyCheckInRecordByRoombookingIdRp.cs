using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetHotelDailyCheckInRecordByRoombookingIdRp : BaseListRp {

        [DataMember]
        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> wLst { get; set; }
    }
}