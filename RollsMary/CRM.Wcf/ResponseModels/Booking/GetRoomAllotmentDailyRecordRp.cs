using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetRoomAllotmentDailyRecordRp : BaseListRp {

        [DataMember]
        public List<GetRoomAllotmentDailyRecordResult> wLst { get; set; }
    }
}