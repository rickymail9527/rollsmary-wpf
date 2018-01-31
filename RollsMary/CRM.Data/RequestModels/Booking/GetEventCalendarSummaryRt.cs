using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetEventCalendarSummaryRt : BaseListRt {
        [DataMember]
        public string pDeptCd { get; set; }
        [DataMember]
        public DateTime? pStartDate { get; set; }
        [DataMember]
        public DateTime? pEndDate { get; set; }
        [DataMember]
        public string pType { get; set; }
    }
}
