using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetRoomAllotmentDailyRecordRp : BaseListRp {
        [DataMember]
        public List<SetRoomAllotmentDailyRecordResult> wLst { get; set; }
    }
}