using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class SetRoomAllotmentDailyRecordRt : BaseListRt {
        [DataMember]
        public List<SetRoomAllotmentDailyRecordResult> pLst { get; set; }
    }
}