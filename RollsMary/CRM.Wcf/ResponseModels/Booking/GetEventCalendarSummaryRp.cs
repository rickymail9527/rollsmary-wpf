using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetEventCalendarSummaryRp : BaseListRp {
        [DataMember]
        public List<GetEventCalendarSummaryResult> wLst { get; set; }
    }
}