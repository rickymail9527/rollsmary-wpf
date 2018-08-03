using CRM.Data.DataContext.MarketingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetRoomBookingDetailsRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingDetailsResult> wLst { get; set; }

        [DataMember]
        public List<GetHotelDailyCheckInRecordByRoombookingIdResult> wHotelCheckInList { get; set; }
    }
}