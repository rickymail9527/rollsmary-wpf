using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetDeptRoomCalendarSummaryRp : BaseListRp {
        [DataMember]
        public List<GetDeptRoomCalendarSummaryResult> wLst { get; set; }
    }
}