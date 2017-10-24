using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetHotelDailyCheckInRecordRt : BaseListRt {
        [DataMember]
        public List<SetHotelDailyCheckInRecordResult> pLst { get; set; }
    }
}