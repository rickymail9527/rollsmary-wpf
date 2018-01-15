using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetEventLstForCalendarRp : BaseListRp {
        [DataMember]
        public List<GetEventLstForCalendarResult> wLst { get; set; }
    }
}